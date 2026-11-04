{
  # ============================================================================
  # treefmt-nix Configuration
  # ============================================================================
  # Unified code formatting across the entire repository
  # Settings derived from .editorconfig

  # Project root marker
  projectRootFile = "flake.nix";

  # ============================================================================
  # Formatters
  # ============================================================================

  programs = {
    # ==========================================================================
    # Nix Files
    # ==========================================================================
    nixpkgs-fmt.enable = true;

    # ==========================================================================
    # JavaScript/TypeScript/JSON/YAML/Markdown/CSS/HTML
    # ==========================================================================
    prettier = {
      enable = true;
      settings = {
        # Match .editorconfig settings
        tabWidth = 2;
        useTabs = false;
        endOfLine = "lf";
        printWidth = 80;

        # Prettier defaults
        semi = true;
        singleQuote = false;
        trailingComma = "es5";
        bracketSpacing = true;
        arrowParens = "always";
      };
      includes = [
        "*.js"
        "*.ts"
        "*.jsx"
        "*.tsx"
        "*.json"
        "*.yaml"
        "*.yml"
        "*.md"
        "*.html"
        "*.css"
        "*.scss"
      ];
    };

    # ==========================================================================
    # Shell Scripts
    # ==========================================================================
    shfmt = {
      enable = true;
      # -i 2: indent with 2 spaces (match .editorconfig)
      # -s: simplify code
      # -sr: add space after redirect operators
      indent_size = 2;
    };

    # ==========================================================================
    # Python
    # ==========================================================================
    black.enable = true; # Black uses 4 spaces by default, matching .editorconfig [*.py]

    # ==========================================================================
    # Go
    # ==========================================================================
    gofmt.enable = true;

    # ==========================================================================
    # Rust
    # ==========================================================================
    rustfmt.enable = true;
  };
}
