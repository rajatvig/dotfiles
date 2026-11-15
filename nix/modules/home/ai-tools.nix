{ pkgs, ... }:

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
