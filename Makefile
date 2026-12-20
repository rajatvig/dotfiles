CDIR := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))

# Flake attribute name. darwin-rebuild defaults to the machine hostname, which
# need not match the configuration name, so it is pinned explicitly.
DARWIN_HOST ?= rajatvig-macbook

# OrbStack machines, configured from macOS. Each machine sees this checkout at
# the same path. NAME is the machine name (`orb list`).
ORB_NIX_MACHINE ?= nixos
ORB_NIX_HOST ?= orb-nix
ORB_UBUNTU_MACHINE ?= ubuntu
ORB_UBUNTU_CONFIG ?= rajatvig@orb-ubuntu

# With a terminal attached, orb switches it to raw mode and relies on the
# machine to end lines with a carriage return; in Ghostty that leaves the output
# stair-stepped. Nothing here is interactive, so every stream is detached from
# the terminal: stdin is closed and the output goes through cat. pipefail keeps
# the exit status of the orb command.
ORB := set -o pipefail; orb
ORB_NOTTY := </dev/null 2>&1 | cat

# $(call orb_ensure,DISTRO,MACHINE): create the machine unless it already exists.
orb_ensure = orb list -q | grep -qx $(2) || orb create $(1) $(2)

# Flakes are off on a fresh NixOS machine, so they are enabled for the command
# itself. The setuid wrappers are put first on PATH so that `--sudo` never picks
# the plain sudo binary.
ORB_NIX_REBUILD := $(ORB) -m $(ORB_NIX_MACHINE) sh -c 'PATH=/run/wrappers/bin:$$PATH NIX_CONFIG="experimental-features = nix-command flakes" exec nixos-rebuild "$$@"' nixos-rebuild

# Ubuntu is only managed at the user level, so the steps that need root are
# plain commands sent into the machine. `orb -m` quotes its arguments for the
# machine's login shell, so they arrive intact whether that is bash or fish.
ORB_UBUNTU := $(ORB) -m $(ORB_UBUNTU_MACHINE)
# Single-user Nix is not on the PATH of a non-interactive command, and flakes
# are off until the first home-manager switch writes nix.conf (mkHome sets it).
ORB_UBUNTU_NIX := $(ORB_UBUNTU) env NIX_CONFIG='experimental-features = nix-command flakes' sh -c 'PATH=$$HOME/.nix-profile/bin:$$PATH exec "$$@"' sh

# $(call orb_gpg,MACHINE): copy GPG secret keys from this Mac's keyring into the
# machine, skipping the ones it already has. The keys are ORB_GPG_KEYS, or by
# default the one the machine's git signs with. The machines cannot reach the
# Mac's gpg-agent and Keybase is not logged in there, so the key is piped across.
# --batch stores a passphrase-protected key as it is, without asking for it.
ORB_GPG_KEYS ?=
define orb_gpg
set -e -o pipefail; \
keys="$(ORB_GPG_KEYS)"; [ -n "$$keys" ] || keys=$$(orb -m $(1) git config --global user.signingkey </dev/null); \
for key in $$keys; do \
	if orb -m $(1) gpg --list-secret-keys $$key </dev/null >/dev/null 2>&1; then \
		echo "GPG key $$key is already in $(1)"; \
	else \
		echo "Copying GPG key $$key to $(1)"; \
		gpg --export-secret-keys $$key | orb -m $(1) gpg --batch --import 2>&1 | cat; \
	fi; \
done
endef

.DEFAULT_GOAL := help

# The bootstrap targets list their steps as prerequisites and rely on the order.
.NOTPARALLEL:

.PHONY: nix/check
nix/check: ## Check nix configuration for errors
	nix flake check $(CDIR)

.PHONY: nix/fmt
nix/fmt: ## Format every file with treefmt
	cd $(CDIR) && nix fmt

.PHONY: nix/fmt/check
nix/fmt/check: ## Fail if any file is not formatted (what CI runs)
	cd $(CDIR) && nix fmt -- --ci

.PHONY: hooks/install
hooks/install: ## Install the prek pre-commit hook (format and flake check)
	cd $(CDIR) && prek install

# Flake attribute names inside examples/flake.nix
EXAMPLE_DARWIN_HOST := work-laptop
EXAMPLE_HOME_CONFIG := ada@linux
EXAMPLE_WORKSTATION_CONFIG := user@workstation

