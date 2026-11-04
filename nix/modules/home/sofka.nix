{ inputs, ... }:

{
  # ============================================================================
  # sofka - Kubernetes TUI (k9s alternative)
  # ============================================================================

  imports = [ inputs.sofka.homeManagerModules.default ];

  programs.sofka.enable = true;
}
