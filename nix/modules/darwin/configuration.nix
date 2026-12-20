{
  pkgs,
  username,
  uid,
  ...
}:

let
  cache = import ../../lib/cache.nix;
in
{
  # ============================================================================
  # Module Imports
  # ============================================================================

  imports = [
    ./homebrew.nix
    ./system-defaults.nix
  ];

  # ============================================================================
  # System Settings
  # ============================================================================

  # Enable nix-darwin
  system.stateVersion = 5;

  # ============================================================================
  # User Configuration
  # ============================================================================

  # Set primary user for user-specific settings (Homebrew, macOS defaults)
  system.primaryUser = username;

  # nix-darwin only applies the login shell to accounts it knows about, and
  # only accepts shells listed in /etc/shells.
  users.knownUsers = [ username ];
  users.users.${username} = {
    inherit uid;
    name = username;
    home = "/Users/${username}";
    shell = pkgs.fish;
  };
  environment.shells = [ pkgs.fish ];

  # ============================================================================
  # Nix Configuration
  # ============================================================================

  # Disable nix-darwin's Nix management (using Determinate Nix)
  # Nix is managed by Determinate Nix installer via /etc/nix/nix.conf
  nix.enable = false;

  # Determinate's nix.conf includes this file, the only place to add a binary
  # cache: the user is not a trusted user, so a flake `nixConfig` is ignored.
  environment.etc."nix/nix.custom.conf" = {
    text = ''
      extra-substituters = ${toString cache.substituters}
      extra-trusted-public-keys = ${toString cache.trusted-public-keys}
    '';
    # The comment-only file the Determinate installer writes, which nix-darwin
    # may replace without asking.
    knownSha256Hashes = [ "3bd68ef979a42070a44f8d82c205cfd8e8cca425d91253ec2c10a88179bb34aa" ];
  };

  # Allow unfree packages (for some casks)
  nixpkgs.config.allowUnfree = true;

  # Override fish to skip failing tests
  nixpkgs.overlays = [
    (self: super: {
      fish = super.fish.overrideAttrs (oldAttrs: {
        doCheck = false;
      });
    })
  ];

  # ============================================================================
  # Programs
  # ============================================================================

  # Enable shells
  programs.fish.enable = true;
  programs.zsh.enable = true;

  # ============================================================================
  # Security
  # ============================================================================

  # Enable Touch ID for sudo (new syntax)
  security.pam.services.sudo_local.touchIdAuth = true;
}
