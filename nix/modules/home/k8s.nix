{ pkgs, ... }:

{
  # ============================================================================
  # Kubernetes Ecosystem
  # ============================================================================

  home.packages = with pkgs; [
    kubectl # Kubernetes CLI
    kubernetes-helm # Package manager for Kubernetes
    krew # kubectl plugin manager
    kustomize # Kubernetes configuration customization tool
    kind # Kubernetes in Docker
    istioctl # Istio service mesh CLI
    kn # Knative CLI
  ];

  # ============================================================================
  # k9s - Kubernetes CLI Manager
  # ============================================================================

  programs.k9s = {
    enable = true;

    settings = {
      k9s = {
        refreshRate = 2;
        maxConnRetry = 5;
        enableMouse = false;
        headless = false;
        logoless = false;
        crumbsless = false;
        readOnly = false;
        noIcons = false;

        logger = {
          tail = 100;
          buffer = 5000;
          sinceSeconds = -1;
          fullScreenLogs = false;
          textWrap = false;
          showTime = false;
        };

        thresholds = {
          cpu = {
            critical = 90;
            warn = 70;
          };
          memory = {
            critical = 90;
            warn = 70;
          };
        };
      };
    };
  };

  # ============================================================================
  # Shell Aliases
  # ============================================================================

  home.shellAliases = {
    # Kubernetes abbreviations
    k = "kubectl";
    kgp = "kubectl get pods";
    kgs = "kubectl get services";
    kgd = "kubectl get deployments";
    kgi = "kubectl get ingress";
    kgn = "kubectl get nodes";
    kdp = "kubectl describe pod";
    kds = "kubectl describe service";
    kdd = "kubectl describe deployment";
    kl = "kubectl logs";
    klf = "kubectl logs -f";
    kx = "kubectl exec -it";
  };
}
