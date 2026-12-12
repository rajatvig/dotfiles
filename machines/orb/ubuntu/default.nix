{ pkgs, ... }:

# home-manager module for the Ubuntu machine inside OrbStack. Ubuntu itself is
# not managed by Nix: the steps that need root (installing Nix, the trust store,
# the login shell) are the machines/orb/ubuntu/* targets in the Makefile.
let
  cache = import ../../../nix/lib/cache.nix;
in
{
  # The upstream single-user installer writes no nix.conf, so flakes are
  # enabled here. nix.settings needs nix.package to render the file.
  nix.package = pkgs.nix;
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    # A single-user install trusts its own user, so these take effect from the
    # user's nix.conf.
    extra-substituters = cache.substituters;
    extra-trusted-public-keys = cache.trusted-public-keys;
  };
}
