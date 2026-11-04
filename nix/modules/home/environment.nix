{ ... }:

{
  # ============================================================================
  # Shared Environment Configuration
  # ============================================================================

  # Environment variables (shared across all shells)
  home.sessionVariables = {
    # Editors
    EDITOR = "vim";
    GIT_EDITOR = "vim";
    DOOMDIR = "$HOME/.config/doom";
    PAGER = "moor";

    # Development tool paths
    KREW_ROOT = "$HOME/development/development/tools/krew";

    # mise configuration
    MISE_DATA_DIR = "~/development/development/tools/mise";

    # Kubernetes / GKE
    USE_GKE_GCLOUD_AUTH_PLUGIN = "True";

    # Tool configurations
    BAT_THEME = "Catppuccin Mocha";
    FZF_DEFAULT_COMMAND = "fd --type f";
  };

  # PATH configuration (shared across all shells)
  home.sessionPath = [
    # Nix paths (highest priority)
    "/run/current-system/sw/bin"
    "$HOME/.local/state/home-manager/gcroots/current-home/home-path/bin"
    "$HOME/.nix-profile/bin"

    # Development tools
    "$HOME/development/development/tools/krew/bin"
  ];
}
