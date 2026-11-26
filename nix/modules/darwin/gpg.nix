{ config, pkgs, lib, identity, ... }:

let
  # The signing key for the default identity, plus any a downstream layer adds
  # (e.g. a second key used through a git include).
  keybaseKeys = lib.unique ([ identity.gpgKey.fingerprint ] ++ config.programs.gpg.keybaseKeys);
in
{
  # ============================================================================
  # macOS-specific GPG Configuration
  # ============================================================================

  options.programs.gpg.keybaseKeys = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Fingerprints of extra GPG keys to import from Keybase, besides identity.gpgKey.";
  };

  config = {
    # macOS-specific GPG packages
    home.packages = with pkgs; [
      pinentry_mac # PIN entry dialog for macOS
      smimesign # S/MIME signing for Git commits (macOS only)
    ];

    # GPG configuration files (macOS-specific due to pinentry-mac)
    # Note: Private keys are NOT included in git, only config files
    home.file = {
      ".gnupg/gpg.conf".text = ''
        auto-key-retrieve
        no-emit-version
        default-key ${identity.gpgKey.fingerprint}
      '';
      ".gnupg/dirmngr.conf".source = ../../../config/.gnupg/dirmngr.conf;
      ".gnupg/pinentry-ide.sh".source = ../../../config/.gnupg/pinentry-ide.sh;

      # Point gpg-agent at the pinentry-mac Nix store path directly. Using the
      # home-manager gcroots symlink here was a bootstrap trap: it only exists
      # after a successful switch, so on a fresh machine gpg-agent could not
      # launch pinentry and GPG operations (signing) failed.
      ".gnupg/gpg-agent.conf".text = ''
        pinentry-program ${pkgs.pinentry_mac}/bin/pinentry-mac
        default-cache-ttl 600
        max-cache-ttl 7200
      '';
    };

    # Ensure .gnupg directory has correct permissions (700)
    # GPG requires strict permissions for security
    home.activation.fixGnupgPermissions = ''
      if [ -d "$HOME/.gnupg" ]; then
        chmod 700 "$HOME/.gnupg"
      fi
    '';

    # Import the GPG secret keys from Keybase for git commit signing. Best-effort
    # and idempotent: a key is only fetched when it is missing and Keybase is
    # logged in, and a failure never fails the switch.
    home.activation.importGpgFromKeybase = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.nix-profile/bin:$HOME/.local/state/home-manager/gcroots/current-home/home-path/bin:$PATH"
      for fp in ${lib.escapeShellArgs keybaseKeys}; do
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
            echo "  (re-run after 'keybase login')"
          fi
          rm -f "$_tmpkey"
        fi
      fi
      done
    '';
  };
}
