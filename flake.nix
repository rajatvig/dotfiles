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
    nix-ai-tools.url = "github:numtide/nix-ai-tools";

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
      };

      # PGP key held in Keybase; imported into gnupg by the gpg modules and used
      # for git commit signing.
      identity = {
        name = "Rajat Vig";
        email = "rajat.vig@gmail.com";
        gpgKey = {
          fingerprint = "9CA28906485719273D3C716DF4A87D86D65E6118";
          shortId = "F4A87D86D65E6118";
        };
      };

      forAllSystems = nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" ];
    in
    {
      inherit lib;

      # Darwin (macOS)
      darwinConfigurations.rajatvig-macbook = lib.mkDarwin {
        inherit identity;
        username = "rajatvig";
      };

      # Linux (Home Manager)
      homeConfigurations."rajatvig@linux" = lib.mkHome {
        inherit identity;
        username = "rajatvig";
      };

      # Formatters
      formatter = forAllSystems (
        system: treefmt-nix.lib.mkWrapper nixpkgs.legacyPackages.${system} (import ./treefmt.nix)
      );
    };
}
