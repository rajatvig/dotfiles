CDIR := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))

# Flake attribute names. darwin-rebuild defaults to the machine hostname, which
# need not match the configuration name, so both are pinned explicitly.
DARWIN_HOST ?= rajatvig-macbook
HOME_CONFIG ?= rajatvig@linux

# OrbStack machine name (`orb list`) and the flake attribute it is built from.
ORB_MACHINE ?= nixos
ORB_HOST ?= orb
# Runs inside the machine, which sees this checkout at the same path. Flakes are
# off on a fresh machine, so they are enabled for the command itself.
ORB_REBUILD := orb -m $(ORB_MACHINE) env NIX_CONFIG='experimental-features = nix-command flakes' nixos-rebuild

.DEFAULT_GOAL := help

.PHONY: nix/check
nix/check: ## Check nix configuration for errors
	nix flake check $(CDIR)

# Flake attribute names inside examples/flake.nix
EXAMPLE_DARWIN_HOST := work-laptop
EXAMPLE_HOME_CONFIG := ada@linux

.PHONY: nix/examples/check
nix/examples/check: ## Evaluate the downstream example flake against this checkout
	nix eval --raw $(CDIR)/examples#darwinConfigurations.$(EXAMPLE_DARWIN_HOST).config.system.build.toplevel.drvPath --override-input dotfiles git+file://$(CDIR) --no-write-lock-file
	nix eval --raw '$(CDIR)/examples#homeConfigurations."$(EXAMPLE_HOME_CONFIG)".activationPackage.drvPath' --override-input dotfiles git+file://$(CDIR) --no-write-lock-file

.PHONY: nix/update
nix/update: ## Update flake lock file
	nix flake update --flake $(CDIR)

.PHONY: nix/repair
nix/repair: ## Repair corrupted nix store references
	nix-store --verify --check-contents --repair

.PHONY: nix/linux/install
nix/linux/install: ## Install nix (single-user mode for Linux)
	curl -L https://nixos.org/nix/install | sh -s -- --no-daemon
	@echo ""
	@echo "Then enable flakes:"
	@echo "  mkdir -p ~/.config/nix"
	@echo "  echo 'experimental-features = nix-command flakes' >> ~/.config/nix/nix.conf"

.PHONY: nix/linux/shell
nix/linux/shell: ## Set fish as default shell
	echo $$(which fish) | sudo tee -a /etc/shells
	chsh -s $$(which fish)

.PHONY: nix/linux/switch
nix/linux/switch: ## Apply home-manager configuration (Linux)
	PATH="${HOME}/.nix-profile/bin:${PATH}" nix run home-manager -- switch --flake $(CDIR)#$(HOME_CONFIG)

.PHONY: nix/orb/switch
nix/orb/switch: ## Rebuild and switch the OrbStack NixOS machine (run from macOS)
	$(ORB_REBUILD) switch --flake $(CDIR)#$(ORB_HOST) --impure --sudo

.PHONY: nix/orb/build
nix/orb/build: ## Build the OrbStack NixOS machine without switching (run from macOS)
	$(ORB_REBUILD) build --flake $(CDIR)#$(ORB_HOST) --impure

.PHONY: nix/darwin/xcode
nix/darwin/xcode: ## bootstrap xcode
	xcode-select --install || true

.PHONY: nix/darwin/brew
nix/darwin/brew: ## install homebrew
	/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

.PHONY: nix/darwin/install
nix/darwin/install: ## install nix
	curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install

.PHONY: nix/darwin/bootstrap
nix/darwin/bootstrap: ## First switch on a new Mac, before darwin-rebuild is installed
	system=$$(nix build --no-link --print-out-paths $(CDIR)#darwinConfigurations.$(DARWIN_HOST).system) && \
		sudo env $$system/sw/bin/darwin-rebuild switch --flake $(CDIR)#$(DARWIN_HOST)

.PHONY: nix/darwin/switch
nix/darwin/switch: ## Rebuild and switch nix-darwin configuration (macOS)
	sudo env darwin-rebuild switch --flake $(CDIR)#$(DARWIN_HOST)

.PHONY: nix/darwin/build
nix/darwin/build: ## Build nix-darwin configuration without switching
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