.PHONY: nix/examples/check
nix/examples/check: ## Evaluate the downstream example flake against this checkout
	nix eval --raw $(CDIR)/examples#darwinConfigurations.$(EXAMPLE_DARWIN_HOST).config.system.build.toplevel.drvPath --override-input dotfiles git+file://$(CDIR) --no-write-lock-file
	nix eval --raw '$(CDIR)/examples#homeConfigurations."$(EXAMPLE_HOME_CONFIG)".activationPackage.drvPath' --override-input dotfiles git+file://$(CDIR) --no-write-lock-file
	nix eval --raw '$(CDIR)/examples#homeConfigurations."$(EXAMPLE_WORKSTATION_CONFIG)".activationPackage.drvPath' --override-input dotfiles git+file://$(CDIR) --no-write-lock-file

.PHONY: nix/update
nix/update: ## Update flake lock file
	nix flake update --flake $(CDIR)

.PHONY: nix/repair
nix/repair: ## Repair corrupted nix store references
	nix-store --verify --check-contents --repair

.PHONY: machines/orb/bootstrap
machines/orb/bootstrap: machines/orb/nix/bootstrap machines/orb/ubuntu/bootstrap ## First-time setup of every OrbStack machine (run from macOS)

.PHONY: machines/orb/gpg
machines/orb/gpg: machines/orb/nix/gpg machines/orb/ubuntu/gpg ## Copy the GPG signing key from the Mac into every OrbStack machine

.PHONY: machines/orb/switch
machines/orb/switch: machines/orb/nix/switch machines/orb/ubuntu/switch ## Apply the configuration to every OrbStack machine (run from macOS)

.PHONY: machines/orb/nix/create
machines/orb/nix/create: ## Create the NixOS OrbStack machine if missing
	$(call orb_ensure,nixos,$(ORB_NIX_MACHINE))

.PHONY: machines/orb/nix/bootstrap
machines/orb/nix/bootstrap: machines/orb/nix/create machines/orb/nix/switch machines/orb/nix/gpg ## First-time setup of the NixOS OrbStack machine

.PHONY: machines/orb/nix/switch
machines/orb/nix/switch: ## Rebuild and switch the NixOS OrbStack machine
	$(ORB_NIX_REBUILD) switch --flake $(CDIR)#$(ORB_NIX_HOST) --impure --sudo $(ORB_NOTTY)

.PHONY: machines/orb/nix/build
machines/orb/nix/build: ## Build the NixOS OrbStack machine without switching
	$(ORB_NIX_REBUILD) build --flake $(CDIR)#$(ORB_NIX_HOST) --impure $(ORB_NOTTY)

.PHONY: machines/orb/nix/gpg
machines/orb/nix/gpg: ## Copy the GPG signing key from the Mac into the NixOS machine if missing
	@$(call orb_gpg,$(ORB_NIX_MACHINE))

.PHONY: machines/orb/ubuntu/create
machines/orb/ubuntu/create: ## Create the Ubuntu OrbStack machine if missing
	$(call orb_ensure,ubuntu,$(ORB_UBUNTU_MACHINE))

.PHONY: machines/orb/ubuntu/certs
machines/orb/ubuntu/certs: ## Remove the host root CAs OrbStack copies into the Ubuntu machine
	$(ORB_UBUNTU) sh -c 'f=/usr/local/share/ca-certificates/orbstack-extra-certs.crt; [ ! -e $$f ] || { sudo rm -f $$f && sudo update-ca-certificates --fresh >/dev/null; }' $(ORB_NOTTY)

.PHONY: machines/orb/ubuntu/install
machines/orb/ubuntu/install: ## Install single-user Nix in the Ubuntu machine if missing
	$(ORB_UBUNTU) sh -c '[ -x $$HOME/.nix-profile/bin/nix ] || { sudo apt-get update && sudo apt-get install -y curl xz-utils && curl -L https://nixos.org/nix/install | sh -s -- --no-daemon --no-modify-profile; }' $(ORB_NOTTY)

.PHONY: machines/orb/ubuntu/docker
machines/orb/ubuntu/docker: ## Install Docker from Ubuntu's packages in the Ubuntu machine if missing
	$(ORB_UBUNTU) sh -c 'command -v dockerd >/dev/null || { sudo apt-get update && sudo apt-get install -y docker.io docker-compose-v2 docker-buildx; }; sudo usermod -aG docker $$(id -un)' $(ORB_NOTTY)

