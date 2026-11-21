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
      magnification = true;
      showAppExposeGestureEnabled = true;

      persistent-apps = [
        "/Applications/Dia.app"
        "/Applications/Zed.app"
      ];
      persistent-others = [
        {
          folder = {
            path = "/Applications";
            arrangement = "name";
            displayas = "folder";
            showas = "automatic";
          };
        }
        {
          folder = {
            path = "/Users/${username}/Downloads";
            arrangement = "name";
            displayas = "folder";
            showas = "automatic";
          };
        }
      ];

      # Hot corners
      wvous-tl-corner = 3; # Application Windows
      wvous-tr-corner = 5; # Start Screen Saver
      wvous-bl-corner = 13; # Lock Screen
      wvous-br-corner = 4; # Desktop
    };

    # ==========================================================================
    # Window Manager (Stage Manager, desktop, tiling)
    # ==========================================================================

    WindowManager = {
      GloballyEnabled = false; # Stage Manager off
      AutoHide = false;
      AppWindowGroupingBehavior = true; # Show an app's windows all at once
      HideDesktop = true; # Hide desktop items in Stage Manager
      StandardHideWidgets = false;
      StageManagerHideWidgets = false;
      EnableTiledWindowMargins = false;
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
      ShowHardDrivesOnDesktop = false;
      ShowMountedServersOnDesktop = true;
      ShowRemovableMediaOnDesktop = true;
      FXPreferredViewStyle = "clmv"; # Column view
      FXRemoveOldTrashItems = true; # Empty trash items after 30 days
      NewWindowTarget = "Home";
      _FXShowPosixPathInTitle = true;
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
      ApplePressAndHoldEnabled = false; # Key repeat instead of the accent menu
      "com.apple.keyboard.fnState" = true; # F1, F2, ... act as standard function keys
      NSAutomaticCapitalizationEnabled = true;
      NSAutomaticPeriodSubstitutionEnabled = true;

      # Trackpad & Mouse
      "com.apple.mouse.tapBehavior" = 1; # Tap to click
      "com.apple.trackpad.enableSecondaryClick" = true;
      "com.apple.trackpad.forceClick" = true;
      "com.apple.trackpad.scaling" = 1.0; # Tracking speed
      "com.apple.springing.enabled" = true; # Spring-loaded folders
      "com.apple.springing.delay" = 0.5;

      # UI Elements
      AppleInterfaceStyleSwitchesAutomatically = true; # Auto light/dark
      NSTableViewDefaultSizeMode = 1; # Sidebar icon size (small)
      AppleShowScrollBars = "WhenScrolling";
      AppleTemperatureUnit = "Celsius";
    };

    # ==========================================================================
    # Trackpad Settings
    # ==========================================================================

    trackpad = {
      Clicking = true; # Tap to click
      TrackpadRightClick = true; # Two-finger secondary click
      Dragging = false;
      DragLock = false;
      TrackpadThreeFingerDrag = false;
      FirstClickThreshold = 1; # Medium click pressure
      SecondClickThreshold = 1; # Medium force-click pressure
      ActuateDetents = true; # Haptic feedback
      ForceSuppressed = false; # Force click enabled
      TrackpadMomentumScroll = true;
      TrackpadPinch = true;
      TrackpadRotate = true;
      TrackpadTwoFingerDoubleTapGesture = true; # Smart zoom
      TrackpadTwoFingerFromRightEdgeSwipeGesture = 3; # Notification Center
      TrackpadThreeFingerTapGesture = 0; # Look up via force click, not tap
      TrackpadThreeFingerHorizSwipeGesture = 2; # Swipe between full-screen apps
      TrackpadThreeFingerVertSwipeGesture = 2; # Mission Control / App Exposé
      TrackpadFourFingerHorizSwipeGesture = 2;
      TrackpadFourFingerVertSwipeGesture = 2;
      TrackpadFourFingerPinchGesture = 2; # Launchpad / Show Desktop
    };

    # ==========================================================================
    # Keyboard
    # ==========================================================================

    hitoolbox.AppleFnUsageType = "Show Emoji & Symbols";

    # ==========================================================================
    # Screen Capture Settings
    # ==========================================================================

    screencapture = {
      location = "~/Desktop";
      type = "png";
      show-thumbnail = true;
    };

    # ==========================================================================
    # Menu Bar Settings
    # ==========================================================================

    menuExtraClock = {
      ShowDate = 1; # Show date in menu bar
      ShowDayOfWeek = true;
      ShowAMPM = true;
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
    sudo -u ${username} defaults write com.apple.finder WarnOnEmptyTrash -bool false 2>/dev/null || true

    # Free Cmd+Space for Raycast: disable the "Show Spotlight search" shortcut (run as user)
    sudo -u ${username} defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 \
      '<dict><key>enabled</key><false/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>1048576</integer></array><key>type</key><string>standard</string></dict></dict>' 2>/dev/null || true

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

    # Push the written defaults into the running session; without this, settings read by the
    # HID system (com.apple.keyboard.fnState, key repeat) only take effect after a logout
    sudo -u ${username} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true

    echo "Custom macOS settings applied"
  '';
}
