{ pkgs, lib, identity, ... }:

{
  # ============================================================================
  # Linux-specific GPG Configuration
  # ============================================================================

  home.packages = with pkgs; [
    pinentry-curses
    keybase # CLI — root of trust for GPG keys and the KBFS secret store
  ];

  # GPG configuration files
  home.file = {
    ".gnupg/gpg.conf".text = ''
      auto-key-retrieve
      no-emit-version
      default-key ${identity.gpgKey.fingerprint}
    '';
    ".gnupg/dirmngr.conf".source = ../../../config/.gnupg/dirmngr.conf;

    # Linux-specific gpg-agent.conf with pinentry-curses
    ".gnupg/gpg-agent.conf".text = ''
      pinentry-program ${pkgs.pinentry-curses}/bin/pinentry-curses
      default-cache-ttl 28800
      max-cache-ttl 86400
    '';
  };

  # Ensure .gnupg directory has correct permissions (700)
  # GPG requires strict permissions for security
  home.activation.fixGnupgPermissions = ''
    if [ -d "$HOME/.gnupg" ]; then
      chmod 700 "$HOME/.gnupg"
    fi
  '';

  # Import the GPG secret key from Keybase for git commit signing. Best-effort
  # and idempotent: only runs when the key is missing and Keybase is logged in,
  # and never fails the switch.
  home.activation.importGpgFromKeybase = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    fp="${identity.gpgKey.fingerprint}"
    export PATH="$HOME/.nix-profile/bin:$HOME/.local/state/home-manager/gcroots/current-home/home-path/bin:/usr/local/bin:$PATH"
    if ! ${pkgs.gnupg}/bin/gpg --list-secret-keys "$fp" >/dev/null 2>&1; then
      if ! command -v keybase >/dev/null 2>&1; then
        echo "keybase not found — skipping GPG import"
      elif ! keybase status >/dev/null 2>&1; then
        echo "Keybase not logged in — skipping GPG import (run 'keybase login' then re-switch)"
      else
        echo "Importing GPG secret key $fp from Keybase…"
        _tmpkey=$(mktemp)
        if keybase pgp export -q "$fp" --secret >"$_tmpkey" 2>&1; then
          ${pkgs.gnupg}/bin/gpg --batch --passphrase "" --pinentry-mode loopback --import "$_tmpkey" \
            || echo "  gpg import failed — check gnupg state"
        else
          echo "  keybase export failed:"
          cat "$_tmpkey"
          echo "  (re-run after 'keybase login' or starting the keybase service)"
        fi
        rm -f "$_tmpkey"
      fi
    fi
  '';
}
