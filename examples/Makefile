CDIR := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))

# Writable checkout of the upstream repository (rajatvig/dotfiles).
# Keep in sync with dotfilesDir in flake.nix.
DOTFILES ?= $(HOME)/development/dotfiles

# Build from the local checkout instead of GitHub: works for a private upstream
# and makes the checkout's HEAD the effective lock, so no flake.lock is kept
# here (upstream pins nixpkgs and friends in its own lock file).
NIX_FLAGS := --override-input dotfiles git+file://$(DOTFILES) --no-write-lock-file

# Flake attribute names. darwin-rebuild defaults to the machine hostname, which
# need not match the configuration name, so both are pinned explicitly.
DARWIN_HOST ?= work-laptop
HOME_CONFIG ?= ada@linux

.DEFAULT_GOAL := help

.PHONY: nix/check
nix/check: ## Check nix configuration for errors
	nix flake check $(CDIR) $(NIX_FLAGS)

.PHONY: dotfiles/pull
dotfiles/pull: ## Fast-forward the upstream dotfiles checkout
	git -C $(DOTFILES) pull --ff-only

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
	mkdir -p $(HOME)/.local/runtime && chmod 700 $(HOME)/.local/runtime
	XDG_RUNTIME_DIR=$(HOME)/.local/runtime PATH="${HOME}/.nix-profile/bin:${PATH}" nix run home-manager -- switch --flake $(CDIR)#$(HOME_CONFIG) $(NIX_FLAGS)

.PHONY: nix/darwin/switch
nix/darwin/switch: ## Rebuild and switch nix-darwin configuration (macOS)
	sudo env darwin-rebuild switch --flake $(CDIR)#$(DARWIN_HOST) $(NIX_FLAGS)

.PHONY: nix/darwin/build
nix/darwin/build: ## Build nix-darwin configuration without switching
	darwin-rebuild build --flake $(CDIR)#$(DARWIN_HOST) $(NIX_FLAGS)

.PHONY: garden/grow
garden/grow: ## Clone every repository (upstream manifest plus work.yaml)
	garden grow "@*"

.PHONY: garden/refresh
garden/refresh: ## Refresh work.yaml from ~/development/example-org and the upstream manifest from the rest
	$(DOTFILES)/scripts/refresh-garden.sh $(CDIR)/config/garden/work.yaml $(HOME)/development/example-org
	$(DOTFILES)/scripts/refresh-garden.sh $(DOTFILES)/config/.config/garden/garden.yaml $(HOME)/development $(CDIR)/config/garden/work.yaml

.PHONY: help
help:
	@echo "Work dotfiles layer"
	@echo "==================="
	@echo ""
	@grep -E '^[a-zA-Z/_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-30s\033[0m %s\n", $$1, $$2}'
