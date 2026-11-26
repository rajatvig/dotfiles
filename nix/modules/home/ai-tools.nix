{ config, pkgs, inputs, ... }:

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
  #
  # Each is one symlink straight to its source tree rather than an entry in
  # `programs.claude-code.plugins`: that option builds a directory of per-entry
  # symlinks, and Claude Code then rejects every `skills` path a manifest
  # declares as escaping the plugin directory.
  home.file = {
    "${config.programs.claude-code.configDir}/skills/superpowers".source = inputs.superpowers;
    "${config.programs.claude-code.configDir}/skills/mattpocock-skills".source =
      inputs.mattpocock-skills;
    "${config.programs.claude-code.configDir}/skills/andrej-karpathy-skills".source =
      inputs.karpathy-skills;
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
