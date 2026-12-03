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
      "ssh-mldsa44-ed25519@openssh.com AAAAH3NzaC1tbGRzYTQ0LWVkMjU1MTlAb3BlbnNzaC5jb20AAAVA4ww5vfwueCJKvthuiE706QmyT72ubiDT2/z2B35bVqgPwD8d7KkJzRduxBEJaNysPZmP/M52TV7SlTbqB3YnK9eI42qwImjx6QVy9n0dFQxr80btH9udC5oY9/ZdS6ZIX2KBk6n5JEx7BVaE95U0CnVopB6yWnxHEgmLaPv5a9AbzzF7Bk35+K3EgovaH2TSWmPW5sXiWJOnJkrhMWeHKvqh258p1YMURjcRbSMsn3//k9aPsKQkh223/yxZ7O3Q6LljLGQLOHBJtV8L/8Jutzz2bPAh+aBtQFjt/wiGr0ecpUcVQO+88TkNoMTkXfGAOSGIvJMZbIIbyhNFA0rQxmrRPrMnULkFblU+esi7HUp6z9Hr9oAAvR8d0o7KkgHi6S+VPHDSytuD9UC8LawpDBnXLODF1XhNXIyx6gDQEAJkxCuu4I8qDXQjSheHmFZPbYDoDeLq7GzI/LI0ciqekSnwqA1u9LANUQenG+DV2bVDkhNk2DOHDBfvqQgTDZGu5QoTj4PawObMEViwe+LbV2mqJvhQL9kn+Ih0jvqnFaQUEb4Ym0HJaPYUT3iN6iQYKE+tHrxEuhdLkZ45pfvRNlpRliVCotpC2HoPHHyvptedWpfwk4pU2hWGwyaBH784DhCWYt8V6uDNV6FnaZKsIc6hWn1cz+6qP0/dZH5nsUUxpAznEBkR06f+oV9UGLnshoc7aZwAP/HFJEbH0QQ3Li6MkjiyWOdp/tHumXcme/HahKnArL6xQCdpnKytJA4XCH6hegroJg4dWGLPQRf62a7nSRSqliKN62H5OnydigtNC5Pi89tPdiAhNdlXiB63VlZp1N3vxZToDNNSjfE2gleJ+PN5wWUGPG+t6sSyr7YhRiE4Fg7XCd+6pl3gNv4iv1H9jInZOK05esjDWOVOpDWfVjtNOK5srlJJwJu/fDlgfEDrrTRyHvs5ZKsPRjwGWnSBfA+MJkTOa2UZJ8QowAC+LoM9j/7pGYKoiWCkzFT5+dcf1zziR2vHOY7PXefN+Gkf/I7eOYkLniicfrIubMtdiCgscx0vQ0+KOUFzkqDXGU5MkJsHc6+z73YVQ8SQxpyui+WOI2sUT3tvHX+SbwGAF+wd+8fetMC3oMi950z7QN5me4cJpg7X6mkJxWDad50xZzyhv36H2iSb6E8lr/rhm791fYzzEcQXjimxtflOCRgYyQNGpguwN/hFXzNVkqg1Rv25lX4IGAikiEpS6AtO6Qr867Wolf4wIOx+24Ft8FmsMNs7n06N1S3gt3yD39GGZ54PgRAIuKfuyf8ebpUdTI86OpvA2o7W6Sw8cw4f686Fne98FrznMHAhwvZjgBVH6QU81YjYIbJ9YaI64xzDaom8CRjLjCMGmHQxq5RYaryOx07HQmtxt20MX+Bf9eC2+L/Ovrvy8lfDwnnVv10qCN43dthzhKMeNU6CfoCPb7NE5bOyAFWgNzKYaQ3n688jbfhTYBvJhTPt0z64VGDo1VOBF7wxujj4fWiKHpYy0fgNo++q59cK/3ArPxF2/5RV3HVxJn50rpEnYYIbWO58/5q8w24NGUMIVJL/aP8y7vjtwO/WhcPHFLCfIF9Xt83WyKhoAG/Dev7myK/vxn8APDGtV7Nxlx7wKGQBoWTRq3pwcSk89pV84OfQ+bWyUhLAMu30sOcMnBJmlmn78KMEV60Vsk0IkYbW7OIga3RpAFfnFA3TL7vqc9yeGhNosJLXotVtpEyCWNW32Y6LnOJ+f0vX1m5MGpdQALBqNaHhVaBJwO8XaDeRQiUVDcop chaewoon@gangchaeun-ui-MacBookAir.local"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA+XpFW8WRZcu3noIrPVidAyADg52sv/tjlV3OZ+zHHN chaewoon@spaceship"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIAZ6h3hhUEzCb2bq+qketwd9kMijMFfH+fVwo2nxRWV proxmox@pve-01"
    ];
  };
}
