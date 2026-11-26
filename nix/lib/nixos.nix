{ inputs }:

# Build a NixOS system for one machine, with the home-manager configuration
# applied as part of the system. The machine itself (users, networking, boot)
# comes from `modules`, e.g. ../../machines/orb.
{ username
, identity
  # Passed to the machine module, which creates the account.
, uid ? 1000
, system ? "x86_64-linux"
, homeDirectory ? "/home/${username}"
, dotfilesDir ? "${homeDirectory}/dotfiles"
, modules ? [ ]
, homeModules ? [ ]
}:

let
  inherit (inputs)
    nixpkgs
    home-manager
    nix-ai-tools
    fenix
    ;

  specialArgs = {
    inherit
      inputs
      username
      uid
      identity
      dotfilesDir
      ;
  };
in
nixpkgs.lib.nixosSystem {
  inherit system specialArgs;

  modules = [
    {
      nixpkgs.config.allowUnfree = true;
      nixpkgs.overlays = [
        fenix.overlays.default
        (final: prev: {
          claude-code = nix-ai-tools.packages.${system}.claude-code;
        })
      ];
    }

    home-manager.nixosModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = specialArgs;
        backupFileExtension = "backup-stow";

        users.${username} = {
          imports = [
            ../home.nix
            ../modules/linux/shell.nix
            ../modules/linux/ssh.nix
            ../modules/linux/gpg.nix
          ] ++ homeModules;

          home.homeDirectory = homeDirectory;
        };
      };
    }
  ] ++ modules;
}
