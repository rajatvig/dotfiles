# Dotfiles Repository Guide

This is a cross-platform Nix-based dotfiles repository supporting macOS (nix-darwin) and Linux (home-manager).
It is the canonical configuration; downstream flakes layer machine- or employer-specific settings on top of it
through `lib.mkDarwin` and `lib.mkHome` (see Layering below).

## Platform-Specific Commands

**macOS:**

- `make nix/darwin/switch` - Rebuild and switch nix-darwin configuration
- `make nix/darwin/build` - Build without switching

**Linux:**

- `make nix/linux/switch` - Apply home-manager configuration

**Common:**

- `make nix/update` - Update flake lock file
- `make nix/check` - Check configuration for errors

Run `make` (or `make help`) to see all targets, including the first-time
`nix/darwin/{xcode,brew,install}` and `nix/linux/{install,shell}` bootstrap steps.

## Repository Structure

```
nix/
├── lib/
│   ├── darwin.nix  # mkDarwin: nix-darwin system builder (username, uid, identity, dotfilesDir, modules, homeModules)
│   └── home.nix    # mkHome: standalone home-manager builder for Linux (username, identity, dotfilesDir, modules)
├── modules/
│   ├── darwin/     # macOS-specific (nix-darwin, homebrew, system settings)
│   ├── linux/      # Linux-specific (GPG, SSH, shell setup)
│   └── home/       # Cross-platform (packages, shell, editors, git)
├── pkgs/           # Custom package definitions (garden, ghr)
└── home.nix        # home-manager entry point

flake.nix           # Flake entrypoint: exports lib, the personal machines, and the formatter
examples/           # Complete downstream flake (macOS + Linux) built against this checkout by `make nix/examples/check`
config/             # Source dotfiles (symlinked by home-manager)
```

## Layering

- `identity` (`{ name, email, gpgKey = { fingerprint, shortId } }`) and `dotfilesDir` (a writable checkout of
  this repository, used for the Doom config symlink, git `safe.directory`, and the ghr dashboard) reach every
  module as special args. Never hardcode an email, username, home path, or key id in a module.
- Extension points a downstream module can use without overriding files: `homebrew.{taps,brews,casks}`,
  `programs.aspell.words`, `programs.ghr.repos`, `programs.mise.globalConfig`,
  `programs.starship.settings.kubernetes.contexts`, per-file entries under `~/.config/fish/functions/` (the
  base directory is linked with `recursive = true`), and `~/.config/garden/work.yaml`, which the root Garden
  manifest includes when present.
- Anything tied to one employer or one machine belongs in the downstream flake, not here.
- `examples/` is the reference downstream flake. When a builder signature or an extension point
  changes, update it too; CI evaluates both of its configurations.

## Key Conventions

### File Management

- **Platform-specific modules**: Keep macOS/Linux differences isolated in `modules/darwin/` and `modules/linux/`
- **Shared configs**: Cross-platform packages and settings go in `modules/home/`
- **Source files**: Dotfiles in `config/` are symlinked via `home.file` declarations
- **Never commit**: Private keys or secrets (store them in KBFS — see Secrets Management), or generated files

### Configuration Patterns

- **Prefer editing over creating**: Always edit existing files rather than creating new ones
- **Use home.file for symlinking**: Don't manually copy config files
- **Platform detection**: Use separate module files rather than conditional logic
- **Activation scripts**: Use `home.activation.*` for permission fixes or compilation steps

### Secrets Management (KBFS, no sops)

Keybase is the secret store. There is **no sops** — KBFS gives encrypted-at-rest,
synced storage, reachable after `keybase login` via the keybase service
(`keybase fs`, no FUSE mount needed). The `gh` hosts files live under
`/keybase/private/rajatvig/dotfiles/gh/` (one directory per identity, each a
`hosts.yml` holding the `oauth_token`).

These are **copied manually** during bootstrap (`cp …/gh/<identity>/*.yml
~/.config/gh/hosts.yml`) — see `BOOTSTRAP.md`. Nix does **not** manage `hosts.yml`:
`gh.nix` only writes the static `config.yml` and explicitly leaves `hosts.yml` alone.
Update a token by editing the KBFS file directly (`keybase fs write …`); nothing in
the git repo holds secrets.

> **Do not run `gh auth login` on macOS.** It moves the token into the Keychain and
> strips `oauth_token` from `hosts.yml`. Keep the token _in_ the file so it stays in
> sync with the KBFS copy. `gh auth status` should read `… (… /hosts.yml)`, not
> `(keyring)`. If it ever shows `(keyring)`, run
> `gh auth logout --hostname github.com` and re-copy `hosts.yml` from KBFS.

### Fresh-machine bootstrap (Keybase-centric)

1. `keybase login` — establishes the single root of trust.
2. Copy `gh` `hosts.yml` from KBFS, then `make nix/darwin/switch` (macOS) /
   `make nix/linux/switch` (Linux) — the GPG signing key is imported from
   Keybase by the `gpg.nix` activation. Full step-by-step: see `BOOTSTRAP.md`.

## Important Details

### GPG Configuration

- **Keybase is the root of trust**: the GPG secret key lives in Keybase. The
  `importGpgFromKeybase` activation in both `modules/*/gpg.nix` imports it into
  `~/.gnupg` for **git commit signing**. Best-effort and idempotent: it runs only
  when the key is missing and Keybase is logged in, and never fails the switch.
- **One source for the key**: `identity.gpgKey` is passed in by the flake and consumed
  by `git.nix` (signing → `shortId`) and the gpg modules (generated `gpg.conf`
  `default-key` and the import activation).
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
- **OAuth tokens**: `gh` hosts.yml is copied manually from KBFS (see Secrets Management)

### Garden

- `config/.config/garden/garden.yaml` lists the personal repositories under `~/development` and
  includes `~/.config/garden/work.yaml` for trees owned by a downstream layer.
- `scripts/refresh-garden.sh [GARDEN_FILE] [DEV_DIR] [EXCLUDE_FILE...]` re-plants every repository
  under a directory, skipping trees already declared in the exclude files.

## Workflow Tips

### Making Changes

1. Edit relevant module files in `nix/modules/`
2. Test with `make nix/check`
3. Apply with `make nix/darwin/switch` (macOS) or `make nix/linux/switch` (Linux)
4. Commit changes to git

### Adding Packages

- **Nix packages**: Add to `modules/home/packages.nix`
- **macOS GUI apps**: Add to `modules/darwin/homebrew.nix` (casks)

### Platform-Specific Config

- **macOS**: Add to `modules/darwin/*.nix`
- **Linux**: Add to `modules/linux/*.nix`
- **Both**: Add to `modules/home/*.nix`

## Common Issues

### Permission Warnings

- **GPG "unsafe permissions"**: Fixed via `home.activation.fixGnupgPermissions`

### Configuration Not Applied

- **Wrong command**: Use `make nix/linux/switch` on Linux, not `make nix/darwin/switch`
- **Old files**: Remove non-Nix managed dotfiles (e.g., old `~/.gitconfig`)
- **Cache**: Sometimes need to restart services (e.g., `gpgconf --kill gpg-agent`)

## Remember

- This repo supports both macOS and Linux - always check platform before suggesting changes
- Use Nix store paths in config files (e.g., `${pkgs.package}/bin/binary`)
- Activation scripts run on every home-manager switch
- Keep the README in sync with Makefile targets
