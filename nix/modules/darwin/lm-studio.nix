{ pkgs, lib, ... }:

let
  baseUrl = "http://localhost:1234/v1";

  # Tokens. What an agent is told has to match the context length the model
  # is loaded with in LM Studio, which defaults to far less: raise it there
  # (per model, or `lms load <model> --context-length 131072`) or the agents
  # overrun it.
  contextWindow = 131072;

  # Hermes loads a model that is not loaded yet at this length itself; one that
  # is already loaded keeps the length it has, and Hermes works within that.
  # It refuses a model whose maximum is smaller (Gemma, GLM).
  hermesContextWindow = 2 * contextWindow;

  # Keys as `lms ls` prints them; a model downloaded later is added here. The
  # first is the initial model of fx and Hermes.
  models = [
    { id = "qwen/qwen4-35b-a3b"; vision = true; }
    { id = "google/gemma-4-e4b"; vision = true; }
    { id = "meta/muse-glimmer-1.5"; vision = true; }
    { id = "zai-org/glm-4.7-flash"; vision = false; }
  ];
  defaultModel = (builtins.head models).id;

  json = pkgs.formats.json { };

  hermesModel = json.generate "hermes-lmstudio.json" {
    provider = "lmstudio";
    default = defaultModel;
    context_length = hermesContextWindow;
  };

  fxProvider = json.generate "fx-lmstudio.json" {
    protocol = "openai-chat-completions";
    base_url = baseUrl;
    auth.type = "none";
    fetch_models = true;
    model_defaults = {
      context_window = contextWindow;
      supports_tool_use = true;
    };
  };
in
{
  # ============================================================================
  # LM Studio — local models for the coding agents
  # ============================================================================
  #
  # The app is a cask in homebrew.nix; its server (Developer tab, or
  # `lms server start`) speaks the OpenAI API on port 1234. This only declares
  # the connection: an agent's chosen provider and model are left alone.
  #
  #   pi --model lmstudio/qwen/qwen4-35b-a3b     # or /model inside pi
  #   fx provider lmstudio                       # or FX_PROVIDER=lmstudio fx
  #   hermes chat --provider lmstudio -m qwen/qwen4-35b-a3b
  #   opencode --model lmstudio/qwen/qwen4-35b-a3b
  #
  # Opencode needs nothing here: it finds the server and its models itself.

  # The app installs its CLI here and adds it to PATH in ~/.bashrc and
  # ~/.profile only: the zsh and fish startup files are ours.
  home.sessionPath = [ "$HOME/.lmstudio/bin" ];

  # pi only reads this file. LM Studio ignores the key, but pi lists a
  # provider's models only when it has one.
  home.file.".pi/agent/models.json".source = json.generate "pi-models.json" {
    providers.lmstudio = {
      inherit baseUrl;
      api = "openai-completions";
      apiKey = "lmstudio";
      models = map
        (model: {
          inherit (model) id;
          inherit contextWindow;
          input = [ "text" ] ++ lib.optional model.vision "image";
        })
        models;
    };
  };

  # fx rewrites ~/.fx/settings.json itself (provider, model, permissions), so
  # the connection is merged into it instead of linking a read-only file.
  # `providers.lmstudio` is replaced on every switch; the model chosen for it
  # is only set when there is none, and every other key is kept.
  home.activation.configureFxLmStudio = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    settings="$HOME/.fx/settings.json"
    if [ -d "$HOME/.fx" ]; then
      [ -s "$settings" ] || echo '{}' > "$settings"
      tmp="$(mktemp "$settings.XXXXXX")"
      if ${pkgs.jq}/bin/jq --slurpfile p ${fxProvider} \
        '.providers.lmstudio = $p[0] | .models.lmstudio //= "${defaultModel}"' \
        "$settings" > "$tmp"; then
        run mv "$tmp" "$settings"
      else
        rm -f "$tmp"
        echo "configureFxLmStudio: $settings is not valid JSON, left as is" >&2
      fi
    fi
  '';

  # Hermes rewrites ~/.hermes/config.yaml too, and it has no connection to
  # declare apart from the model it uses. So LM Studio becomes its model only
  # while it has none, which also spares a new machine the setup wizard; a
  # provider chosen with `hermes model` is never replaced.
  home.activation.configureHermesLmStudio = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    config="$HOME/.hermes/config.yaml"
    run mkdir -p -m 700 "$HOME/.hermes"
    [ -e "$config" ] || run touch "$config"
    if [ -z "$(${pkgs.yq-go}/bin/yq '.model.provider // ""' "$config" 2>/dev/null)" ]; then
      run ${pkgs.yq-go}/bin/yq -i '.model = load("${hermesModel}") | .model style=""' "$config" ||
        echo "configureHermesLmStudio: $config is not valid YAML, left as is" >&2
    fi
  '';
}
