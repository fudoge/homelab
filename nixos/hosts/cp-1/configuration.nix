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
    "/var/lib/rancher/k3s/storage/vaultwarden".d = {
      mode = "0700";
      user = "1030";
      group = "1030";
    };
    "/var/lib/rancher/k3s/storage/couchdb".d = {
      mode = "0770";
      user = "5984";
      group = "5984";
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
      "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVA/jiG3oQ1iai+NB0rAkARyG+pl/BgXZM1EN4dSzjHi0k0JQju0qePbaQqF/qZtkEwqj690KTjmats5pyZ1WZfIIwf0+QCTfZ01d5qg2U195GEUNwQ/Msuay5/zk4ux1UZkKbVieG2lUxlAp4tUShufot231OhBjSLBN7SwMz1ltrqS5hZAC+iNWgqqqQhuALlDOXATgn6uyCHSX92k+U9UTRur7h13VzNv5c9Y4evGyVVtprXzs+v7LwNmHz9vUBavigSRfwE1XqdR6JMW3WardrdxJaMm/RyUkBHjuJTZsdB4XpIhfj73ZugTfGPCHTENtnr++yldYLpYD+MXDWNUvhEf4NQFMKtBt9fh7xheS0hNM07taUojLUlFyTCmIAQSAgHD02GVr0hk7px+MxUgDefKJlqCtoD7QSHgNoTn6gerAnH0dHnpOHLC2qR5zShIbclrsgJeQkSSAd/R/stE+K0ZCZYsXO2COci3LuiErEC1FdlhrwJrwtMi4I6OL7pUA78vkOdOoVVH5nORfYKucavcOKGTTQElNp6dT4GZT2RfXUdLFa+SEHRkgqoyirFLy7AASdQ9I9BH5/59FhU3888lNXo5LE/99oa0nielwx2pBJss/81+6lH/mYhaxCG0y25kfARjA2uJCriFaJ+rbE+JbrCkCPwuJyL0BChAZqhpBudGTkTDcqp7RaDAtofXYfbg0XyXVNcfFIgQP+rFIMHlZYHo8e0GhfsNZ6k/9NcN5eP1dpkJzWXdTz52GksEDkSRC88cwcBqYHCgA2wPqZX1r2x3sPK0EDyKx0hmFC/Ou6qsy2z9667q8le0QBD/wzXl337UMStb+Eh3B1EIhnuKFut424RXwWnGx9Avq9+7HLk6RvB8FJHJXyw7dgqjV3Ho8aK1PgXdgG1IuV9cg3Ug165xDM/6XfR2TgPr9yS+dCnCuoKjSCmMRhZimCJlXaGb0uWth2tWMNmi1BCoLYvrUCuw5fI9+2G3LBibRbDDjbMDsDr2fWKyLUEEtKwK6Qy5yoEmfZXvAHyekmKLa7kgRzmZVs0xA/4dzOrlgXMwwHmkYg44JO0aivPB1eXnFz+jdZmL10+G+xWdV/gotOHk/NkfyFFIYZIUEmHCvjBAGfwhVDxaNHQdNpybz1c4TZJAAd5l403qxLPVwQExUvWfptBMFncn2o4WkIWBrgTtEdtnQMgpD3f63qqYGil0eEir3LJxI/9S7eyzVcwDpU+AEatXuHHwIxuFAZaq16L116CsVbVfKECSFOeEOHkhx65aCSYT2Q+a7fKcrc6JjP1FhUmHmyRLM0KkdH9VLgslvpxWn9CFzvKaFDtlGD+caeaXbuELjPrlr/gSXJYyLZGGTT+Pebg4xOP2wNENQi7SyUWNkscpZkM9KP3gWLRiUn/uAZdXQME1i+Jl5Mfgqf26dtliE/HxGPch07mj3qoK6IHr4qn+rJSR5wDzaROdfxqzg3mDXV6/1DZGU7WSt2k5Qk2g8HC8m6jGYW0twIQzsYzniGi3j6t8HG97g+2aSOY4ynMyp3fWMOxAZIExzCGhuZ0YjehbjKKVpDiGS84Ki01xjvqnFI9Sau9HIoU1hc0WKnmzVNCvepCgXK7DlYrN9W/iofOKZIkidQq+rVJSEUxrU91kzL0al9z978WhRdLeeXt7CgoQoJYLivXlOgvPvNSZafqeLnvUxf7lwmCH+TJuXdpcrHeizbiSU/qvCxEPK16x0Pxin7DaqGtTZWW6SoDII0urwUrtbI98OcXYCOgHiwd3jjsfaOyg4we kangchaewoon@gangchaeuns-Mac-mini.local"

      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII08LI9t910Yh1nhRlogHAdNUp8PvrXA5a+xXE6NMAfH chaewoon@gangchaeun-ui-MacBookAir.local"
      "ssh-mldsa44-ed25519@openssh.com AAAAH3NzaC1tbGRzYTQ0LWVkMjU1MTlAb3BlbnNzaC5jb20AAAVA4ww5vfwueCJKvthuiE706QmyT72ubiDT2/z2B35bVqgPwD8d7KkJzRduxBEJaNysPZmP/M52TV7SlTbqB3YnK9eI42qwImjx6QVy9n0dFQxr80btH9udC5oY9/ZdS6ZIX2KBk6n5JEx7BVaE95U0CnVopB6yWnxHEgmLaPv5a9AbzzF7Bk35+K3EgovaH2TSWmPW5sXiWJOnJkrhMWeHKvqh258p1YMURjcRbSMsn3//k9aPsKQkh223/yxZ7O3Q6LljLGQLOHBJtV8L/8Jutzz2bPAh+aBtQFjt/wiGr0ecpUcVQO+88TkNoMTkXfGAOSGIvJMZbIIbyhNFA0rQxmrRPrMnULkFblU+esi7HUp6z9Hr9oAAvR8d0o7KkgHi6S+VPHDSytuD9UC8LawpDBnXLODF1XhNXIyx6gDQEAJkxCuu4I8qDXQjSheHmFZPbYDoDeLq7GzI/LI0ciqekSnwqA1u9LANUQenG+DV2bVDkhNk2DOHDBfvqQgTDZGu5QoTj4PawObMEViwe+LbV2mqJvhQL9kn+Ih0jvqnFaQUEb4Ym0HJaPYUT3iN6iQYKE+tHrxEuhdLkZ45pfvRNlpRliVCotpC2HoPHHyvptedWpfwk4pU2hWGwyaBH784DhCWYt8V6uDNV6FnaZKsIc6hWn1cz+6qP0/dZH5nsUUxpAznEBkR06f+oV9UGLnshoc7aZwAP/HFJEbH0QQ3Li6MkjiyWOdp/tHumXcme/HahKnArL6xQCdpnKytJA4XCH6hegroJg4dWGLPQRf62a7nSRSqliKN62H5OnydigtNC5Pi89tPdiAhNdlXiB63VlZp1N3vxZToDNNSjfE2gleJ+PN5wWUGPG+t6sSyr7YhRiE4Fg7XCd+6pl3gNv4iv1H9jInZOK05esjDWOVOpDWfVjtNOK5srlJJwJu/fDlgfEDrrTRyHvs5ZKsPRjwGWnSBfA+MJkTOa2UZJ8QowAC+LoM9j/7pGYKoiWCkzFT5+dcf1zziR2vHOY7PXefN+Gkf/I7eOYkLniicfrIubMtdiCgscx0vQ0+KOUFzkqDXGU5MkJsHc6+z73YVQ8SQxpyui+WOI2sUT3tvHX+SbwGAF+wd+8fetMC3oMi950z7QN5me4cJpg7X6mkJxWDad50xZzyhv36H2iSb6E8lr/rhm791fYzzEcQXjimxtflOCRgYyQNGpguwN/hFXzNVkqg1Rv25lX4IGAikiEpS6AtO6Qr867Wolf4wIOx+24Ft8FmsMNs7n06N1S3gt3yD39GGZ54PgRAIuKfuyf8ebpUdTI86OpvA2o7W6Sw8cw4f686Fne98FrznMHAhwvZjgBVH6QU81YjYIbJ9YaI64xzDaom8CRjLjCMGmHQxq5RYaryOx07HQmtxt20MX+Bf9eC2+L/Ovrvy8lfDwnnVv10qCN43dthzhKMeNU6CfoCPb7NE5bOyAFWgNzKYaQ3n688jbfhTYBvJhTPt0z64VGDo1VOBF7wxujj4fWiKHpYy0fgNo++q59cK/3ArPxF2/5RV3HVxJn50rpEnYYIbWO58/5q8w24NGUMIVJL/aP8y7vjtwO/WhcPHFLCfIF9Xt83WyKhoAG/Dev7myK/vxn8APDGtV7Nxlx7wKGQBoWTRq3pwcSk89pV84OfQ+bWyUhLAMu30sOcMnBJmlmn78KMEV60Vsk0IkYbW7OIga3RpAFfnFA3TL7vqc9yeGhNosJLXotVtpEyCWNW32Y6LnOJ+f0vX1m5MGpdQALBqNaHhVaBJwO8XaDeRQiUVDcop chaewoon@gangchaeun-ui-MacBookAir.local"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA+XpFW8WRZcu3noIrPVidAyADg52sv/tjlV3OZ+zHHN chaewoon@spaceship"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIAZ6h3hhUEzCb2bq+qketwd9kMijMFfH+fVwo2nxRWV proxmox@pve-01"
    ];
  };
}
