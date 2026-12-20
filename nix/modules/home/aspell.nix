{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.aspell;

  words = [
    "API"
    "APIs"
    "AlertManager"
    "Blackbox"
    "DNS"
    "GCP"
    "GKE"
    "Gearman"
    "Gerrit"
    "GitHub"
    "Grafana"
    "IAM"
    "ILB"
    "JSON"
    "KSA"
    "Kubernetes"
    "Nagios"
    "OPA"
    "OpenStack"
    "Provisioners"
    "RBAC"
    "Rajat"
    "StackDriver"
    "Tanka"
    "Terraform"
    "UI"
    "VPC"
    "Vig"
    "Webhooks"
    "alertmanager"
    "balancer"
    "centos"
    "cloudbuild"
    "colordiff"
    "deadman"
    "dev"
    "gcloud"
    "gke"
    "gradle"
    "highlightjs"
    "iam"
    "jsonnet"
    "ksonnet"
    "kube"
    "namespace"
    "nodepool"
    "prometheus"
    "provisioner"
    "revealjs"
    "revealjsdir"
    "stateful"
    "subnetwork"
    "subnetworks"
    "sudo"
    "terraform"
    "toc"
    "toclevels"
    "webhooks"
    "workflow"
  ]
  ++ cfg.words;
in
{
  # ============================================================================
  # Aspell - Spell Checker
  # ============================================================================

  options.programs.aspell.words = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Extra entries for the personal aspell word list.";
  };

  config = {
    home.packages = with pkgs; [
      aspell
      aspellDicts.en
    ];

    home.file = {
      # Personal replacement list (common typos and their corrections)
      ".aspell.en.prepl".text = ''
        personal_repl-1.1 en 0
        apis API
        aplly apply
        balancers Balancer
        balancers Balances
        bazil Bazel
        degradations degradation
        devies devices
        entie entire
        googled Google's
        laye layer
        lesst last
        libary library
        librares libraries
        memcaches Memcached's
        mutlple multiple
        regex regexp
        slas Slam's
        th tb
        visibily visibility
      '';

      # Personal word list (custom dictionary)
      ".aspell.en.pws".text =
        "personal_ws-1.1 en ${toString (builtins.length words)}\n" + lib.concatLines words;
    };
  };
}
