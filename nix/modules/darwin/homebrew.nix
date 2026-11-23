{ ... }:

{
  # ============================================================================
  # Homebrew Configuration
  # ============================================================================

  homebrew = {
    enable = true;

    onActivation = {
      cleanup = "zap"; # zap packages not listed in config
      autoUpdate = false; # Don't auto-update during rebuild
      upgrade = false; # Don't auto-upgrade during rebuild
      extraFlags = [ "--force" ]; # required by brew bundle >= 4.x for --cleanup
    };

    # Custom Homebrew taps. Homebrew 6.0 enabled HOMEBREW_REQUIRE_TAP_TRUST,
    # which aborts `brew bundle` for non-official taps that aren't trusted;
    # `trusted = true` emits `trusted: true` in the Brewfile so activation
    # doesn't need a manual `brew trust`.
    taps = [
      {
        name = "chainguard-dev/tap";
        trusted = true;
      }
    ];

    # GUI Applications
    casks = [
      # ========================================================================
      # Essential Apps
      # ========================================================================
      "1password"
      "1password-cli"
      "gpg-suite-no-mail"
      "keybase"
      "raycast"
      "viscosity" # VPN client

      # ========================================================================
      # Browsers
      # ========================================================================
      "thebrowsercompany-dia"
      "brave-browser"
      "firefox"
      "google-chrome"

      # ========================================================================
      # Terminal Emulators
      # ========================================================================
      "warp"
      "ghostty"

      # ========================================================================
      # IDEs & Editors
      # ========================================================================
      "zed"
      "emacs-app"
      "rustrover"
      "goland"

      # ========================================================================
      # Development - Utilities
      # ========================================================================
      "gitup-app"

      # ========================================================================
      # Productivity
      # ========================================================================
      "notion"
      "miro"
      "keepingyouawake" # Prevent sleep
      "appcleaner" # Uninstaller
      "orbstack"

      # ========================================================================
      # Claude/ChatGPT
      # ========================================================================
      "chatgpt"
      "claude"
      "claude-devtools"
      "codex"

      # ========================================================================
      # Communication
      # ========================================================================
      "slack"
      "discord"
      "zoom"
      "whatsapp"

      # ========================================================================
      # Media & Entertainment
      # ========================================================================
      "spotify"
      "vlc"
      "transmission" # Torrents

      # ========================================================================
      # Cloud Storage & Sync
      # ========================================================================
      "google-drive"

      # ========================================================================
      # Specialized Tools
      # ========================================================================
      "excalidrawz" # Diagramming

      # ========================================================================
      # Fonts
      # ========================================================================
      "font-camingocode"
      "font-great-vibes"
      "font-hack-nerd-font"
      "font-iosevka"
      "font-monoid"
      "font-powerline-symbols"
      "font-victor-mono"
      "font-victor-mono-nerd-font"
    ];

    # Homebrew Formulas (only for packages not in nixpkgs)
    brews = [
      "chainctl" # Chainguard CLI (not available in nixpkgs)
    ];
  };
}
