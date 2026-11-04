{ inputs, pkgs, ... }:

{
  # ============================================================================
  # lfk - Lightning-fast Kubernetes navigator (upstream flake)
  # ============================================================================

  home.packages = [ inputs.lfk.packages.${pkgs.stdenv.hostPlatform.system}.default ];
}
