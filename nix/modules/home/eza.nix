{ ... }:

{
  # ============================================================================
  # eza - Modern ls Replacement
  # ============================================================================

  programs.eza = {
    enable = true;

    # Enable helpful aliases
    enableFishIntegration = true;

    # Git integration
    git = true;

    # Icons support
    icons = "auto";

    # Additional options for eza
    extraOptions = [
      "--group-directories-first"
      "--header"
    ];
  };
}
