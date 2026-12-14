{ pkgs, ... }:

{
  # ============================================================================
  # Go Development Environment
  # ============================================================================

  programs.go = {
    enable = true;
    package = pkgs.go_1_27;

    # Disable telemetry
    telemetry = {
      mode = "off";
    };

    env = {
      GOFLAGS = "-mod=readonly";
    };
  };
}
