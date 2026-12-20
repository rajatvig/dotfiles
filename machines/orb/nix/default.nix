{
  lib,
  pkgs,
  modulesPath,
  username,
  uid,
  ...
}:

# NixOS machine running inside OrbStack on the Mac. Replaces the
# /etc/nixos/configuration.nix that OrbStack generates, so the host's custom
# root CAs that OrbStack copies into that file are left out.
let
  # OrbStack rewrites these two files itself, so they are imported in place
  # rather than copied here. Absolute paths are only readable with `--impure`.
  generated = [
    /etc/nixos/orbstack.nix
    /etc/nixos/incus.nix
  ];
  impure = builtins ? currentSystem;
in
{
  imports = [
    "${modulesPath}/virtualisation/lxc-container.nix"
  ]
  ++ (if impure then generated else [ ]);

  # A pure build (CI, `nix flake check`) evaluates without OrbStack's modules.
  # Such a system would boot without OrbStack's DNS and guest tools, so refuse
  # to activate it.
  system.preSwitchChecks.orbstackModules = lib.mkIf (!impure) ''
    echo "Built without OrbStack's generated modules; rebuild with --impure (make machines/orb/nix/switch)." >&2
    exit 1
  '';

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  programs.fish.enable = true;

  users.users.${username} = {
    inherit uid;
    extraGroups = [
      "wheel"
      "orbstack"
      "audio"
      "docker"
    ];

    # OrbStack reuses the macOS uid, which is below the normal-user range, so
    # isNormalUser is spelled out by hand.
    isSystemUser = true;
    group = "users";
    createHome = true;
    home = "/home/${username}";
    homeMode = "700";
    shell = pkgs.fish;
  };

  security.sudo.wheelNeedsPassword = false;

  # Native Docker daemon inside the machine; the package includes the CLI with
  # the compose and buildx plugins. On macOS the daemon comes from Colima.
  virtualisation.docker.enable = true;

  # OrbStack's generated configuration warns that mutable users cause bugs.
  users.mutableUsers = false;

  time.timeZone = "Europe/Dublin";

  networking = {
    dhcpcd.enable = false;
    useDHCP = false;
    useHostResolvConf = false;
  };

  systemd.network = {
    enable = true;
    networks."50-eth0" = {
      matchConfig.Name = "eth0";
      networkConfig = {
        DHCP = "ipv4";
        IPv6AcceptRA = true;
      };
      linkConfig.RequiredForOnline = "routable";
    };
  };

  # First NixOS release installed on this machine; not the running version.
  system.stateVersion = "25.11";
}
