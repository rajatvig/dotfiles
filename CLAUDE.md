# Dotfiles Repository Guide

This is a cross-platform Nix-based dotfiles repository supporting macOS (nix-darwin), Linux (home-manager),
and the OrbStack machines under `machines/`.
It is the canonical configuration; downstream flakes layer machine- or employer-specific settings on top of it
through `lib.mkDarwin`, `lib.mkHome`, and `lib.mkNixos` (see Layering below).

## Platform-Specific Commands

**macOS:**

- `make machines/darwin/switch` - Rebuild and switch nix-darwin configuration
- `make machines/darwin/build` - Build without switching

**OrbStack machines (run from macOS, never inside the machine):**

- `make machines/orb/bootstrap` - First-time setup of every OrbStack machine
- `make machines/orb/switch` - Apply the configuration to every OrbStack machine
- `make machines/orb/nix/switch` - Rebuild and switch the NixOS machine (`machines/orb/nix/build` to build only)
- `make machines/orb/ubuntu/switch` - Apply home-manager on the Ubuntu machine
- `make machines/orb/gpg` - Copy the GPG signing key from the Mac into every OrbStack machine

Each machine also has a `bootstrap` target for the first run: it creates the machine when missing, does the
one-time setup, and then switches. `switch` assumes the machine is already bootstrapped.

**Common:**

- `make nix/update` - Update flake lock file
- `make nix/check` - Check configuration for errors
- `make nix/fmt` - Format every file with treefmt (`make nix/fmt/check` fails on unformatted files; CI runs it)
- `make hooks/install` - Install the prek pre-commit hook from `prek.toml` (runs `nix fmt` and `make nix/check`)

Run `make` (or `make help`) to see all targets, including the first-time
`machines/darwin/{xcode,brew,install,bootstrap}` bootstrap steps. There are no `machines/linux/*` targets here: a
standalone Linux host is configured from its downstream flake, whose Makefile has them (see `examples/`,
which also drives a GCP Cloud Workstation from the Mac with `machines/workstation/*`).

## Repository Structure

```
nix/
├── lib/
│   ├── darwin.nix  # mkDarwin: nix-darwin system builder (username, uid, identity, dotfilesDir, modules, homeModules)
│   ├── home.nix    # mkHome: standalone home-manager builder for Linux (username, identity, dotfilesDir, modules)
│   └── nixos.nix   # mkNixos: NixOS system builder (username, uid, identity, dotfilesDir, modules, homeModules)
├── modules/
│   ├── darwin/     # macOS-specific (nix-darwin, homebrew, system settings)
│   ├── linux/      # Linux-specific (GPG, SSH, shell setup)
│   └── home/       # Cross-platform (packages, shell, editors, git)
├── pkgs/           # Custom package definitions (garden, ghr)
└── home.nix        # home-manager entry point

flake.nix           # Flake entrypoint: exports lib, the personal machines, and the formatter
machines/           # Per-machine configuration: orb/nix (NixOS module for mkNixos)
examples/           # Complete downstream flake (macOS + Linux + Cloud Workstation) built against this checkout by `make nix/examples/check`
config/             # Source dotfiles (symlinked by home-manager)
```

## Layering

- `identity` (`{ name, email, gpgKey = { fingerprint, shortId } }`) and `dotfilesDir` (a writable checkout of
  this repository, used for the Doom config symlink, git `safe.directory`, and the ghr dashboard) reach every
  module as special args. Never hardcode an email, username, home path, or key id in a module.
- Extension points a downstream module can use without overriding files: `homebrew.{taps,brews,casks}`,
  `programs.aspell.words`, `programs.gpg.keybaseKeys`, `programs.ghr.repos`, `programs.mise.globalConfig`,
  `programs.starship.settings.kubernetes.contexts`, per-file entries under `~/.config/fish/functions/` (the
  base directory is linked with `recursive = true`), and `~/.config/garden/work.yaml`, which the root Garden
  manifest includes when present.
- Anything tied to one employer or one machine belongs in the downstream flake, not here.
- Checkout convention: this repository is always at `~/development/rajatvig/dotfiles` (never
  `~/dotfiles`). Each downstream layer, for a work or a personal machine, is a separate
  repository checked out under `~/development/<owner>/` with a different name, and passes
  this path as `dotfilesDir`.
