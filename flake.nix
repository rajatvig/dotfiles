{
  description = "Rajat's system configuration (macOS and Linux)";

  inputs = {
    # Nixpkgs - use unstable for latest packages
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # nix-darwin
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # home-manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nix-ai-tools for Claude Code and Codex
    llm-agents.url = "github:numtide/llm-agents.nix";

    # Claude Code plugins, linked into the config directory by claude-code.nix
    superpowers = {
      url = "github:obra/superpowers";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    karpathy-skills = {
      url = "github:multica-ai/andrej-karpathy-skills";
      flake = false;
    };

    # treefmt-nix for unified code formatting
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # fenix for Rust toolchains
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # lfk Kubernetes navigator (upstream is well ahead of nixpkgs)
    lfk = {
      url = "github:janosmiko/lfk";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # sofka - k9s alternative
    sofka = {
      url = "github:nklmilojevic/sofka";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    inputs@{ nixpkgs
    , treefmt-nix
    , ...
    }:
    let
      # Builders shared with downstream flakes that layer machine- or
      # employer-specific configuration on top of this one.
      lib = {
        mkDarwin = import ./nix/lib/darwin.nix { inherit inputs; };
        mkHome = import ./nix/lib/home.nix { inherit inputs; };
        mkNixos = import ./nix/lib/nixos.nix { inherit inputs; };
      };

      # Personal PGP key held in Keybase; imported into gnupg by the gpg modules
      # and used for git commit signing.
      identity = {
        name = "Rajat Vig";
        email = "rajat.vig@gmail.com";
        gpgKey = {
          fingerprint = "C13FDC84F25F7F3B9CF55DBFB09C1F9A7B79F225";
          shortId = "B09C1F9A7B79F225";
        };
      };

      forAllSystems = nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" ];
    in
    {
      inherit lib;

      # Darwin (macOS)
      darwinConfigurations.rajatvig-macbook = lib.mkDarwin {
        inherit identity;
        username = "rvig";
        dotfilesDir = "/Users/rvig/development/rajatvig/dotfiles";
      };

      # Linux (Home Manager)
      homeConfigurations."rajatvig@linux" = lib.mkHome {
        inherit identity;
        username = "rvig";
        dotfilesDir = "/home/rvig/development/rajatvig/dotfiles";
      };

      # Machines inside OrbStack on the Mac, which mounts the macOS checkout at
      # the same path. Configured from macOS with `make machines/orb/switch`.
      nixosConfigurations.orb-nix = lib.mkNixos {
        inherit identity;
        username = "rvig";
        uid = 501;
        system = "aarch64-linux";
        dotfilesDir = "/Users/rvig/development/rajatvig/dotfiles";
        modules = [ ./machines/orb/nix ];
      };

      homeConfigurations."rajatvig@orb-ubuntu" = lib.mkHome {
        inherit identity;
        username = "rvig";
        system = "aarch64-linux";
        dotfilesDir = "/Users/rvig/development/rajatvig/dotfiles";
        modules = [ ./machines/orb/ubuntu ];
      };

      # Formatters
      formatter = forAllSystems (
        system: treefmt-nix.lib.mkWrapper nixpkgs.legacyPackages.${system} (import ./treefmt.nix)
      );
    };
}
