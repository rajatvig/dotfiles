{ inputs }:

# Build a nix-darwin system for one machine. Downstream flakes call this with
# their own identity and extra modules instead of forking the repository.
{ username
, identity
  # Must match the existing account (`id -u`); nix-darwin refuses to activate otherwise.
, uid ? 501
, system ? "aarch64-darwin"
, dotfilesDir ? "/Users/${username}/dotfiles"
, modules ? [ ]
, homeModules ? [ ]
}:

let
  inherit (inputs)
    nix-darwin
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
nix-darwin.lib.darwinSystem {
  inherit system specialArgs;

  modules = [
    ../modules/darwin/configuration.nix

    {
      nixpkgs.hostPlatform = system;
      nixpkgs.overlays = [
        fenix.overlays.default
        (final: prev: {
          claude-code = nix-ai-tools.packages.${system}.claude-code;
          # e2e pty tests time out in unsandboxed darwin builds (NixOS/nixpkgs#575388)
          atuin = prev.atuin.overrideAttrs (old: {
            doCheck = false;
          });
          # install check pulls in getent-netbsd, whose patch is broken on nixpkgs-unstable
          kn = prev.kn.overrideAttrs (old: {
            doInstallCheck = false;
            installCheckPhase = "";
          });
        })
      ];
    }

    home-manager.darwinModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = specialArgs;
        backupFileExtension = "backup-stow";

        users.${username} = {
          imports = [
            ../home.nix
            ../modules/darwin/shell.nix
            ../modules/darwin/gpg.nix
            ../modules/darwin/colima.nix
          ] ++ homeModules;

          home.homeDirectory = "/Users/${username}";
        };
      };
    }
  ] ++ modules;
}
