{ ... }:

{
  # ============================================================================
  # CLI Tool Configurations
  # ============================================================================

  # ============================================================================
  # bat - cat replacement with syntax highlighting
  # ============================================================================

  programs.bat = {
    enable = true;

    config = {
      # Use Catppuccin Mocha theme
      theme = "Catppuccin Mocha";

      # Pager settings
      pager = "less -FR";

      # Show line numbers
      style = "numbers,changes,header";
    };
  };

  # ============================================================================
  # direnv - environment switcher for the shell
  # ============================================================================

  programs.direnv = {
    enable = true;

    # Enable nix-direnv for better Nix integration
    nix-direnv.enable = true;

    # Fish integration is automatically enabled when programs.fish is enabled

    # Custom direnv stdlib functions
    stdlib = ''
      # Custom use_node function for mise integration
      use_node() {
        cat .node-version | xargs -I node-version mise use node@node-version
        layout node
      }

      # Custom use_nvm function for mise integration
      use_nvm() {
        cat .nvmrc | cut -c 2- | xargs -I node-version mise use node@node-version
        layout node
      }

      # Custom use_python function for mise integration
      use_python() {
        mise use python@$1
        local python_root=~/development/development/tools/mise/installs/python/$1
        layout_python "$python_root/bin/python"
      }
    '';
  };

  # ============================================================================
  # fzf - command-line fuzzy finder
  # ============================================================================

  programs.fzf = {
    enable = true;

    # Default command uses fd
    defaultCommand = "fd --type f";

    # Additional options
    defaultOptions = [
      "--height 40%"
      "--border"
    ];

    # Let Atuin own Ctrl-R; disable fzf's history-widget binding (generic +
    # fish, since fish is the primary shell).
    historyWidget.command = "";
    historyWidget.fish.command = "";

    # Fish integration is automatically enabled when programs.fish is enabled
  };

  # ============================================================================
  # zoxide - smarter cd command
  # ============================================================================

  programs.zoxide = {
    enable = true;
  };
}
