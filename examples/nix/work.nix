{ config, lib, ... }:

let
  fishFunctions = ../config/fish/functions;
in
{
  # ============================================================================
  # Work-specific home-manager settings, layered over rajatvig/dotfiles.
  # Shared by the macOS laptop and the Linux host.
  # ============================================================================

  # Private Go modules hosted in the company GitHub organisation
  programs.go.env = {
    GONOPROXY = "github.com/example-org/*";
    GOPRIVATE = "github.com/example-org/*";
  };

  # Shorten GKE contexts in the prompt to project/cluster
  programs.starship.settings.kubernetes.contexts = [
    {
      context_pattern = "gke_(?P<project>[\\w-]+)_.*_(?P<cluster>[\\w-]+)";
      context_alias = "$project/$cluster";
    }
  ];

  # Company and product names for the personal aspell dictionary
  programs.aspell.words = [
    "ExampleCorp"
    "Deploybot"
  ];

  # Extra repositories on the ghr dashboard (upstream already adds dotfiles itself)
  programs.ghr.repos = [
    {
      name = "work-dotfiles";
      repo = "example-org/work-dotfiles";
      local_dir = "${config.home.homeDirectory}/development/example-org/work-dotfiles";
      show_prs = true;
      show_issues = true;
    }
  ];

  # Runtimes every work project expects, merged into ~/.config/mise/config.toml
  programs.mise.globalConfig.tools.node = "lts";

  # Work SSH key (programs.ssh itself is enabled by the upstream Linux modules)
  programs.ssh.settings."*".IdentityFile = "~/.ssh/id_work";

  home.file = {
    # Work repositories, included by the upstream Garden manifest
    ".config/garden/work.yaml".source = ../config/garden/work.yaml;
  }
  # Upstream links ~/.config/fish/functions file by file, so each function
  # here lands next to the upstream ones.
  // lib.mapAttrs'
    (name: _: lib.nameValuePair ".config/fish/functions/${name}" { source = fishFunctions + "/${name}"; })
    (builtins.readDir fishFunctions);
}
