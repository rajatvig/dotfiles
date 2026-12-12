{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # ============================================================================
    # Shell & Core Utilities
    # ============================================================================

    bash # Bourne Again SHell
    coreutils # GNU core utilities
    findutils # GNU find, xargs, locate
    gawk # GNU awk
    gnugrep # GNU grep
    gnumake # GNU make
    gnused # GNU sed
    gnutar # GNU tar
    grc # Generic colourizer
    parallel # GNU parallel shell tool
    tree # Directory tree viewer
    watch # Execute command periodically

    # ============================================================================
    # Modern CLI Replacements
    # ============================================================================

    duf # Modern df replacement
    dust # Intuitive du replacement
    fd # Simple, fast find alternative
    moor # Modern pager for humans (formerly moar)
    ncdu # Disk usage analyzer
    procs # Modern ps replacement
    ripgrep # Fast grep alternative

    # ============================================================================
    # File Management
    # ============================================================================

    rename # Perl rename utility
    yazi # Terminal file manager

    # ============================================================================
    # System Monitoring
    # ============================================================================

    bottom # System monitor
    pstree # Process tree viewer

    # ============================================================================
    # Version Control
    # ============================================================================

    delta # Syntax-highlighting pager for git
    entire # GitHub Alternative
    gh # GitHub CLI
    git # Version control system
    git-lfs # Git Large File Storage
    github-mcp-server # GitHub's official MCP Server
    lazygit # Terminal UI for git
    tig # Text-mode interface for git

    # ============================================================================
    # Editors
    # ============================================================================

    neovim # Vim-fork focused on extensibility

    # ============================================================================
    # Network Tools
    # ============================================================================

    curl # Command line HTTP client
    hey # HTTP load generator (ab replacement)
    mosh # Mobile shell
    mtr # Network diagnostic tool
    netcat # Networking utility
    nmap # Network scanner
    openssh # SSH client/server
    vegeta # HTTP load testing tool
    wget # Network downloader
    xh # Friendly HTTP client

    # ============================================================================
    # Compression & Archives
    # ============================================================================

    brotli # Brotli compression
    lz4 # LZ4 compression
    p7zip # 7-Zip port
    unzip # Extraction utility for .zip
    xz # XZ compression utilities
    zstd # Zstandard compression

    # ============================================================================
    # Data Processing & Text Manipulation
    # ============================================================================

    ack # Code search tool
    cue # CUE data constraint language
    gettext # GNU internationalization utilities (includes envsubst)
    jaq # JQ clone in Rust
    jq # JSON processor
    yq-go # YAML processor

    # ============================================================================
    # Containers & Kubernetes
    # ============================================================================

    apko # OCI image builder
    devcontainer # Dev Containers CLI (@devcontainers/cli)
    dive # Docker image explorer
    hadolint # Dockerfile linter
    ko # Go container builder
    lazydocker # Docker TUI
    setup-envtest # Tool that manages binaries for envtest
    skaffold # Kubernetes dev workflow
    tanka # Jsonnet for Kubernetes

    # ============================================================================
    # Infrastructure & Cloud
    # ============================================================================

    consul-template # HashiCorp Consul templating
    etcd # Distributed key-value store
    step-cli # Certificate management
    terraform # Tool for building, changing, and versioning infrastructure
    terraform-docs # Terraform documentation generator

    # ============================================================================
    # gRPC & Protobuf
    # ============================================================================

    buf # Protobuf toolchain (linting, breaking change detection, code generation)
    ghz # gRPC benchmarking tool
    grpcurl # cURL for gRPC
    protobuf # Protocol Buffers compiler (protoc)

    # ============================================================================
    # Build Tools
    # ============================================================================

    bazel-buildtools # Bazel tools (buildifier, buildozer, unused_deps)
    bazelisk # User-friendly launcher for Bazel
    cmake # Cross-platform build system
    mage # Go task runner
    maven # Java build tool
    ninja # Small build system
    pkg-config # Package configuration tool

    # ============================================================================
    # Jsonnet
    # ============================================================================

    go-jsonnet # Jsonnet compiler (Go implementation)
    jsonnet-bundler # Jsonnet package manager

    # ============================================================================
    # Programming Languages & Toolchains
    # ============================================================================

    cabal-install # Haskell build tool
    ghc # Glasgow Haskell Compiler
    jdk25 # OpenJDK 25
    nodejs # Node.js JavaScript runtime
    smlnj # Standard ML of New Jersey compiler
    zig # General-purpose programming language and toolchain

    # Rust toolchain via fenix (replaces rustup)
    (fenix.stable.withComponents [
      "cargo"
      "clippy"
      "rust-src"
      "rustc"
      "rustfmt"
      "rust-analyzer"
    ])

    # ============================================================================
    # Language Servers
    # ============================================================================

    bash-language-server # Bash/Shell LSP
    gopls # Go language server
    haskell-language-server # Haskell LSP server
    jsonnet-language-server # Jsonnet LSP
    markdown-oxide # Markdown LSP
    nil # Nix language server (alternative)
    nixd # Nix language server (newer, feature-rich)
    protobuf-language-server # Protobuf LSP
    terraform-ls # Terraform language server
    yaml-language-server # YAML LSP
    zls # Zig language server

    # ============================================================================
    # Linters & Formatters
    # ============================================================================

    biome # Web toolchain
    golangci-lint # Go linters aggregator
    nixfmt # Official Nix formatter
    nixpkgs-fmt # Nix code formatter
    prek # pre-commit reimplemented in Rust
    prettier # Code formatter (used by treefmt)
    shellcheck # Shell script linter
    shfmt # Shell formatter
    yamllint # YAML linter

    # ============================================================================
    # Security & Compliance
    # ============================================================================

    age # Simple file encryption
    gnupg # GNU Privacy Guard
    grype # Vulnerability scanner
    slsa-verifier # SLSA provenance verifier
    sops # Secrets management
    syft # SBOM generator

    # ============================================================================
    # Documents & Graphics
    # ============================================================================

    asciidoctor-with-extensions # asciidoctor, asciidoctor-pdf, -epub3, -multipage, -reducer, -revealjs
    chafa # Terminal image viewer
    d2 # Modern diagram scripting language
    ghostscript # PostScript/PDF interpreter
    graphviz # Graph visualization tools
    imagemagick # Image manipulation tools
    pandoc # Universal document converter
    poppler-utils # PDF CLI tools (pdftotext, pdftoppm, pdfinfo, pdfunite)
    (texlive.withPackages (ps: [
      ps.scheme-small
      ps.latexmk
    ])) # TeX Live (small scheme) with latexmk

    # ============================================================================
    # Learning
    # ============================================================================

    exercism # Coding practice platform CLI
    rustlings # Rust exercises

    # ============================================================================
    # Misc Utilities
    # ============================================================================

    cloc # Count lines of code
    jira-cli-go # Jira CLI client
    topgrade # Upgrade all the things
    tuios # Terminal UI window manager
  ]
  # Coding agents: everything listed in ../../lib/llm-agents.nix
  ++ builtins.attrValues pkgs.llm-agents;
}
