{ username, ... }:

{
  # ============================================================================
  # macOS System Defaults
  # ============================================================================

  system.defaults = {
    # ==========================================================================
    # Dock Settings
    # ==========================================================================

    dock = {
      autohide = true;
      autohide-delay = 0.0;
      autohide-time-modifier = 0.0;
      orientation = "bottom";
      show-recents = false;
      showhidden = true;
      tilesize = 48;
    };

    # ==========================================================================
    # Finder Settings
    # ==========================================================================

    finder = {
      AppleShowAllExtensions = true;
      FXEnableExtensionChangeWarning = false;
      ShowPathbar = true;
      ShowStatusBar = true;
      QuitMenuItem = true;
      ShowExternalHardDrivesOnDesktop = true;
      FXPreferredViewStyle = "clmv"; # Column view
    };

    # ==========================================================================
    # Global macOS Settings (NSGlobalDomain)
    # ==========================================================================

    NSGlobalDomain = {
      # Extensions and files
      AppleShowAllExtensions = true;

      # Keyboard
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
      AppleKeyboardUIMode = 3; # Full keyboard access for all controls

      # Trackpad & Mouse
      "com.apple.mouse.tapBehavior" = 1; # Tap to click

      # UI Elements
      NSTableViewDefaultSizeMode = 1; # Sidebar icon size (small)
      AppleShowScrollBars = "WhenScrolling";
      AppleTemperatureUnit = "Celsius";
    };

    # ==========================================================================
    # Trackpad Settings
    # ==========================================================================

    trackpad = {
      Clicking = true; # Tap to click
    };

    # ==========================================================================
    # Screen Capture Settings
    # ==========================================================================

    screencapture = {
      location = "~/Desktop";
      type = "png";
    };

    # ==========================================================================
    # Menu Bar Settings
    # ==========================================================================

    menuExtraClock = {
      ShowDate = 1; # Show date in menu bar
    };
  };

  # ============================================================================
  # Custom Settings via Activation Scripts
  # ============================================================================
  # Some settings cannot be managed declaratively and require activation scripts
  # Note: Activation scripts run as root, so user-specific commands need sudo -u

  system.activationScripts.postActivation.text = ''
    # Show ~/Library folder (run as user)
    sudo -u ${username} chflags nohidden /Users/${username}/Library 2>/dev/null || true

    # Show /Volumes folder (system-wide)
    chflags nohidden /Volumes 2>/dev/null || true

    # LaunchPad grid layout (run as user)
    sudo -u ${username} defaults write com.apple.dock springboard-rows -int 10 2>/dev/null || true
    sudo -u ${username} defaults write com.apple.dock springboard-columns -int 10 2>/dev/null || true
    sudo -u ${username} defaults write com.apple.dock ResetLaunchPad -bool true 2>/dev/null || true

    # Finder settings not supported declaratively (run as user)
    sudo -u ${username} defaults write com.apple.finder QLEnableTextSelection -bool true 2>/dev/null || true
    sudo -u ${username} defaults write com.apple.finder _FXShowPosixPathInTitle -bool true 2>/dev/null || true

    # Avoid creating .DS_Store files on network volumes (run as user)
    sudo -u ${username} defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true 2>/dev/null || true

    # Three finger swipe gesture (not supported declaratively, run as user)
    sudo -u ${username} defaults -currentHost write NSGlobalDomain com.apple.trackpad.threeFingerSwipeGesture -int 1 2>/dev/null || true
    sudo -u ${username} defaults write NSGlobalDomain com.apple.trackpad.threeFingerSwipeGesture -int 1 2>/dev/null || true

    # Flycut clipboard manager settings (run as user)
    sudo -u ${username} defaults write com.generalarcade.flycut rememberNum -int 60 2>/dev/null || true
    sudo -u ${username} defaults write com.generalarcade.flycut loadOnStartup -bool true 2>/dev/null || true
    sudo -u ${username} defaults write com.generalarcade.flycut pasteMovesToTop -bool true 2>/dev/null || true
    sudo -u ${username} defaults write com.generalarcade.flycut removeDuplicates -bool true 2>/dev/null || true

    # Battery menu bar - show percentage (run as user)
    sudo -u ${username} defaults write com.apple.menuextra.battery ShowPercent -string "YES" 2>/dev/null || true

    echo "Custom macOS settings applied"
  '';
}
