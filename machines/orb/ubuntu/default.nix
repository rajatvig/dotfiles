{ pkgs, ... }:

# home-manager module for the Ubuntu machine inside OrbStack. Ubuntu itself is
# not managed by Nix: the steps that need root (installing Nix, the trust store,
# the login shell) are the machines/orb/ubuntu/* targets in the Makefile.
{
  # The upstream single-user installer writes no nix.conf, so flakes are
  # enabled here. nix.settings needs nix.package to render the file.
  nix.package = pkgs.nix;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
