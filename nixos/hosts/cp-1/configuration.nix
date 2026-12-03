{
  config,
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./hardware-configuration.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelModules = [
    "overlay"
    "br_netfilter"
  ];

  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;

    "net.bridge.bridge-nf-call-iptables" = 1;
    "net.bridge.bridge-nf-call-ip6tables" = 1;
  };

  nix.settings.experimental-features = ["nix-command" "flakes"];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 3d";
  };

  networking.hostName = "home-cp-1";
  networking.networkmanager.enable = true;

  networking.firewall = {
    enable = true;
    checkReversePath = false;
    allowPing = true;

    allowedTCPPorts = [
      22 # SSH

      # k3s HA
      # 2379
      # 2380

      4240 # Cilium Health
      4244 # Hubble server
      4245 # Hubble Relay
      6443 # API Server
      9962 # Prometheus metrics (cilium-agent)
      9963 # Prometheus metrics (cilium-operator)
      9964 # Prometheus metrics (cilium-envoy)
      10250 # Kubelet
    ];

    allowedTCPPortRanges = [
      {
        from = 10000;
        to = 20000;
      }
    ];

    allowedUDPPorts = [
      8472 # Cilium VXLAN

      # Wireguard Enc
      # 51871
    ];

    allowedUDPPortRanges = [
      {
        from = 10000;
        to = 20000;
      }
    ];

    trustedInterfaces = [
      "cilium_host"
      "cilium_net"
      "cilim_vxlan"
      "lxc+"
    ];
  };

  fileSystems."/var/lib/rancher/k3s/storage" = {
    device = "/dev/disk/by-label/LOCALPV";
    fsType = "ext4";
  };

  systemd.tmpfiles.settings."local-pv" = {
    "/var/lib/rancher/k3s/storage/prometheus".d = {
      mode = "0770";
      user = "1000";
      group = "2000";
    };
    "/var/lib/rancher/k3s/storage/alertmanager".d = {
      mode = "0770";
      user = "1000";
      group = "2000";
    };
    "/var/lib/rancher/k3s/storage/grafana".d = {
      mode = "0770";
      user = "472";
      group = "472";
    };
    "/var/lib/rancher/k3s/storage/uptime-kuma".d = {
      mode = "0770";
      user = "1020";
      group = "1020";
    };
  };

  time.timeZone = "Asia/Seoul";
  i18n.defaultLocale = "en_US.UTF-8";

  services.qemuGuest.enable = true;
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = ["chaewoon"];
    };
  };
  services.k3s = {
    enable = true;
    role = "server";
    extraFlags = toString [
      "--cluster-init"

      "--disable traefik"
      "--disable servicelb"
      "--disable local-storage"
      "--disable metrics-server"

      "--flannel-backend=none"
      "--disable-kube-proxy"
      "--disable-network-policy"

      "--kube-apiserver-arg=service-account-issuer=https://oidc.chaewoon.work"
      "--kube-apiserver-arg=service-account-jwks-uri=https://oidc.chaewoon.work/openid/v1/jwks"

      "--secrets-encryption"
      "--secrets-encryption-provider=secretbox"
    ];
  };

  environment.systemPackages = with pkgs; [
    bash
    git
    github-cli
    vim
    wget
    tree
    kubectl
    kubernetes-helm
    cilium-cli
    istioctl
    kubeseal
    sops
    fluxcd
    trivy
    jq
    yq-go
    fzf
    fd
    gnumake
    tcpdump
    sysdig
    util-linux
    btop
    parted
    python3
  ];

  environment.variables.EDITOR = "vim";

  system.stateVersion = "26.05";

  users.users.chaewoon = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
    ];
    shell = pkgs.bash;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII08LI9t910Yh1nhRlogHAdNUp8PvrXA5a+xXE6NMAfH chaewoon@gangchaeun-ui-MacBookAir.local"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA+XpFW8WRZcu3noIrPVidAyADg52sv/tjlV3OZ+zHHN chaewoon@spaceship"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIAZ6h3hhUEzCb2bq+qketwd9kMijMFfH+fVwo2nxRWV proxmox@pve-01"
    ];
  };
}
