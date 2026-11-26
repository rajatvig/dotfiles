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

  # Merged into ~/.claude/settings.json at activation instead of replacing it:
  # rex and Claude Code write hooks and enabled plugins to the same file.
  # Declared keys win on every switch, lists included; other keys are kept.
  programs.claude-code.mutableSettings = true;
  programs.claude-code.settings = {
    theme = "dark";
    includeCoAuthoredBy = true;
    permissions.allow = [
      "Bash(bazelisk:*)"
      "Bash(git:*)"
      "Bash(go:*)"
      "Bash(mage:*)"
      "Bash(make:*)"
    ];
  };
}
