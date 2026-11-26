# Downstream flake example

A complete work layer over [rajatvig/dotfiles](https://github.com/rajatvig/dotfiles),
covering a macOS laptop (nix-darwin) and a Linux host (home-manager). Copy this
directory into its own repository, replace the placeholders, and build.

The upstream repository holds the whole configuration. A downstream flake only
adds what is tied to one employer or one machine: identity, a Homebrew tap,
private module settings, shell helpers, and the repositories to clone.

## Layout

```
flake.nix                   # mkDarwin / mkHome calls with the work identity
Makefile                    # switch/build/check targets; builds from a local upstream checkout
nix/
├── work.nix                # home-manager (both platforms): Go private modules, GKE prompt
│                           #   aliases, aspell words, ghr repo, mise tools, ssh key, fish functions, work.yaml
├── homebrew.nix            # nix-darwin (macOS): company tap and brews
└── workstation.nix         # home-manager (Linux): runtime dir and ssh-agent without systemd
config/
├── fish/functions/         # gcr, gcrn, gssh, kshell — linked into ~/.config/fish/functions/
└── garden/work.yaml        # work repositories, included by the upstream Garden manifest
```

## Placeholders to replace

| Placeholder                          | Where                                   |
| ------------------------------------ | --------------------------------------- |
| `Ada Lovelace`, `ada@example.com`    | `flake.nix` → `identity`                |
| GPG fingerprint and short id         | `flake.nix` → `identity.gpgKey`         |
| `ada` (username), `/Users/ada`       | `flake.nix`, `Makefile` (`HOME_CONFIG`) |
| `work-laptop`                        | `flake.nix`, `Makefile` (`DARWIN_HOST`) |
| `~/development/dotfiles`             | `flake.nix` (`dotfilesDir`), `Makefile` |
| `example-org`, `ExampleCorp`, `PROJ` | `nix/*.nix`, `config/`                  |

`identity` and `dotfilesDir` reach every upstream module as special args, so an
email, username, home path, or key id is never hardcoded in a module.

## Prerequisites

- A writable checkout of the upstream repository at `~/development/dotfiles`
  (`dotfilesDir`). Doom Emacs writes into it, the ghr dashboard tracks it, and
  `make garden/refresh` updates its manifest. The Makefile also builds from it
  (`--override-input dotfiles git+file://…`), so a private upstream works and its
  HEAD is the effective lock; there is no `flake.lock` here.
- Keybase logged in: the GPG signing key is imported from it on the first switch.
  See upstream `BOOTSTRAP.md` for the `gh` token and SSH key steps.

## macOS

```bash
git clone git@github.com:example-org/work-dotfiles.git ~/development/example-org/work-dotfiles
cd ~/development/example-org/work-dotfiles
make nix/darwin/switch      # or nix/darwin/build to build without switching
```

`flake.nix` passes `modules = [ ./nix/homebrew.nix ]` (nix-darwin) and
`homeModules = [ ./nix/work.nix ]` (home-manager) to `mkDarwin`. The host name
is pinned through `DARWIN_HOST` because darwin-rebuild otherwise uses the machine
hostname, which MDM-managed laptops rarely let you choose.

## Linux

```bash
git clone git@github.com:example-org/work-dotfiles.git ~/development/example-org/work-dotfiles
cd ~/development/example-org/work-dotfiles
make nix/linux/install      # first time only: single-user Nix, then enable flakes
make nix/linux/shell        # first time only: fish as the login shell
make nix/linux/switch
```

`mkHome` takes one `modules` list; `work.nix` is shared with macOS and
`workstation.nix` handles a host without a systemd user session (`XDG_RUNTIME_DIR`
and a shared ssh-agent socket under `~/.local/runtime`). Drop it on a host that
has systemd.

## Extension points used

Upstream leaves these open for a downstream module; `nix/work.nix` uses all of them:

- `programs.go.env` — `GOPRIVATE` / `GONOPROXY` for the company organisation
- `programs.starship.settings.kubernetes.contexts` — context aliases
- `programs.aspell.words` — extra personal dictionary entries
- `programs.ghr.repos` — extra repositories on the ghr dashboard
- `programs.mise.globalConfig` — extra global mise tools or settings
- `programs.ssh.settings` — the work identity file
- `home.file` entries under `~/.config/fish/functions/` (upstream links the
  directory file by file)
- `~/.config/garden/work.yaml`, included by the upstream Garden manifest

One more is available but not needed here, since this example signs everything with
the one work key: `programs.gpg.keybaseKeys` imports extra GPG keys from Keybase, for
a layer that signs some repositories with a second key through `programs.git.includes`.

`nix/homebrew.nix` appends to `homebrew.taps` and `homebrew.brews`;
`homebrew.casks` merges the same way.

## Commands

```bash
make nix/darwin/switch   # Rebuild and switch nix-darwin (macOS)
make nix/darwin/build    # Build without switching
make nix/linux/switch    # Apply home-manager (Linux)
make nix/check           # Evaluate the flake
make dotfiles/pull       # Fast-forward the upstream checkout
make garden/grow         # Clone every repository
make garden/refresh      # Regenerate work.yaml and the upstream manifest
```

Anything not tied to the employer or these machines belongs upstream.
