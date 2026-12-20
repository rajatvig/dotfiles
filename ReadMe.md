[![MIT License](https://img.shields.io/badge/license-MIT-007EC7.svg?style=flat-square)](/LICENSE)

# dotfiles

Personal dotfiles managed declaratively with Nix, supporting macOS (nix-darwin), Linux (home-manager), and NixOS.

This repository is the canonical configuration. Machine- or employer-specific
settings live in small downstream flakes that consume `lib.mkDarwin`,
`lib.mkHome`, and `lib.mkNixos` from here (see [Layering](#layering)).

## Prerequisites

- [Nix](https://nixos.org/download.html) with flakes enabled
- [GitHub CLI](https://cli.github.com/), logged in with `gh auth login` — the token
  is kept in the OS keychain
- **macOS**: Xcode Command Line Tools and [nix-darwin](https://github.com/nix-darwin/nix-darwin)
- **Linux**: [home-manager](https://github.com/nix-community/home-manager)

## Quick Start

> Fresh machine (no SSH key / no `gh` auth yet)? Start with
> [BOOTSTRAP.md](BOOTSTRAP.md) — it generates the SSH key, logs `gh` in, and runs the
> first switch. Then set up the [GPG signing key](#gpg-signing-key).

**macOS:**

```bash
git clone git@github.com:rajatvig/dotfiles.git ~/development/rajatvig/dotfiles
cd ~/development/rajatvig/dotfiles
make machines/darwin/switch
```

**Linux machines in OrbStack** (from the Mac, once it is set up):

```bash
make machines/orb/bootstrap  # first time
make machines/orb/switch     # every later change
```

A standalone Linux host is configured from a downstream flake; [examples/](examples/README.md)
has the `machines/linux/*` targets for one, and `machines/workstation/*` targets that
configure a GCP Cloud Workstation from the Mac.

## GPG Signing Key

Commits are signed with the GPG key named in `identity.gpgKey`, which is held in
[Keybase](https://keybase.io/). It is not needed to bootstrap a machine, only to
commit from it, so set it up once after the first switch:

```bash
keybase login
keybase status               # confirm you're logged in
make machines/darwin/switch  # imports the key into ~/.gnupg
```

The first switch installs Keybase (the cask on macOS, the `keybase` CLI on Linux).
Every switch then runs the `importGpgFromKeybase` activation, which imports the key
when it is missing from `~/.gnupg` and Keybase is logged in, and otherwise skips
without failing the switch.

The OrbStack machines do not log in to Keybase: their bootstrap copies the key from
the Mac's keyring instead (`make machines/orb/gpg` to repeat it), so import it on the
Mac first. A downstream layer lists any extra keys in `programs.gpg.keybaseKeys`.

## Available Commands

**macOS (nix-darwin):**

```bash
make machines/darwin/switch  # Rebuild and switch nix-darwin configuration
make machines/darwin/build   # Build configuration without switching
```

**OrbStack machines (run from macOS):**

```bash
make machines/orb/bootstrap         # First-time setup of every OrbStack machine
make machines/orb/switch            # Apply the configuration to every OrbStack machine
make machines/orb/gpg               # Copy the GPG signing key from the Mac into every machine
make machines/orb/nix/bootstrap     # NixOS: create the machine, then switch
make machines/orb/nix/switch        # NixOS: rebuild and switch the whole system
make machines/orb/nix/build         # NixOS: build without switching
make machines/orb/ubuntu/bootstrap  # Ubuntu: create, drop host CAs, install Nix and Docker, switch, set fish
make machines/orb/ubuntu/switch     # Ubuntu: apply home-manager
```

These run inside the machines through `orb`, against this checkout, which OrbStack
mounts at the same path. `bootstrap` is the first run and is safe to repeat;
`switch` only applies the configuration:

- **NixOS** (`machines/orb/nix`) is managed whole. The system replaces the
  configuration OrbStack generated, enables flakes and Docker, and sets fish as the
  login shell.
- **Ubuntu** (`homeConfigurations."rajatvig@orb-ubuntu"`) is managed at the user level. Its bootstrap
  installs single-user Nix and Docker (from `apt`), applies the home-manager
  configuration, and sets fish as the login shell; other `apt` packages are not managed.

Each bootstrap ends by copying the GPG signing key from the Mac's keyring into the
machine (`machines/orb/{nix,ubuntu}/gpg`, skipped when the key is already there), so
commits made inside sign with the same key. `ORB_GPG_KEYS` names other keys to copy.
SSH needs nothing: OrbStack forwards the Mac's SSH agent into its machines.

`ORB_NIX_MACHINE` (default `nixos`) and `ORB_UBUNTU_MACHINE` (default `ubuntu`)
select the machines. Both leave out the host root CAs that OrbStack copies into a
new machine, so hosts signed by a private CA do not verify inside them.

**Common:**

```bash
make nix/check           # Check nix configuration for errors
make nix/fmt             # Format every file with treefmt
make nix/fmt/check       # Fail if any file is not formatted (what CI runs)
make nix/update          # Update flake lock file
make nix/examples/check  # Evaluate the downstream example flake (examples/)
make hooks/install       # Install the prek pre-commit hook
```

The pre-commit hook is defined in `prek.toml`: it formats the staged files with
`nix fmt` and, when a `.nix` file or `flake.lock` is staged, runs `make nix/check`.
Run `make hooks/install` once per checkout to enable it.

**Repositories (Garden):**

```bash
make garden/grow     # Clone every repository in the Garden manifest
make garden/refresh  # Refresh garden.yaml from the repositories under ~/development
```

**Maintenance:**

```bash
make nix/repair    # Verify and repair the Nix store
make fix/bazel     # Remove macOS quarantine flags from the Bazel cache
make clean         # Run clean/docker, clean/go and clean/nix
make clean/docker  # Prune all unused Docker data
make clean/go      # Clean the Go build and module caches
make clean/nix     # Delete old Nix generations and garbage-collect the store
make clean/direnv  # Remove old direnv flake profiles under ~/development
```

Run `make` without arguments to see all available targets (including the first-time
`machines/darwin/{xcode,brew,install,bootstrap}` bootstrap steps).

## Repository Structure

```
dotfiles/
├── flake.nix             # Flake entrypoint: lib.{mkDarwin,mkHome,mkNixos} + the personal machines
├── machines/             # Per-machine configuration and bootstrap
│   └── orb/             # Machines inside OrbStack on the Mac
│       └── nix/         # NixOS system module (Ubuntu needs none: plain mkHome)
├── examples/             # Complete downstream flake (macOS laptop + Linux host) to copy from
├── config/               # Source dotfiles (symlinked by home-manager)
│   ├── .config/fish/    # Fish shell functions, completions, conf.d
│   ├── .config/garden/  # Garden repository manifest
│   ├── .config/doom/    # Doom Emacs configuration
│   └── ...
├── nix/                 # Nix configuration files
│   ├── home.nix         # home-manager entry point
│   ├── lib/             # Machine builders (darwin, home, nixos) used by flake.nix and downstream flakes
│   ├── pkgs/            # Custom package definitions (garden, ghr)
│   └── modules/
│       ├── darwin/      # macOS system modules (homebrew, gpg, shell, defaults)
│       ├── linux/       # Linux modules (gpg, ssh, shell)
│       └── home/        # Cross-platform home-manager modules
│           ├── packages.nix      # All Nix packages
│           ├── fish.nix          # Fish shell configuration
│           ├── tools.nix         # CLI tools (bat, fzf, direnv, uv, etc.)
│           ├── mise.nix          # mise settings and shell activation
│           ├── editors.nix       # Editor configurations
│           ├── editorconfig.nix  # ~/.editorconfig fallback settings
│           ├── git.nix           # Git configuration
│           ├── gh.nix            # GitHub CLI configuration
│           ├── gcloud.nix        # Google Cloud SDK
│           └── dotfiles.nix      # Source file symlinks
└── Makefile             # Build automation
```

## Layering

A downstream flake adds its own identity and modules without forking. A complete,
buildable one lives in [examples/](examples/README.md); in short:

```nix
{
  inputs.dotfiles.url = "github:rajatvig/dotfiles";

  outputs = { dotfiles, ... }: {
    darwinConfigurations.work-laptop = dotfiles.lib.mkDarwin {
      username = "me";
      identity = { name = "…"; email = "…"; gpgKey = { fingerprint = "…"; shortId = "…"; }; };
      dotfilesDir = "/Users/me/development/rajatvig/dotfiles"; # writable checkout of this repo
      modules = [ ./homebrew.nix ];                   # extra nix-darwin modules
      homeModules = [ ./work.nix ];                   # extra home-manager modules
    };
    homeConfigurations."me@linux" = dotfiles.lib.mkHome { username = "me"; identity = …; modules = [ ./work.nix ]; };
  };
}
```

Extension points the base modules leave open for a downstream module:

- `homebrew.taps` / `homebrew.brews` / `homebrew.casks` — lists merge
- `programs.aspell.words` — extra personal dictionary entries
- `programs.ghr.repos` — extra repositories on the ghr dashboard
- `programs.gpg.keybaseKeys` — extra GPG keys to import from Keybase
- `programs.mise.globalConfig` — extra global mise tools or settings
- `programs.starship.settings.kubernetes.contexts` — context aliases
- `~/.config/fish/functions/` is linked file by file, so add functions with `home.file`
- `~/.config/garden/garden.yaml` includes `~/.config/garden/work.yaml` if present

## Package Management

This setup uses a hybrid approach:

- **Nix packages**: Managed declaratively via `nix/modules/home/packages.nix` and various module files
- **Homebrew casks**: GUI applications and tools not available in nixpkgs (via `nix/modules/darwin/homebrew.nix`)

## Upgrading Packages

```bash
make nix/update && make machines/darwin/switch  # macOS
make nix/update && make machines/orb/switch     # OrbStack machines
```

## Configuration Highlights

- **Shell**: Fish with custom functions and completions
- **Terminal**: Ghostty with Starship prompt
- **Editors**: Neovim (NvChad), Emacs (Doom), Helix
- **Languages**: Nix (nixd, nil), Python (uv), Rust, Go
- **Cloud**: Google Cloud SDK with components, kubectl, k9s, Docker (OrbStack by default, Colima opt-in)
- **Tools**: bat, eza, ripgrep, fzf, direnv, zoxide, mise

## Tools

- [Nix](https://nixos.org/) - Declarative package management
- [nix-darwin](https://github.com/nix-darwin/nix-darwin) - macOS system configuration
- [home-manager](https://github.com/nix-community/home-manager) - User environment management
- [Homebrew](https://brew.sh/) - GUI applications (managed via nix-darwin)
- [Keybase](https://keybase.io/) - Holds the GPG signing key
- [Garden](https://gitlab.com/garden-rs/garden) - Repository management

## License

MIT
