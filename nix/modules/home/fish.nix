{ ... }:

{
  # ============================================================================
  # Fish Shell Configuration
  # ============================================================================

  programs.fish = {
    enable = true;

    # ============================================================================
    # Interactive Shell Initialization
    # ============================================================================

    interactiveShellInit = ''
      # Disable fish greeting
      set -g fish_greeting

      # GPG configuration for signing
      set -gx GPG_TTY (tty)

      # Initialize mise (development tool manager)
      mise activate fish | source
    '';

    # ============================================================================
    # Shell Abbreviations
    # ============================================================================

    shellAbbrs = {
      # Docker abbreviations
      d = "docker";

      # Directory navigation
      ".." = "cd ..";
      "..." = "cd ../..";
      "...." = "cd ../../..";

      # Terraform
      tf = "terraform";
      tfi = "terraform init";
      tfp = "terraform plan";
      tfa = "terraform apply";
      tfd = "terraform destroy";

      # Misc
      vim = "nvim";
      cat = "bat";
    };

    # ============================================================================
    # Shell Functions
    # ============================================================================

    # All functions are kept as source files in ~/.config/fish/functions/
    # See home.file section below for symlinking
  };

  # ============================================================================
  # Fish Configuration Files (Source)
  # ============================================================================

  # Keep all Fish functions, completions, and config as source files
  # Flattened from previous plugin-based structure

  home.file = {
    # Custom functions, linked file by file so other modules can add their own
    ".config/fish/functions" = {
      source = ../../../config/.config/fish/functions;
      recursive = true;
    };

    # Configuration files
    ".config/fish/conf.d/television-keybindings.fish".source =
      ../../../config/.config/fish/conf.d/television-keybindings.fish;
    ".config/fish/conf.d/to.fish".source = ../../../config/.config/fish/conf.d/to.fish;

    # Shell completions
    ".config/fish/completions".source = ../../../config/.config/fish/completions;
  };
}
