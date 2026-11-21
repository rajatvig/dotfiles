_:

{
  # ============================================================================
  # mise - Development Tool Version Manager
  # ============================================================================
  # mise is focused on per-project language runtime version management.
  # All other tools are managed via Nix (see packages.nix).

  programs.mise = {
    enable = true;

    # Fish activation comes from the module's default integration. Zsh is
    # activated by the oh-my-zsh "mise" plugin (see zsh.nix), so skip it here
    # to avoid activating twice.
    enableZshIntegration = false;

    # Written to ~/.config/mise/config.toml as a symlink to the Nix store.
    # Downstream modules can merge their own tools or settings into this.
    globalConfig.settings = {
      experimental = true;
      disable_backends = [ "asdf" ];
      paranoid = true;
    };
  };
}
