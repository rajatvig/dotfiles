# Bootstrap

Steps to bring up a fresh machine — a new **macOS** Mac or a **Linux** host.
Two credentials are needed: a `gh` token, obtained with `gh auth login` and kept
in the OS keychain, and the GPG signing key, which lives in Keybase and is
imported by the `gpg.nix` activation during `make … switch`.

This repository always lives at `~/development/rajatvig/dotfiles`. A downstream
layer for a work or personal machine is its own repository, checked out beside
it under a different name, and carries its own bootstrap notes; the steps below
cover this repository on its own.

## Prerequisites

Keybase holds the GPG signing key. Log in before the first switch and the key is
imported during it:

```bash
keybase login
keybase status   # confirm you're logged in before continuing
```

On macOS, step 1 installs Keybase. On Linux the `keybase` CLI arrives with the
first switch, so log in after it and switch again.

## 1. macOS only: install the toolchain

```bash
xcode-select --install || true
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew install gh
brew install --cask keybase
```

> On Linux, install `gh` from the distribution's packages instead. Either way this
> copy is only needed until the first switch, which installs `gh` from Nix.

## 2. Generate an SSH key

```bash
ssh-keygen -o -a 100 -t ed25519 -f ~/.ssh/id_ed25519 -C rajat.vig@gmail.com -N ''
```

## 3. Log in to GitHub

```bash
gh auth login --hostname github.com --git-protocol ssh --scopes admin:public_key --web
gh auth status   # macOS: the token should be reported as (keyring)
```

The token is stored in the OS keychain (the macOS Keychain, or the Secret Service
keyring on Linux); `~/.config/gh/hosts.yml` only records the account name. On a
Linux host with no keyring, `gh` falls back to writing the token into `hosts.yml`.
The `admin:public_key` scope is what lets the next step upload the SSH key.

## 4. Register the public key with GitHub

```bash
gh ssh-key add -t "$(hostname -s)" ~/.ssh/id_ed25519.pub
```

## 5. Clone this repo

```bash
gh repo clone rajatvig/dotfiles "$HOME/development/rajatvig/dotfiles"
```

## 6. Build and switch

**macOS:**

```bash
cd ~/development/rajatvig/dotfiles
make machines/darwin/install   # installs Determinate Nix
```

Open a new shell so `nix` is on `PATH`, then run the first switch. `darwin-rebuild`
is not installed yet, so `machines/darwin/bootstrap` builds the system and uses the
`darwin-rebuild` inside it:

```bash
cd ~/development/rajatvig/dotfiles
make machines/darwin/bootstrap
```

Every later change uses `make machines/darwin/switch`.

**Linux:** a standalone host is set up from its downstream flake, which carries
the `nix/linux/{install,shell,switch}` targets (see `examples/`).

**OrbStack machines** (from macOS, after the Mac itself is set up):

```bash
make machines/orb/bootstrap    # or machines/orb/nix/bootstrap, machines/orb/ubuntu/bootstrap
```

The machines need nothing installed first: the bootstrap creates them when they
are missing and configures them from the macOS checkout. Every later change uses
`make machines/orb/switch`.

On the Mac the GPG signing key is imported from Keybase on the first `switch`; if
Keybase wasn't logged in, run `keybase login` and re-run the switch. The OrbStack
machines get the key from the Mac's keyring instead, as the last bootstrap step
(`make machines/orb/gpg` to repeat it), and use the Mac's SSH agent, which OrbStack
forwards.
