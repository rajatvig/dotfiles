#!/usr/bin/env bash
# Steps that run on the GCP Cloud Workstation, as `user`. This file is never run
# on the Mac: `make machines/workstation/<target>` pipes it to bash over
# `gcloud workstations ssh`, and the boot script runs it from the checkout.
#
# usage: workstation.sh STEP...
#   clone    clone this repository and the upstream one if missing
#   pull     fast-forward both checkouts
#   startup  install the boot scripts into ~/workstation-startup.d
#   install  mount /nix from the home disk and install single-user Nix
#   switch   apply the home-manager configuration from the checkouts
#   shell    make fish the login shell
set -euo pipefail

REPO=git@github.com:example-org/work-dotfiles.git
DIR="$HOME/development/example-org/work-dotfiles"
# Keep in sync with dotfilesDir in flake.nix and DOTFILES in the Makefile.
UPSTREAM_REPO=https://github.com/rajatvig/dotfiles.git
UPSTREAM_DIR="$HOME/development/rajatvig/dotfiles"
HOME_CONFIG=user@workstation
STARTUP_DIR="$HOME/workstation-startup.d"
RUNTIME_DIR="$HOME/.local/runtime"

export PATH="$HOME/.nix-profile/bin:$PATH"
# The installer writes no nix.conf and home-manager only does on the first
# switch (mkHome sets flakes and the binary cache), so flakes are named here.
export NIX_CONFIG="experimental-features = nix-command flakes"

step_clone() {
  [ -d "$DIR/.git" ] || git clone "$REPO" "$DIR"
  [ -d "$UPSTREAM_DIR/.git" ] || git clone "$UPSTREAM_REPO" "$UPSTREAM_DIR"
}

step_pull() {
  git -C "$DIR" pull --ff-only
  git -C "$UPSTREAM_DIR" pull --ff-only
}

step_startup() {
  mkdir -p "$STARTUP_DIR"
  cp "$DIR"/config/workstation-startup.d/* "$STARTUP_DIR"/
  chmod +x "$STARTUP_DIR"/*.sh
}

step_install() {
  # Only /home survives a restart, so /nix has to be the bind mount the boot
  # script makes before anything is installed into it.
  mountpoint -q /nix || sudo "$STARTUP_DIR/100_nix_mount.sh"
  [ -x "$HOME/.nix-profile/bin/nix" ] || curl -L https://nixos.org/nix/install | sh -s -- --no-daemon
}

# Builds against the upstream checkout, as the Makefile does on the Mac. The
# activation package is built and run directly: `nix run home-manager` would take
# home-manager from the registry, unpinned, and this also runs unattended at boot.
step_switch() {
  local generation
  mkdir -p "$RUNTIME_DIR" && chmod 700 "$RUNTIME_DIR"
  generation=$(nix build --no-link --print-out-paths \
    "$DIR#homeConfigurations.\"$HOME_CONFIG\".activationPackage" \
    --override-input dotfiles "git+file://$UPSTREAM_DIR" --no-write-lock-file)
  XDG_RUNTIME_DIR="$RUNTIME_DIR" "$generation/activate"
}

# /etc does not survive a restart either, so this runs at every boot.
step_shell() {
  local fish
  fish=$(command -v fish)
  grep -qxF "$fish" /etc/shells || echo "$fish" | sudo tee -a /etc/shells >/dev/null
  sudo chsh -s "$fish" "$(id -un)"
}

# Everything runs from main, called on the last line: bash has then read the
# whole file, so a step that reads stdin cannot swallow the rest of a piped script.
main() {
  local step
  for step in "$@"; do
    case "$step" in
    clone | pull | startup | install | switch | shell)
      echo "==> workstation: $step"
      "step_$step" </dev/null
      ;;
    *)
      echo "workstation.sh: unknown step '$step'" >&2
      exit 2
      ;;
    esac
  done
  # `gcloud workstations ssh` exits 0 whatever happens here, so the Makefile
  # looks for this line instead of the exit status.
  echo "==> workstation: done"
}

main "$@"
