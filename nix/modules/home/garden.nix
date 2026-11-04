{ pkgs, ... }:

{
  # ============================================================================
  # Garden - Git Repository Manager
  # ============================================================================

  # Install garden from custom package
  home.packages = [
    (pkgs.callPackage ../../pkgs/garden.nix { })
  ];

  # Garden configuration
  # Only the root manifest is linked. It includes ~/.config/garden/work.yaml,
  # which another module may install next to it for a separate set of trees.
  home.file.".config/garden/garden.yaml".source = ../../../config/.config/garden/garden.yaml;
}
