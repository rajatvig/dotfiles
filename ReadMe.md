[![MIT License](https://img.shields.io/badge/license-MIT-007EC7.svg?style=flat-square)](/LICENSE)

# dotfiles

Personal dotfiles managed declaratively with Nix, supporting both macOS (nix-darwin) and Linux (home-manager).

This repository is the canonical configuration. Machine- or employer-specific
settings live in small downstream flakes that consume `lib.mkDarwin`,
`lib.mkHome`, and `lib.mkNixos` from here (see [Layering](#layering)).

## Prerequisites

- [Nix](https://nixos.org/download.html) with flakes enabled
- [Keybase](https://keybase.io/), logged in — the GPG signing key is imported from it
- [GitHub CLI](https://cli.github.com/), logged in with `gh auth login` — the token
  is kept in the OS keychain
- **macOS**: Xcode Command Line Tools and [nix-darwin](https://github.com/LnL7/nix-darwin)
- **Linux**: [home-manager](https://github.com/nix-community/home-manager)

## Quick Start

> Fresh machine (no GPG key / no SSH key / no `gh` auth yet)? Start with
> [BOOTSTRAP.md](BOOTSTRAP.md) — it generates the SSH key, logs `gh` in, and imports
> the GPG signing key from Keybase.

**macOS:**

```bash
git clone git@github.com:rajatvig/dotfiles.git ~/development/rajatvig/dotfiles
cd ~/development/rajatvig/dotfiles
make nix/darwin/switch
```

**Linux:**

```bash
git clone git@github.com:rajatvig/dotfiles.git ~/development/rajatvig/dotfiles
cd ~/development/rajatvig/dotfiles
make nix/linux/switch
```

## Available Commands

**macOS (nix-darwin):**

```bash
make nix/darwin/switch  # Rebuild and switch nix-darwin configuration
make nix/darwin/build   # Build configuration without switching
```

**Linux (home-manager):**

```bash
make nix/linux/switch   # Apply home-manager configuration
```

**NixOS in OrbStack (run from macOS):**

```bash
make nix/orb/switch     # Rebuild and switch the OrbStack NixOS machine
make nix/orb/build      # Build it without switching
```

These run `nixos-rebuild` inside the machine through `orb`, against this checkout,
which OrbStack mounts at the same path. The first `switch` on a new machine is the
bootstrap: it replaces the configuration OrbStack generated, enables flakes, and
sets fish as the login shell. `ORB_MACHINE` (default `nixos`) selects the machine.
The system leaves out the host root CAs that OrbStack copies into a new machine,
so hosts signed by a private CA do not verify inside it.

**Common:**

```bash
make nix/check   # Check nix configuration for errors
make nix/update  # Update flake lock file
make nix/examples/check  # Evaluate the downstream example flake (examples/)
```

Run `make` without arguments to see all available targets (including the first-time
`nix/darwin/{xcode,brew,install,bootstrap}` and `nix/linux/{install,shell}` bootstrap steps).

## Repository Structure

```
dotfiles/
├── flake.nix             # Flake entrypoint: lib.{mkDarwin,mkHome,mkNixos} + the personal machines
├── machines/             # Whole-machine NixOS configurations
│   └── orb/             # NixOS inside OrbStack on the Mac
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
      dotfilesDir = "/Users/me/development/dotfiles"; # writable checkout of this repo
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
make nix/update && make nix/darwin/switch  # macOS
make nix/update && make nix/linux/switch   # Linux
```

## Configuration Highlights

- **Shell**: Fish with custom functions and completions
- **Terminal**: Ghostty with Starship prompt
- **Editors**: Neovim (NvChad), Emacs (Doom), Helix
- **Languages**: Nix (nixd, nil), Python (uv), Rust, Go
- **Cloud**: Google Cloud SDK with components, kubectl, k9s, Docker (Colima)
- **Tools**: bat, eza, ripgrep, fzf, direnv, zoxide, mise

## Tools

- [Nix](https://nixos.org/) - Declarative package management
- [nix-darwin](https://github.com/LnL7/nix-darwin) - macOS system configuration
- [home-manager](https://github.com/nix-community/home-manager) - User environment management
- [Homebrew](https://brew.sh/) - GUI applications (managed via nix-darwin)
- [Keybase](https://keybase.io/) - Holds the GPG signing key
- [Garden](https://gitlab.com/garden-rs/garden) - Repository management

## License

MIT
