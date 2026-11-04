{ identity, ... }:

{
  # ============================================================================
  # Git Configuration
  # ============================================================================

  programs.git = {
    enable = true;
    lfs.enable = true;
    signing.format = "openpgp";

    # Global gitignore patterns
    ignores = [
      # direnv stuff
      ".env"
      ".tool-versions"
      ".vscode"
      "mise.toml"

      # OS Specific
      ".DS_Store"
      "ehthumbs.db"
      "Icon?"
      "Thumbs.db"

      # editor specific
      "*~"
      "*.swp"
      "*.swo"
      ".dir-locals.el"

      # node
      ".tern-port"
      "node_modules/**"

      # TAGS
      "GPATH"
      "GRTAGS"
      "GTAGS"

      # Claude
      "**/.claude/settings.local.json"
    ];

    # Git configuration settings
    settings = {
      # ============================================================================
      # User Identity
      # ============================================================================

      user = {
        inherit (identity) name email;
        signingkey = identity.gpgKey.shortId;
      };

      # ============================================================================
      # Core Settings
      # ============================================================================

      core = {
        editor = "vim";
        fsmonitor = true;
      };

      # ============================================================================
      # Commit & Signing
      # ============================================================================

      commit.gpgsign = true;

      # ============================================================================
      # Pull & Push Behavior
      # ============================================================================

      pull.rebase = true;
      init.defaultBranch = "main";

      # ============================================================================
      # Diff & Merge
      # ============================================================================

      diff.colorMoved = "default";
      merge.conflictstyle = "diff3";

      # ============================================================================
      # Delta Configuration (Git Diff Pager)
      # ============================================================================

      delta = {
        features = "navigate collared-trogon";
        syntax-theme = "Dracula";
      };

      "delta.decorations" = {
        commit-decoration-style = "bold yellow box ul";
        file-style = "bold yellow ul";
        file-decoration-style = "none";
        hunk-header-decoration-style = "cyan box ul";
      };

      "delta.line-numbers" = {
        line-numbers-left-style = "cyan";
        line-numbers-right-style = "cyan";
        line-numbers-minus-style = "124";
        line-numbers-plus-style = "28";
      };

      "delta.collared-trogon" = {
        commit-decoration-style = "bold box ul";
        dark = true;
        side-by-side = true;
        hunk-header-decoration-style = "#022b45 box ul";
        hunk-header-file-style = "#999999";
        hunk-header-line-number-style = "bold #003300";
        hunk-header-style = "file line-number syntax";
        line-numbers = true;
        line-numbers-left-style = "#022b45";
        line-numbers-minus-style = "#80002a";
        line-numbers-plus-style = "#003300";
        line-numbers-right-style = "#022b45";
        line-numbers-zero-style = "#999999";
        minus-emph-style = "normal #80002a";
        minus-style = "normal #330011";
        plus-emph-style = "syntax #003300";
        plus-style = "syntax #001a00";
        syntax-theme = "Dracula";
      };

      # ============================================================================
      # Gist & URL Settings
      # ============================================================================

      gist.private = true;

      "url.ssh://git@github.com/" = {
        insteadOf = "https://github.com/";
      };

    };
  };

  # ============================================================================
  # Delta (Git Diff Pager)
  # ============================================================================

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };

  # ============================================================================
  # Git Shell Aliases
  # ============================================================================

  home.shellAliases = {
    gst = "git status";
    gco = "git checkout";
    gp = "git push";
    gpl = "git pull";
    gf = "git fetch";
    gl = "git log";
    gd = "git diff";
    ga = "git add";
    gc = "git commit";
    gcm = "git commit -m";
    gca = "git commit --amend";
    gri = "git rebase -i";
  };

}
