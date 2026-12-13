#!/usr/bin/env bash
set -euo pipefail

# /etc/shells and the login shell are reset with the rest of the root disk, and
# the switch brings the home directory back in line with the checkout.
runuser -u user -- /home/user/development/example-org/work-dotfiles/scripts/workstation.sh shell switch
