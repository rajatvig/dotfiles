{
  description = "Work layer over rajatvig/dotfiles";

  # The Makefile overrides this input with a local checkout of the upstream
  # repository (git+file://$DOTFILES), so a private upstream never has to be
  # fetched from GitHub and its HEAD acts as the lock.
  inputs.dotfiles.url = "github:rajatvig/dotfiles";

  outputs =
    { dotfiles, ... }:
    let
      # Work identity. The GPG key lives in Keybase; the upstream gpg modules
      # import it for commit signing, and git.nix uses name/email/shortId.
      identity = {
        name = "Ada Lovelace";
        email = "ada@example.com";
        gpgKey = {
          fingerprint = "0123456789ABCDEF0123456789ABCDEF01234567";
          shortId = "89ABCDEF01234567";
        };
      };

      # Writable checkout of the upstream repository. Doom Emacs writes into it,
      # the ghr dashboard tracks it, and `make garden/refresh` updates its manifest.
      # Keep in sync with DOTFILES in the Makefile.
      dotfilesDir = home: "${home}/development/rajatvig/dotfiles";
    in
    {
      # macOS laptop. darwin-rebuild defaults to the machine hostname, which is
      # often not under your control, so the Makefile pins this name instead.
      darwinConfigurations.work-laptop = dotfiles.lib.mkDarwin {
        inherit identity;
        username = "ada";
        dotfilesDir = dotfilesDir "/Users/ada";
        modules = [ ./nix/homebrew.nix ]; # extra nix-darwin modules
        homeModules = [ ./nix/work.nix ]; # extra home-manager modules
      };

      # Linux host (cloud development VM, container-based workstation, ...)
      homeConfigurations."ada@linux" = dotfiles.lib.mkHome {
        inherit identity;
        username = "ada";
        dotfilesDir = dotfilesDir "/home/ada";
        modules = [
          ./nix/work.nix
          ./nix/workstation.nix
        ];
      };

      # GCP Cloud Workstation, configured from the Mac by the
      # machines/workstation/* targets. The account there is always `user`.
      homeConfigurations."user@workstation" = dotfiles.lib.mkHome {
        inherit identity;
        username = "user";
        dotfilesDir = dotfilesDir "/home/user";
        modules = [
          ./nix/work.nix
          ./nix/workstation.nix
        ];
      };

      formatter = dotfiles.formatter;
    };
}