.PHONY: machines/orb/ubuntu/shell
machines/orb/ubuntu/shell: ## Make the home-manager fish the Ubuntu machine's login shell
	$(ORB_UBUNTU) sh -c 'fish=$$HOME/.nix-profile/bin/fish; test -x $$fish && { grep -qxF $$fish /etc/shells || echo $$fish | sudo tee -a /etc/shells >/dev/null; } && sudo chsh -s $$fish $$(id -un)' $(ORB_NOTTY)

.PHONY: machines/orb/ubuntu/gpg
machines/orb/ubuntu/gpg: ## Copy the GPG signing key from the Mac into the Ubuntu machine if missing
	@$(call orb_gpg,$(ORB_UBUNTU_MACHINE))

# The GPG key and the login shell come last: gpg, git and fish only exist after
# the first switch.
.PHONY: machines/orb/ubuntu/bootstrap
machines/orb/ubuntu/bootstrap: machines/orb/ubuntu/create machines/orb/ubuntu/certs machines/orb/ubuntu/install machines/orb/ubuntu/docker machines/orb/ubuntu/switch machines/orb/ubuntu/gpg machines/orb/ubuntu/shell ## First-time setup of the Ubuntu OrbStack machine

.PHONY: machines/orb/ubuntu/switch
machines/orb/ubuntu/switch: ## Apply home-manager on the Ubuntu OrbStack machine
	$(ORB_UBUNTU_NIX) nix run home-manager -- switch -b backup --flake '$(CDIR)#$(ORB_UBUNTU_CONFIG)' $(ORB_NOTTY)

.PHONY: machines/darwin/xcode
machines/darwin/xcode: ## bootstrap xcode
	xcode-select --install || true

.PHONY: machines/darwin/brew
machines/darwin/brew: ## install homebrew
	/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

.PHONY: machines/darwin/install
machines/darwin/install: ## install nix
	curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install

.PHONY: machines/darwin/bootstrap
machines/darwin/bootstrap: ## First switch on a new Mac, before darwin-rebuild is installed
	system=$$(nix build --no-link --print-out-paths $(CDIR)#darwinConfigurations.$(DARWIN_HOST).system) && \
		sudo env $$system/sw/bin/darwin-rebuild switch --flake $(CDIR)#$(DARWIN_HOST)

.PHONY: machines/darwin/switch
machines/darwin/switch: ## Rebuild and switch nix-darwin configuration (macOS)
	sudo env darwin-rebuild switch --flake $(CDIR)#$(DARWIN_HOST)

.PHONY: machines/darwin/build
machines/darwin/build: ## Build nix-darwin configuration without switching
	darwin-rebuild build --flake $(CDIR)#$(DARWIN_HOST)

.PHONY: garden/grow
garden/grow: ## get all repositories
	garden grow "@*"

.PHONY: garden/refresh
garden/refresh: ## Refresh garden.yaml from ~/development repositories
	$(CDIR)/scripts/refresh-garden.sh

.PHONY: fix/bazel
fix/bazel: ## Remove macOS quarantine flags from Bazel cache
	find ~/Library/Caches/bazel -type f -exec xattr -d com.apple.provenance {} + 2>/dev/null || true

.PHONY: clean
clean: clean/docker clean/go clean/nix ## Clean Docker, Go build cache, Nix store

.PHONY: clean/docker
clean/docker: ## Clean Docker cache
	docker system prune -a -f

.PHONY: clean/go
clean/go: ## Clean Go build cache
	go clean -cache -modcache

.PHONY: clean/nix
clean/nix: ## Aggressive Nix cleanup (delete old generations and GC)
	nix-env --delete-generations old
	sudo nix-env --profile /nix/var/nix/profiles/system --delete-generations old
	nix-store --gc
	nix-store --optimise

.PHONY: clean/direnv
clean/direnv: ## Clean old direnv flake profiles
	find ~/development -name ".direnv" -type d -exec rm -rf {}/flake-profile-* \;

.PHONY: help
help:
	@echo "Dotfiles Management"
	@echo "==================="
	@echo ""
	@grep -E '^[a-zA-Z/_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
