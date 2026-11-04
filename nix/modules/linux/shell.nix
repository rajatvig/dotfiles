{ dotfilesDir, ... }:

{
  # ============================================================================
  # Linux-specific Shell Configuration
  # ============================================================================

  # Add nix paths (standalone home-manager doesn't auto-source these)
  programs.fish.interactiveShellInit = ''
    fish_add_path --prepend ~/.nix-profile/bin
    fish_add_path --prepend ~/.local/state/home-manager/gcroots/current-home/home-path/bin
  '';

  home.file = {
    ".bazelrc".text = ''
      build --strategy=KotlinCompile=worker
      build --sandbox_tmpfs_path=/tmp
    '';
  };

  # ============================================================================
  # Git - Linux-specific Settings
  # ============================================================================

  programs.git.settings = {
    # Use libsecret for credential storage on Linux
    credential.helper = "libsecret";

    # Safe directory for dotfiles repo
    safe.directory = dotfilesDir;
  };
}