- `examples/` is the reference downstream flake. When a builder signature or an extension point
  changes, update it too and run `make nix/examples/check`, which evaluates all three of its
  configurations (CI only runs `nix flake check` on this flake, which does not cover it).

## Machines

- `machines/orb/nix` is the NixOS machine inside OrbStack on the Mac, exposed as `nixosConfigurations.orb-nix`. It
  replaces the `/etc/nixos/configuration.nix` that OrbStack generates and imports OrbStack's own
  `/etc/nixos/{orbstack,incus}.nix` in place, so it only builds correctly with `--impure` inside the machine.
- A pure evaluation (CI, `nix flake check`) skips those two files and adds a `system.preSwitchChecks` entry
  that refuses to activate the result.
- Never copy `/etc/nixos/configuration.nix` into this repository: OrbStack writes the host's custom root
  CAs into it, which ties it to one employer.
- The Ubuntu machine is home-manager only (`homeConfigurations."rajatvig@orb-ubuntu"`, a plain `mkHome`
  call with no machine module). `mkHome` itself writes the user's `nix.conf` (flakes and the Numtide
  cache), so a hand-written one must not exist on a standalone host. The steps Nix cannot do there (installing Nix and Docker, the
  trust store, the login shell) are the `machines/orb/ubuntu/{certs,install,docker,shell}` Makefile targets, sent in with
  `orb -m` and run by `machines/orb/ubuntu/bootstrap`; there is no bootstrap script. Keep each of them safe
  to re-run.
- OrbStack puts the same root CAs in Ubuntu's trust store as `orbstack-extra-certs.crt`;
  `machines/orb/ubuntu/certs` removes it.
- Docker runs natively in both machines: `virtualisation.docker` in `machines/orb/nix`, and Ubuntu's own
  `docker.io` packages installed by `machines/orb/ubuntu/docker`. On the Mac the global docker
  context is OrbStack's; Colima (`modules/darwin/colima.nix`) is installed with `autoActivate` off and is
  opt-in per directory through `DOCKER_CONTEXT=colima`.
- Keys come from the Mac: OrbStack forwards its SSH agent into the machines, and
  `machines/orb/{nix,ubuntu}/gpg` (the last bootstrap step) pipes the GPG signing key from the Mac's
  keyring into a machine that lacks it. Keybase is not logged in inside the machines, so the
  `importGpgFromKeybase` activation skips there. `ORB_GPG_KEYS` overrides the default, which is the
  key the machine's git signs with.
- The machines have no `make`; drive them from macOS with the `machines/orb/*` targets.
- Make targets are named after the machine: `machines/darwin/*` for the Mac and `machines/orb/<name>/*` for
  the OrbStack machines. The Mac and the Ubuntu machine have no folder under `machines/`: they have no
  machine-specific module, only their `mkDarwin` and `mkHome` calls in `flake.nix`.

## Key Conventions

### File Management

- **Platform-specific modules**: Keep macOS/Linux differences isolated in `modules/darwin/` and `modules/linux/`
- **Shared configs**: Cross-platform packages and settings go in `modules/home/`
- **Source files**: Dotfiles in `config/` are symlinked via `home.file` declarations
- **Never commit**: Private keys or secrets (see Secrets Management), or generated files

### Configuration Patterns

- **Prefer editing over creating**: Always edit existing files rather than creating new ones
- **Use home.file for symlinking**: Don't manually copy config files
- **Platform detection**: Use separate module files rather than conditional logic
- **Activation scripts**: Use `home.activation.*` for permission fixes or compilation steps

### Secrets Management (keychain + Keybase, no sops)

There is **no sops**, and nothing in the git repo holds secrets. Two stores are used:

- **`gh` token — OS keychain.** `gh auth login` runs once during bootstrap and stores
  the token in the macOS Keychain (or the Secret Service keyring on Linux; a host
  with no keyring falls back to plaintext in `hosts.yml`). `gh auth status` should
  report `(keyring)` on macOS. `~/.config/gh/hosts.yml` then holds only the account
  name and is **not** managed by Nix: `gh.nix` writes the static `config.yml` and
  leaves `hosts.yml` alone. Rotate a token with `gh auth refresh` or by logging in
  again.
- **GPG signing key — Keybase.** See GPG Configuration below.

### Fresh-machine bootstrap

`BOOTSTRAP.md` covers only the SSH key and `gh`; the GPG key is a post-bootstrap step
documented in the ReadMe ("GPG Signing Key"). Keep GPG and Keybase out of `BOOTSTRAP.md`.

