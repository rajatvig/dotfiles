{ config, pkgs, lib, username, ... }:

{
  # ============================================================================
  # Editor Configurations
  # ============================================================================

  # ============================================================================
  # Helix - Modern Modal Editor
  # ============================================================================

  programs.helix = {
    enable = true;

    settings = {
      theme = "base16_transparent";

      editor = {
        line-number = "relative";
        file-picker = {
          hidden = false;
        };
      };
    };
  };

  # ============================================================================
  # External Editor Installations (Out-of-Store Symlinks)
  # ============================================================================

  # These editors are managed as separate git repositories outside the dotfiles
  # Use mkOutOfStoreSymlink to allow in-place editing without Nix rebuilds

  home.file = {
    # NvChad - Neovim configuration framework
    # Located in development/editors for easy updates and customization
    ".config/nvim".source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/development/development/editors/nvchad";

    # Doom Emacs - Emacs configuration framework
    # Located in development/editors for easy updates and customization
    ".config/emacs".source = config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/development/development/editors/doomemacs";
  };
}
