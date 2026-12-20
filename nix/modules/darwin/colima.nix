{ pkgs, lib, ... }:

let
  cpu = 8;
  memory = 32;
  disk = 256;
in
{
  # ============================================================================
  # Colima — Docker daemon in a Linux VM (Docker Desktop replacement)
  # ============================================================================
  #
  # macOS cannot run dockerd natively: the engine is a Linux daemon and needs a
  # Linux kernel. Colima manages a Lima VM that runs the daemon and registers a
  # `colima` docker context, so the CLI below talks to it as if it were local.
  # nixpkgs' colima wrapper already puts lima, qemu and krunkit on its own PATH,
  # so those are not listed as packages here.
  #
  #   colima start    # first start creates the VM (vm-type vz by default)
  #   colima status
  #   colima stop
  #
  # Colima's own defaults are 2 CPUs / 2 GiB RAM / 100 GiB disk. The
  # configureColima activation below sets cpu, memory and disk in
  # ~/.colima/default/colima.yaml; they take effect on the next `colima start`.
  # The file only exists after the first start, so a new profile starts at the
  # defaults: switch, then `colima restart`. The disk can grow but not shrink.
  #
  # That file is deliberately NOT managed by home-manager: colima rewrites it on
  # every start, so a read-only store symlink would make `colima start` fail.
  #
  # Colima is opt-in, not the default engine: OrbStack (a cask in homebrew.nix)
  # owns the global docker context. Colima's `autoActivate` defaults to true,
  # which makes every `colima start` switch the global context to `colima`, so
  # the same activation turns it off, and useOrbstackDockerContext puts the
  # global context back on `orbstack`. A directory that wants Colima selects it
  # itself with DOCKER_CONTEXT=colima (for example from its mise.toml).

  home.packages = with pkgs; [
    colima # Linux VM running the docker daemon
    docker # Docker CLI — darwin builds the client only, no dockerd
    docker-compose # Compose v2
    docker-buildx # BuildKit builder
    docker-credential-helpers # docker-credential-osxkeychain
  ];

  home.activation.configureColima = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cfg="$HOME/.colima/default/colima.yaml"
    if [ -f "$cfg" ]; then
      run ${pkgs.gnused}/bin/sed -i -E \
        -e 's/^cpu:.*/cpu: ${toString cpu}/' \
        -e 's/^memory:.*/memory: ${toString memory}/' \
        -e 's/^disk:.*/disk: ${toString disk}/' \
        -e 's/^autoActivate:.*/autoActivate: false/' \
        "$cfg"
    fi
  '';

  # Keep `orbstack` as the global docker context. Best-effort and idempotent:
  # it does nothing until OrbStack has registered its context, runs only when
  # the context is something else, and never fails the switch. DOCKER_CONTEXT
  # and DOCKER_HOST are cleared so an inherited per-directory override cannot
  # change what `docker context` sees.
  home.activation.useOrbstackDockerContext = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    _docker() {
      env -u DOCKER_CONTEXT -u DOCKER_HOST ${pkgs.docker}/bin/docker "$@"
    }
    if _docker context inspect orbstack >/dev/null 2>&1 \
      && [ "$(_docker context show 2>/dev/null)" != "orbstack" ]; then
      echo "Switching the global docker context to orbstack…"
      run _docker context use orbstack >/dev/null \
        || echo "  docker context use orbstack failed — run it by hand"
    fi
  '';

  # Docker Desktop wrote `"credsStore": "desktop"` into ~/.docker/config.json,
  # which breaks `docker login` once the app is gone. Point it at the macOS
  # keychain helper instead. config.json itself stays unmanaged (docker rewrites
  # it on context switches and logins), so this is best-effort and idempotent:
  # it touches only that one stale value and never fails the switch.
  home.activation.migrateDockerCredsStore = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    cfg="$HOME/.docker/config.json"
    if [ -f "$cfg" ] && ${pkgs.jq}/bin/jq -e '.credsStore == "desktop"' "$cfg" >/dev/null 2>&1; then
      echo "Migrating docker credsStore: desktop → osxkeychain…"
      if _new=$(${pkgs.jq}/bin/jq '.credsStore = "osxkeychain"' "$cfg"); then
        printf '%s\n' "$_new" >"$cfg"
      else
        echo "  jq rewrite failed — fix .credsStore in $cfg by hand"
      fi
    fi
  '';
}
