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
    nix-ai-tools
    fenix
    ;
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

    {
      home.homeDirectory = homeDirectory;
      nixpkgs.overlays = [
        fenix.overlays.default
        (final: prev: {
          claude-code = nix-ai-tools.packages.${system}.claude-code;
        })
      ];
    }
  ] ++ modules;
}