1. Install `gh` (`brew install gh` on macOS) and run `gh auth login`, which is enough
   to register the SSH key and clone this repository.
2. `make machines/darwin/bootstrap` on a new Mac (`darwin-rebuild` is not installed yet; later
   `make machines/darwin/switch`) / `make machines/orb/bootstrap` (OrbStack machines). Full
   step-by-step: see `BOOTSTRAP.md`.
3. After the first switch: `keybase login`, then switch again — the GPG signing key is
   imported from Keybase by the `gpg.nix` activation.

## Important Details

### GPG Configuration

- **Keybase holds the key**: the GPG secret key lives in Keybase. The
  `importGpgFromKeybase` activation in both `modules/*/gpg.nix` imports it into
  `~/.gnupg` for **git commit signing**. Best-effort and idempotent: it runs only
  when the key is missing and Keybase is logged in, and never fails the switch.
- **One source for the key**: `identity.gpgKey` is passed in by the flake and consumed
  by `git.nix` (signing → `shortId`) and the gpg modules (generated `gpg.conf`
  `default-key` and the import activation).
- **More than one key**: a downstream layer that signs some repositories with a second
  key lists its fingerprint in `programs.gpg.keybaseKeys` (imported the same way) and
  selects it with a `programs.git.includes` entry setting `user.signingkey`.
- **Permissions**: `.gnupg` directory requires strict 700 permissions (enforced via activation script)
- **Platform-specific pinentry** (both use a `${pkgs...}` Nix store path so they work
  on first switch — never the home-manager gcroots symlink):
  - macOS: `pinentry_mac`
  - Linux: `pinentry-curses`
- **Cache settings**: 8 hour default, 24 hour max (Linux); 10 min / 2 hour (macOS)

### SSH Configuration

- **User config**: Managed via `programs.ssh` in `modules/linux/ssh.nix`; no identity file is
  pinned here, downstream layers add theirs
- **enableDefaultConfig**: Set to `false` to avoid deprecation warnings

### Git Configuration

- **XDG locations**: Git config at `~/.config/git/` (not `~/.gitconfig`)
- **Global ignores**: Managed via `programs.git.ignores` in `modules/home/git.nix`
- **Commit signing**: Enabled with the identity's GPG key
- **OAuth tokens**: the `gh` token lives in the OS keychain via `gh auth login` (see Secrets Management)

### Garden

- `config/.config/garden/garden.yaml` lists the personal repositories under `~/development` and
  includes `~/.config/garden/work.yaml` for trees owned by a downstream layer.
- `scripts/refresh-garden.sh [GARDEN_FILE] [DEV_DIR] [EXCLUDE_FILE...]` re-plants every repository
  under a directory, skipping trees already declared in the exclude files.

## Workflow Tips

### Making Changes

1. Edit relevant module files in `nix/modules/`
2. Test with `make nix/check`
3. Apply with `make machines/darwin/switch` (macOS) or `make machines/orb/switch` (OrbStack machines)
4. Commit changes to git

### Adding Packages

- **Nix packages**: Add to `modules/home/packages.nix`
- **Tools from llm-agents.nix**: Add the package name to `tools` in `nix/modules/home/llm-agents.nix`; that
  alone installs it everywhere, from Numtide's binary cache (`nix/lib/cache.nix`)
- **macOS GUI apps**: Add to `modules/darwin/homebrew.nix` (casks)

### Platform-Specific Config

- **macOS**: Add to `modules/darwin/*.nix`
- **Linux**: Add to `modules/linux/*.nix`
- **Both**: Add to `modules/home/*.nix`

## Common Issues

### Permission Warnings

- **GPG "unsafe permissions"**: Fixed via `home.activation.fixGnupgPermissions`

### Configuration Not Applied

- **Wrong command**: Use `make machines/orb/switch` for the OrbStack machines, not `make machines/darwin/switch`
- **Old files**: Remove non-Nix managed dotfiles (e.g., old `~/.gitconfig`)
- **Cache**: Sometimes need to restart services (e.g., `gpgconf --kill gpg-agent`)

## Remember

- This repo supports both macOS and Linux - always check platform before suggesting changes
- Use Nix store paths in config files (e.g., `${pkgs.package}/bin/binary`)
- Activation scripts run on every home-manager switch
- Keep the README in sync with Makefile targets
