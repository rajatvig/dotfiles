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
      # Prevent uv from automatically downloading Python binaries
      # Let Nix manage Python versions instead
      python-downloads = "never";

      # Prefer system Python installations
      python-preference = "only-system";
    };
  };
}
