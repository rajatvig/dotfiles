# Bootstrap

Steps to bring up a fresh machine — a new **macOS** Mac or a **Linux** host.
Two credentials are needed: a `gh` token, obtained with `gh auth login` and kept
in the OS keychain, and the GPG signing key, which lives in Keybase and is
imported by the `gpg.nix` activation during `make … switch`.

Downstream layers (work machines) carry their own bootstrap notes; the steps
below cover this repository on its own.

## Prerequisites

Keybase installed and logged in — the GPG signing key is imported from it:

```bash
keybase login
keybase status   # confirm you're logged in before continuing
```

## 1. macOS only: install the toolchain

```bash
xcode-select --install || true
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
brew install gh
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
gh repo clone rajatvig/dotfiles "$HOME/dotfiles"
```

## 6. Build and switch

**macOS:**

```bash
cd ~/dotfiles
make nix/darwin/install   # installs Determinate Nix
make nix/darwin/switch
```

**Linux:**

```bash
cd ~/dotfiles
make nix/linux/install    # single-user Nix; then enable flakes (see command output)
make nix/linux/shell      # set fish as the default shell
make nix/linux/switch
```

The GPG signing key is imported from Keybase on the first `switch`; if Keybase
wasn't logged in, run `keybase login` and re-run the switch.
