{ username, ... }:

{
  # ============================================================================
  # Module Imports (Cross-Platform)
  # ============================================================================

  imports = [
    ./modules/home/environment.nix
    ./modules/home/packages.nix
    ./modules/home/fish.nix
    ./modules/home/starship.nix
    ./modules/home/tools.nix
    ./modules/home/mise.nix
    ./modules/home/editors.nix
    ./modules/home/editorconfig.nix
    ./modules/home/git.nix
    ./modules/home/gh.nix
    ./modules/home/go.nix
    ./modules/home/python.nix
    ./modules/home/k8s.nix
    ./modules/home/gcloud.nix
    ./modules/home/llm-agents.nix
    ./modules/home/claude-code.nix
    ./modules/home/zellij.nix
    ./modules/home/aspell.nix
    ./modules/home/htop.nix
    ./modules/home/zsh.nix
    ./modules/home/eza.nix
    ./modules/home/atuin.nix
    ./modules/home/btop.nix
    ./modules/home/television.nix
    ./modules/home/dotfiles.nix
    ./modules/home/garden.nix
    ./modules/home/ghr.nix
    # ./modules/home/lfk.nix
    # ./modules/home/sofka.nix
  ];

  # ============================================================================
  # Home Manager
  # ============================================================================

  home = {
    inherit username;
    # homeDirectory is set in platform-specific files (darwin.nix, linux.nix)
    stateVersion = "24.11";
    # nixpkgs-unstable version string diverges from home-manager release version
    enableNixpkgsReleaseCheck = false;
  };

  # Let Home Manager install and manage itself
  programs.home-manager.enable = true;

  # Skip the generated reference manpage. On nixpkgs-unstable + home-manager
  # master, building it evaluates the `home.services` option docs, which import
  # nixpkgs' refactored `systemd/service.nix` and fail to evaluate. Disabling it
  # sidesteps the upstream doc-eval incompatibility.
  manual.manpages.enable = false;
}
