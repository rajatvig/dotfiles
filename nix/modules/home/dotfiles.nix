{ dotfilesDir, config, ... }:

{
  # ============================================================================
  # Miscellaneous Dotfiles
  # ============================================================================

  # Additional dotfiles that don't have dedicated home-manager modules
  # These are kept as source files for simplicity

  home.file = {
    # Doom Emacs personal configuration (mutable — doom writes custom.el here)
    ".config/doom".source = config.lib.file.mkOutOfStoreSymlink
      "${dotfilesDir}/config/.config/doom";

    # Development tool configs
    ".editorconfig".source = ../../../config/.editorconfig;
    ".pypirc".source = ../../../config/.pypirc;

    # Language-specific configs
    ".ocamlinit".source = ../../../config/.ocamlinit;

    # Additional .config directories
    ".config/kn".source = ../../../config/.config/kn;
    ".config/op".source = ../../../config/.config/op;
    ".config/topgrade.toml".source = ../../../config/.config/topgrade.toml;

    # gitui - TUI for git
    ".config/gitui".source = ../../../config/.config/gitui;

    # mise - development tool version manager (keep as-is)
    ".config/mise".source = ../../../config/.config/mise;
  };
}
