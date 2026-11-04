{ ... }:

{
  # ============================================================================
  # Atuin - Shell History Search
  # ============================================================================

  programs.atuin = {
    enable = true;

    # Shell integrations
    enableZshIntegration = true;
    enableFishIntegration = true;

    # Atuin settings
    settings = {
      # Search mode: prefix, fulltext, fuzzy, skim
      search_mode = "fuzzy";

      # Filter mode for search: global, host, session, directory
      filter_mode = "global";

      # Style: auto, full, compact
      style = "auto";

      # Show preview of command output
      show_preview = true;

      # Inline height (number of lines)
      inline_height = 20;

      # Enter accepts immediately
      enter_accept = true;
    };
  };
}
