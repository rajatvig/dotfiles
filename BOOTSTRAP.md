# Bootstrap

Steps to bring up a fresh machine — a new **macOS** Mac or a **Linux** host.
Keybase is the root of trust: once you're logged in, it seeds the `gh` token
(from KBFS) and the GPG signing key (imported by the `gpg.nix` activation during
`make … switch`).

Downstream layers (work machines) carry their own bootstrap notes; the steps
below cover this repository on its own.

## Prerequisites

Keybase installed and logged in — everything below reads secrets from it:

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

## 2. Generate an SSH key

```bash
ssh-keygen -o -a 100 -t ed25519 -f ~/.ssh/id_ed25519 -C rajat.vig@gmail.com -N ''
```

## 3. Configure `gh` with the personal token

Pull the personal `hosts.yml` from KBFS so `gh` can register the new key:

```bash
mkdir -p ~/.config/gh
rm -f ~/.config/gh/*.yml
cp /keybase/private/rajatvig/dotfiles/gh/personal/*.yml ~/.config/gh/hosts.yml
```

> **Do not run `gh auth login`** — it moves the token into the OS keychain and strips
> `oauth_token` from `hosts.yml`, breaking the KBFS-backed setup. `gh auth status`
> should report the token coming from `…/hosts.yml`, not `(keyring)`.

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
