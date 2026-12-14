{ inputs }:

# Build a standalone home-manager configuration for a Linux host. Downstream
# flakes call this with their own identity and extra modules.
{ username
, identity
, system ? "x86_64-linux"
, homeDirectory ? "/home/${username}"
, dotfilesDir ? "${homeDirectory}/dotfiles"
, modules ? [ ]
}:

let
  inherit (inputs)
    nixpkgs
    home-manager
    llm-agents
    fenix
    ;
  cache = import ./cache.nix;
in
home-manager.lib.homeManagerConfiguration {
  pkgs = import nixpkgs {
    inherit system;
    config.allowUnfree = true;
  };

  extraSpecialArgs = {
    inherit
      inputs
      username
      identity
      dotfilesDir
      ;
  };

  modules = [
    ../home.nix
    ../modules/linux/shell.nix
    ../modules/linux/ssh.nix
    ../modules/linux/gpg.nix

    ({ pkgs, ... }: {
      home.homeDirectory = homeDirectory;

      # Standalone home-manager owns the user's nix.conf. The single-user
      # installer writes none, so flakes are enabled here, along with the binary
      # cache: a single-user install trusts its own user, so both take effect.
      # nix.settings needs nix.package to render the file.
      nix.package = pkgs.nix;
      nix.settings = {
        experimental-features = [ "nix-command" "flakes" ];
        extra-substituters = cache.substituters;
        extra-trusted-public-keys = cache.trusted-public-keys;
      };
      nixpkgs.overlays = [
        fenix.overlays.default
        (import ./llm-agents.nix llm-agents)
      ];
    })
  ] ++ modules;
}
