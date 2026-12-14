{ config, lib, ... }:

{
  # ============================================================================
  # Linux host without a systemd user session (cloud development VM,
  # container-based workstation, ...). home-manager alone cannot start user
  # services there, so the runtime directory and ssh-agent are set up by hand.
  # ============================================================================

  # The image seeds dotfiles of its own (and may again at boot), and the switch
  # also runs unattended at boot. Move a file that is in the way aside as
  # <file>.backup, replacing an older backup, instead of failing the activation.
  home.backupFileExtension = "backup";
  home.overwriteBackup = true;

  # XDG_RUNTIME_DIR is not created automatically without systemd. Point it at a
  # persistent user-writable path (used by gpg-agent sockets, etc.).
  home.sessionVariables.XDG_RUNTIME_DIR = "${config.home.homeDirectory}/.local/runtime";

  home.activation.createRuntimeDir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "${config.home.homeDirectory}/.local/runtime"
    chmod 700 "${config.home.homeDirectory}/.local/runtime"
  '';

  programs.fish.interactiveShellInit = ''
    # Start ssh-agent on a fixed socket if none is listening. The socket file
    # lives on the persistent home disk, so it survives a host restart even
    # though the agent process does not. Never trust `test -S` alone: probe the
    # agent instead. `ssh-add -l` exits 2 only when it cannot reach one.
    set -l _ssh_sock "$HOME/.local/runtime/ssh-agent"
    SSH_AUTH_SOCK=$_ssh_sock ssh-add -l >/dev/null 2>&1
    if test $status -eq 2
        rm -f $_ssh_sock
        ssh-agent -a $_ssh_sock >/dev/null
    end
    set -gx SSH_AUTH_SOCK $_ssh_sock
  '';
}
