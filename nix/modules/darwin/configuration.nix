{ pkgs, username, uid, ... }:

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
