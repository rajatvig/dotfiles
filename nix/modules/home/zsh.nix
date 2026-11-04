{ ... }:

{
  # ============================================================================
  # Zsh Shell Configuration
  # ============================================================================

  programs.zsh = {
    enable = true;

    # Oh My Zsh configuration
    oh-my-zsh = {
      enable = true;

      # Update settings
      extraConfig = ''
        zstyle ':omz:update' mode reminder
        zstyle ':omz:update' frequency 13
      '';

      # Plugins
      plugins = [
        "git"
        "bazel"
        "direnv"
        "docker"
        "gcloud"
        "grc"
        "kubectl"
        "zoxide"
        "gitignore"
        "terraform"
        "mise"
      ];
    };

    # Interactive shell initialization
    initContent = ''
      # GPG configuration for signing
      export GPG_TTY=$(tty)
    '';
  };
}
