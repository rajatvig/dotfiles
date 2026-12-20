{
  config,
  lib,
  pkgs,
  ...
}:

{
  # ============================================================================
  # GitHub CLI (gh)
  # ============================================================================

  programs.gh = {
    enable = true;

    # Static configuration settings
    # These are written to ~/.config/gh/config.yml as a symlink to Nix store
    settings = {
      # What protocol to use when performing git operations
      git_protocol = "ssh";

      # What editor gh should run when creating issues, pull requests, etc
      # Blank will refer to environment
      editor = "";

      # When to interactively prompt
      # This is a global config that cannot be overridden by hostname
      prompt = "enabled";

      # A pager program to send command output to
      # Set to "cat" to disable the pager
      pager = "";

      version = "1";
    };

    # hosts.yml is NOT managed by Nix — `gh auth login` writes it during bootstrap
    # (see BOOTSTRAP.md) and keeps the OAuth token in the OS keychain. Do not set
    # hosts here.
  };
}
