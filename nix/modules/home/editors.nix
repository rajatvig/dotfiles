{
  config,
  pkgs,
  lib,
  username,
  ...
}:

let
  # Garden's development/editors trees
  editorsDir = "${config.home.homeDirectory}/development/development/editors";
in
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

  # These are Garden trees (config/.config/garden/garden.yaml, root ~/development),
  # checked out by `make garden/grow`; the links dangle until then.
  # mkOutOfStoreSymlink allows in-place editing without Nix rebuilds.

  home.file = {
    # NvChad - Neovim configuration framework
    ".config/nvim".source = config.lib.file.mkOutOfStoreSymlink "${editorsDir}/nvchad";

    # Doom Emacs - Emacs configuration framework
    ".config/emacs".source = config.lib.file.mkOutOfStoreSymlink "${editorsDir}/doomemacs";
  };
}
