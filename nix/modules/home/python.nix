{ pkgs, ... }:

{
  # ============================================================================
  # Python Development Environment
  # ============================================================================

  home.packages = with pkgs; [
    python3 # Python programming language
    black # Python code formatter
    ruff # Fast Python linter
  ];

  # ============================================================================
  # uv - extremely fast Python package installer and resolver
  # ============================================================================

  programs.uv = {
    enable = true;

    settings = {
      python-downloads = "automatic";
      python-preference = "only-system";
    };
  };
}
