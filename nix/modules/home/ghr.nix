{
  config,
  lib,
  pkgs,
  dotfilesDir,
  ...
}:

let
  cfg = config.programs.ghr;
  settingsFormat = pkgs.formats.toml { };

  settings = {
    exclude_repos = [ ];

    defaults = {
      view = "pull_requests";
      command_palette_key = ":";
      theme = "dark";
      theme_name = "catppuccin_mocha";
      log_level = "info";
      pr_per_page = 50;
      issue_per_page = 50;
      notification_limit = 50;
      refetch_interval_seconds = 120;
      include_read_notifications = true;
    };

    repos = cfg.repos;

    pr_sections = [
      {
        title = "Needs Attention";
        queries = [
          "is:open review-requested:@me archived:false sort:updated-desc"
          "is:open assignee:@me archived:false sort:updated-desc"
          "is:open mentions:@me archived:false sort:updated-desc"
        ];
      }
      {
        title = "My Pull Requests";
        filters = "is:open author:@me archived:false sort:updated-desc";
      }
      {
        title = "Reviewed";
        filters = "is:open reviewed-by:@me -author:@me archived:false sort:updated-desc";
      }
    ];

    issue_sections = [
      {
        title = "Assigned to Me";
        filters = "is:open assignee:@me archived:false sort:created-desc";
      }
      {
        title = "Mentioned";
        filters = "is:open mentions:@me archived:false sort:created-desc";
      }
      {
        title = "Involved";
        filters = "is:open involves:@me archived:false sort:created-desc";
      }
    ];

    notification_sections = [
      {
        title = "All";
        filters = "is:all";
      }
      {
        title = "Review Requested";
        filters = "reason:review-requested";
      }
      {
        title = "Assigned";
        filters = "reason:assign";
      }
      {
        title = "Mentioned";
        filters = "reason:mention";
      }
      {
        title = "Subscribed";
        filters = "reason:subscribed";
      }
      {
        title = "Others";
        filters = "reason:others";
      }
    ];
  };
in
{
  # ============================================================================
  # ghr - GitHub dashboard TUI
  # ============================================================================

  options.programs.ghr.repos = lib.mkOption {
    type = lib.types.listOf settingsFormat.type;
    default = [ ];
    description = "Repositories tracked by the ghr dashboard (name, repo, local_dir, show_prs, show_issues).";
  };

  config = {
    home.packages = [
      (pkgs.callPackage ../../pkgs/ghr.nix { })
    ];

    programs.ghr.repos = [
      {
        name = "dotfiles";
        repo = "rajatvig/dotfiles";
        local_dir = dotfilesDir;
        show_prs = true;
        show_issues = true;
      }
    ];

    home.file.".ghr/config.toml".source = settingsFormat.generate "ghr-config.toml" settings;
  };
}
