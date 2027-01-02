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

  # GUI apps that resolve tools with `/usr/libexec/path_helper` (Lattice looking
  # for TeX) never see the shell's PATH, so list the Nix profiles for them.
  # Written as a real file: `environment.etc` would make it a symlink, and
  # path_helper skips symlinks in /etc/paths.d.
  system.activationScripts.postActivation.text = ''
    rm -f /etc/paths.d/nix
    printf '%s\n' /etc/profiles/per-user/${username}/bin /run/current-system/sw/bin >/etc/paths.d/nix
    chmod 644 /etc/paths.d/nix
  '';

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
