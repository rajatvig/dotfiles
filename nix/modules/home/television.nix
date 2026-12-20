{ ... }:

{
  # ============================================================================
  # Television - TUI File/Process Browser
  # ============================================================================

  programs.television = {
    enable = true;

    # Disable broken fish integration from home-manager
    enableFishIntegration = false;

    settings = {
      # General settings
      tick_rate = 50;

      ui = {
        use_nerd_font_icons = true;
        ui_scale = 100;
        show_help_bar = false;
        show_preview_panel = true;
        input_bar_position = "top";
        theme = "default";
      };

      previewers = {
        file = {
          theme = "TwoDark";
        };
      };

      # Shell integration
      shell_integration = {
        fallback_channel = "files";

        channel_triggers = {
          "alias" = [
            "alias"
            "unalias"
          ];
          "env" = [
            "export"
            "unset"
          ];
          "dirs" = [
            "cd"
            "ls"
            "rmdir"
          ];
          "files" = [
            "cat"
            "less"
            "head"
            "tail"
            "vim"
            "nano"
            "bat"
            "cp"
            "mv"
            "rm"
            "touch"
            "chmod"
            "chown"
            "ln"
            "tar"
            "zip"
            "unzip"
            "gzip"
            "gunzip"
            "xz"
          ];
          "git-diff" = [
            "git add"
            "git restore"
          ];
          "git-branch" = [
            "git checkout"
            "git branch"
            "git merge"
            "git rebase"
            "git pull"
            "git push"
          ];
          "docker-images" = [ "docker run" ];
          "git-repos" = [
            "nvim"
            "code"
            "hx"
            "git clone"
          ];
        };

        keybindings = {
          smart_autocomplete = "ctrl-t";
          command_history = "ctrl-r";
        };
      };
    };
  };
}
