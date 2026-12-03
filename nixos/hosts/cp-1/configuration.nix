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
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAGi2VfGl902yyamwkD2DEEeNe9PuB698JEZfW63973d28V2nnsXkMrpMfvzEia2E7vKaWbuXIieCStXSuoiJswOuCpk6Zzsi2nWIbcJ5Hv7Y5JgWyAK4ZTAH07LfJXfn73ywkE6AVnM2HC7AZzoaY85HZ+1dSW/rw9hAGk5pSaICC02oX152sHf16EyrV+/sjy9C7LLlsK+shbtv/dwPnbptFxvI2daZPFVHdbfymMFP3LQkdIpgKFOR7AIuB+AxozFu0lMJ/sV91AfT5NQ+aXfBRLyg9eB2AjVXu09eEzm26Ucz5+x9PpNQs5GZZOrwKeSmmcfwJp9SN6h6aziUJtmmvqlxxQOJllc0Yb3NiLXG4LqgWotN/LSvHwX4d5M/SPz2gSNo+sz3HI8ZNTTWJBf9cdncvjhrdgvujSWZKg0PmC32LJZqOZqRwsnXmtpZVgi6oHUOhC6GpeG1Khqlwy5zUsjES13zazNKR6to2bQYp+Qbf2PfcbeEJbubikaSw7jS7oiEKZ3f84uwjMOdK1tMqYAw4d7DObv7uIuhQQidkDfozOPt7Mi324qybZlpS4EsKQS8XxyMCdqQFeAVzw9gJ/UJibU4vW+mxusQCU0Gl3qBTjgZNVp6bGzXfh88xTbeDpgdW5vTQWMPv4mxNqigqcMekm/EMAcfayGIVwMJXV4ptZGpL9vZBkua73ZRnREqnApRd0pVSThr3Sfuqa5gZaRxAcC+6Qhb2yDCJahLIaM40M+LLwH1VaWF3LMrtAyIpWHErzXCcwmYRa94Gd+pMGFrhG3dOVhMxd9+ZgRKCv5Nz0EyQX15bD/UbYptqTpHTD1S6gDOvp1FjeBNb4OXspHMFGvrAp7+J9BT3djTOqHBdvnlG5BFKeknzQNi4uTW8HtixU3kcxA7mX0qQ0uIpbLQoX9WjXs3UXKNmYfvrQqZskTCG8SYE+ST5DzhpBSxZk7WP8r5dFWe7DckI1bgYbjY3WsOD5oGxqrIzkTehWz6vLHNCiI+j3jb4xmFAJlyyC9kc6te35ZslaNEBAz8YgcddYm5DSL1mWj4ufQFWM+d120jo7ufHlGLyH4kuLW43SwtaW/hjD/i5+s4wzCRXf+5/ySU4ny4tFtQHpsT3CEPRpQKfxt1kqp7SF/jwVnNaXfZxVry5NIzAoovRfxSAgLni/u+hCJHsl4mo3dYA1tZ4aXJX6wES/4ghp2AJmQkF17CW+NeV346BqS26YRzc7DFvnSkT4os+VmSJVV38oj1CiTDmNjn9Da01frWNYh2di+ICy+w3BU34sJB1f2IrNil3wPYds5otXgJFH3DBKY1VPjKkNTwzmbu8r9JJ1viAhnNXI10sN9LSaMCD1fq8+bxBXM6mz0wCMgG8UgaWWQTpX0tezmRvqhP3/qz68j/Vl4DKNveit3HkCFnG2trnr8sLY6Gqn/mtARO63SGXAHmEhpdMBlwyXwZToHTg56KUnWGmFdK+cMjmLpdeQys239qOntcREbt5RMgkkSDJhJ/BuAhG5MaAhQ57uyzehU51QS1XKCB2u1b8EqrYDXIvAIwAlbxeKdikY9Wt7Zr0UqbCqOHGBsPDGC95G2bOgVe2JOMLvEbhneZG8uBls3Fd6wll+vfoTFgkBVkcJZJP1yXuDVOuveN5IWi1WzTD1cUkKrknQL6ILPCcmEUIOeYl8McaS3nYzcV+o4vEOs0Y20P1qOTwbPEWP+4NDFuoCYSt/nNrQht9NIS8Pt1o8teXP+nenMhjKL2CGTKQMY/TrJGlhAAi/PGhOAgPMes9 chaewoon@spaceship"

      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII08LI9t910Yh1nhRlogHAdNUp8PvrXA5a+xXE6NMAfH chaewoon@gangchaeun-ui-MacBookAir.local"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA+XpFW8WRZcu3noIrPVidAyADg52sv/tjlV3OZ+zHHN chaewoon@spaceship"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIAZ6h3hhUEzCb2bq+qketwd9kMijMFfH+fVwo2nxRWV proxmox@pve-01"
    ];
  };
}
