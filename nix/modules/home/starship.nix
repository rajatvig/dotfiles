{ ... }:

{

  # ============================================================================
  # Starship Prompt
  # ============================================================================

  programs.starship = {
    enable = true;

    settings = {
      # Don't print a new line at the start of the prompt
      add_newline = false;

      # Replace the "❯" symbol in the prompt with "➜"
      character = {
        format = "$symbol  ";
        success_symbol = "[➜](bold green)";
        error_symbol = "[➜](bold red)";
      };

      # Enable kubernetes context display. Context aliases (kubernetes.contexts)
      # are left to downstream layers that know their cluster naming.
      kubernetes.disabled = false;
    };
  };

}
