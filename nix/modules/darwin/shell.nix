{ config, dotfilesDir, ... }:

{
  # ============================================================================
  # macOS-specific Shell Configuration
  # ============================================================================

  # ============================================================================
  # Environment Variables
  # ============================================================================

  home.sessionVariables = {
    HOMEBREW_PREFIX = "/opt/homebrew";
  };

  # ============================================================================
  # Session Path
  # ============================================================================

  home.sessionPath = [
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
  ];

  # ============================================================================
  # Zsh - Homebrew Integration
  # ============================================================================

  programs.zsh.profileExtra = ''
    eval "$($HOMEBREW_PREFIX/bin/brew shellenv)"
  '';

  # ============================================================================
  # Git - macOS-specific Settings
  # ============================================================================

  programs.git.settings = {
    # Use macOS keychain for credentials
    credential.helper = "osxkeychain";

    # Safe directory for dotfiles repo
    safe.directory = dotfilesDir;
  };

  # ============================================================================
  # Terminal Emulator Configurations
  # ============================================================================

  # Terminal emulator configs that are macOS-specific or primarily used on macOS
  # These are kept as source files for simplicity

  home.file = {
    # Alacritty - GPU-accelerated terminal emulator
    ".config/alacritty".source = ../../../config/.config/alacritty;

    # WezTerm - GPU-accelerated terminal with advanced features
    ".wezterm.lua".source = ../../../config/.wezterm.lua;

    # Ghostty - Native macOS terminal
    ".config/ghostty".source = ../../../config/.config/ghostty;

    # Warp - AI-powered terminal (macOS only)
    ".warp".source = ../../../config/.warp;

    ".bazelrc".text = ''
      build --strategy=KotlinCompile=worker
      build --sandbox_tmpfs_path=/tmp
      startup --output_user_root=${config.home.homeDirectory}/Library/Caches/bazel
    '';
  };
}
