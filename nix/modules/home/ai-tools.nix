{ pkgs, inputs, ... }:

{
  # ============================================================================
  # AI Development Tools
  # ============================================================================

  home.packages = with pkgs; [
    herdr # Agent multiplexer that lives in your terminal
  ];

  # ============================================================================
  # Claude Code Configuration
  # ============================================================================

  programs.claude-code.enable = true;

  # Plugins pinned as flake inputs (`make nix/update` moves them) and linked
  # into ~/.claude/skills/<name>, so they load in every project with no
  # marketplace install.
  programs.claude-code.plugins = {
    superpowers = inputs.superpowers;
    mattpocock-skills = inputs.mattpocock-skills;
    andrej-karpathy-skills = inputs.karpathy-skills;
  };

  # Claude Code settings file with hooks
  # Using xdg.configFile because hooks require complex JSON structure
  xdg.configFile."claude/settings.json".text = builtins.toJSON {
    "$schema" = "https://json.schemastore.org/claude-code-settings.json";
    theme = "dark";
    includeCoAuthoredBy = true;
    permissions = {
      allow = [
        "Bash(bazelisk:*)"
        "Bash(git:*)"
        "Bash(go:*)"
        "Bash(mage:*)"
        "Bash(make:*)"
      ];
      ask = [ ];
      deny = [ ];
    };
  };
}
