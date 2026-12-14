CDIR := $(patsubst %/,%,$(dir $(abspath $(lastword $(MAKEFILE_LIST)))))

# Writable checkout of the upstream repository (rajatvig/dotfiles).
# Keep in sync with dotfilesDir in flake.nix.
DOTFILES ?= $(HOME)/development/rajatvig/dotfiles

# Build from the local checkout instead of GitHub: works for a private upstream
# and makes the checkout's HEAD the effective lock, so no flake.lock is kept
# here (upstream pins nixpkgs and friends in its own lock file).
NIX_FLAGS := --override-input dotfiles git+file://$(DOTFILES) --no-write-lock-file

# Flake attribute names. darwin-rebuild defaults to the machine hostname, which
# need not match the configuration name, so both are pinned explicitly.
DARWIN_HOST ?= work-laptop
HOME_CONFIG ?= ada@linux

# GCP Cloud Workstation, configured from macOS. The steps are in
# scripts/workstation.sh, which is piped to bash on the workstation over
# `gcloud workstations ssh`; no make target is ever run there. The workstation
# must be started. bash is named explicitly because the login shell becomes fish.
WS_NAME ?= my-workstation
WS_PROJECT ?= example-project
WS_CLUSTER ?= example-cluster
WS_CONFIG ?= example-config
WS_REGION ?= us-central1

# $(call ws_gcloud,COMMAND): gcloud workstations COMMAND for this workstation.
ws_gcloud = gcloud workstations $(1) --project=$(WS_PROJECT) --cluster=$(WS_CLUSTER) --config=$(WS_CONFIG) --region=$(WS_REGION) $(WS_NAME)
# $(call ws_run,STEP...): run steps of scripts/workstation.sh on the workstation.
# `gcloud workstations ssh` exits 0 even when the remote command fails, so the
# target fails unless the script's closing line comes back.
ws_run = $(call ws_gcloud,ssh) --command='bash -s -- $(1)' < $(CDIR)/scripts/workstation.sh 2>&1 | awk '{ print } /^==> workstation: done$$/ { ok = 1 } END { exit !ok }'

.DEFAULT_GOAL := help

.PHONY: nix/check
nix/check: ## Check nix configuration for errors
	nix flake check $(CDIR) $(NIX_FLAGS)

.PHONY: dotfiles/pull
dotfiles/pull: ## Fast-forward the upstream dotfiles checkout
	git -C $(DOTFILES) pull --ff-only

.PHONY: machines/linux/install
machines/linux/install: ## Install nix (single-user mode for Linux)
	curl -L https://nixos.org/nix/install | sh -s -- --no-daemon

.PHONY: machines/linux/shell
machines/linux/shell: ## Set fish as default shell
	echo $$(which fish) | sudo tee -a /etc/shells
	chsh -s $$(which fish)

# mkHome writes ~/.config/nix/nix.conf (flakes and the binary cache), so flakes
# are only passed by hand here, for the first switch. Do not create that file.
.PHONY: machines/linux/switch
machines/linux/switch: ## Apply home-manager configuration (Linux)
	mkdir -p $(HOME)/.local/runtime && chmod 700 $(HOME)/.local/runtime
	XDG_RUNTIME_DIR=$(HOME)/.local/runtime PATH="${HOME}/.nix-profile/bin:${PATH}" NIX_CONFIG="experimental-features = nix-command flakes" nix run home-manager -- switch --flake $(CDIR)#$(HOME_CONFIG) $(NIX_FLAGS)

.PHONY: machines/workstation/start
machines/workstation/start: ## Start the Cloud Workstation
	$(call ws_gcloud,start)

.PHONY: machines/workstation/stop
machines/workstation/stop: ## Stop the Cloud Workstation
	$(call ws_gcloud,stop)

.PHONY: machines/workstation/bootstrap
machines/workstation/bootstrap: ## First-time setup of a started Cloud Workstation; restart it afterwards
	$(call ws_run,clone startup install switch shell)

.PHONY: machines/workstation/switch
machines/workstation/switch: ## Pull, then apply home-manager on the workstation (builds what is pushed)
	$(call ws_run,pull switch)

.PHONY: machines/workstation/startup
machines/workstation/startup: ## Pull, then install the boot scripts on the workstation
	$(call ws_run,pull startup)

.PHONY: machines/darwin/switch
machines/darwin/switch: ## Rebuild and switch nix-darwin configuration (macOS)
	sudo env darwin-rebuild switch --flake $(CDIR)#$(DARWIN_HOST) $(NIX_FLAGS)

.PHONY: machines/darwin/build
machines/darwin/build: ## Build nix-darwin configuration without switching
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
