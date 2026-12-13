#!/usr/bin/env bash
set -euo pipefail

# Only /home is on the persistent disk, so the Nix store is kept there and
# bind-mounted over /nix at every boot. The chown comes after the mount: before
# it, it would change the mount point underneath and leave the store owned by root.
mkdir -p /home/user/nix /nix
mountpoint -q /nix || mount --bind /home/user/nix /nix
chown user:user /nix
