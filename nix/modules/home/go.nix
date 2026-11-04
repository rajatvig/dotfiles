{ pkgs, ... }:

{
  # ============================================================================
  # Go Development Environment
  # ============================================================================

  programs.go = {
    enable = true;
    package = pkgs.go_1_27;

    # Go binaries will be installed to ~/.local/share/go/bin by default
    # This is automatically added to PATH by home-manager

    # Disable telemetry
    telemetry = {
      mode = "off";
    };

    env = {
      GOFLAGS = "-mod=mod";
    };
  };
}
