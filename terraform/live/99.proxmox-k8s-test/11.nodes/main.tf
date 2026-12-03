data "terraform_remote_state" "templates" {
  backend = "s3"
  config = {
    bucket = var.state_bucket_name
    key    = "proxmox/global/templates/terraform.tfstate"
    region = var.region
  }
}

data "terraform_remote_state" "frr" {
  backend = "s3"
  config = {
    bucket = var.state_bucket_name
    key    = "proxmox/k8s-test/routers/terraform.tfstate"
    region = var.region
  }
}

locals {
  cloud_init_templates_dir = "${path.module}/../../50.proxmox-global/99.cloud-init"

  ssh_keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII08LI9t910Yh1nhRlogHAdNUp8PvrXA5a+xXE6NMAfH chaewoon@gangchaeun-ui-MacBookAir.local",
    "ssh-mldsa44-ed25519@openssh.com AAAAH3NzaC1tbGRzYTQ0LWVkMjU1MTlAb3BlbnNzaC5jb20AAAVA4ww5vfwueCJKvthuiE706QmyT72ubiDT2/z2B35bVqgPwD8d7KkJzRduxBEJaNysPZmP/M52TV7SlTbqB3YnK9eI42qwImjx6QVy9n0dFQxr80btH9udC5oY9/ZdS6ZIX2KBk6n5JEx7BVaE95U0CnVopB6yWnxHEgmLaPv5a9AbzzF7Bk35+K3EgovaH2TSWmPW5sXiWJOnJkrhMWeHKvqh258p1YMURjcRbSMsn3//k9aPsKQkh223/yxZ7O3Q6LljLGQLOHBJtV8L/8Jutzz2bPAh+aBtQFjt/wiGr0ecpUcVQO+88TkNoMTkXfGAOSGIvJMZbIIbyhNFA0rQxmrRPrMnULkFblU+esi7HUp6z9Hr9oAAvR8d0o7KkgHi6S+VPHDSytuD9UC8LawpDBnXLODF1XhNXIyx6gDQEAJkxCuu4I8qDXQjSheHmFZPbYDoDeLq7GzI/LI0ciqekSnwqA1u9LANUQenG+DV2bVDkhNk2DOHDBfvqQgTDZGu5QoTj4PawObMEViwe+LbV2mqJvhQL9kn+Ih0jvqnFaQUEb4Ym0HJaPYUT3iN6iQYKE+tHrxEuhdLkZ45pfvRNlpRliVCotpC2HoPHHyvptedWpfwk4pU2hWGwyaBH784DhCWYt8V6uDNV6FnaZKsIc6hWn1cz+6qP0/dZH5nsUUxpAznEBkR06f+oV9UGLnshoc7aZwAP/HFJEbH0QQ3Li6MkjiyWOdp/tHumXcme/HahKnArL6xQCdpnKytJA4XCH6hegroJg4dWGLPQRf62a7nSRSqliKN62H5OnydigtNC5Pi89tPdiAhNdlXiB63VlZp1N3vxZToDNNSjfE2gleJ+PN5wWUGPG+t6sSyr7YhRiE4Fg7XCd+6pl3gNv4iv1H9jInZOK05esjDWOVOpDWfVjtNOK5srlJJwJu/fDlgfEDrrTRyHvs5ZKsPRjwGWnSBfA+MJkTOa2UZJ8QowAC+LoM9j/7pGYKoiWCkzFT5+dcf1zziR2vHOY7PXefN+Gkf/I7eOYkLniicfrIubMtdiCgscx0vQ0+KOUFzkqDXGU5MkJsHc6+z73YVQ8SQxpyui+WOI2sUT3tvHX+SbwGAF+wd+8fetMC3oMi950z7QN5me4cJpg7X6mkJxWDad50xZzyhv36H2iSb6E8lr/rhm791fYzzEcQXjimxtflOCRgYyQNGpguwN/hFXzNVkqg1Rv25lX4IGAikiEpS6AtO6Qr867Wolf4wIOx+24Ft8FmsMNs7n06N1S3gt3yD39GGZ54PgRAIuKfuyf8ebpUdTI86OpvA2o7W6Sw8cw4f686Fne98FrznMHAhwvZjgBVH6QU81YjYIbJ9YaI64xzDaom8CRjLjCMGmHQxq5RYaryOx07HQmtxt20MX+Bf9eC2+L/Ovrvy8lfDwnnVv10qCN43dthzhKMeNU6CfoCPb7NE5bOyAFWgNzKYaQ3n688jbfhTYBvJhTPt0z64VGDo1VOBF7wxujj4fWiKHpYy0fgNo++q59cK/3ArPxF2/5RV3HVxJn50rpEnYYIbWO58/5q8w24NGUMIVJL/aP8y7vjtwO/WhcPHFLCfIF9Xt83WyKhoAG/Dev7myK/vxn8APDGtV7Nxlx7wKGQBoWTRq3pwcSk89pV84OfQ+bWyUhLAMu30sOcMnBJmlmn78KMEV60Vsk0IkYbW7OIga3RpAFfnFA3TL7vqc9yeGhNosJLXotVtpEyCWNW32Y6LnOJ+f0vX1m5MGpdQALBqNaHhVaBJwO8XaDeRQiUVDcop chaewoon@gangchaeun-ui-MacBookAir.local",
    "ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVA/jiG3oQ1iai+NB0rAkARyG+pl/BgXZM1EN4dSzjHi0k0JQju0qePbaQqF/qZtkEwqj690KTjmats5pyZ1WZfIIwf0+QCTfZ01d5qg2U195GEUNwQ/Msuay5/zk4ux1UZkKbVieG2lUxlAp4tUShufot231OhBjSLBN7SwMz1ltrqS5hZAC+iNWgqqqQhuALlDOXATgn6uyCHSX92k+U9UTRur7h13VzNv5c9Y4evGyVVtprXzs+v7LwNmHz9vUBavigSRfwE1XqdR6JMW3WardrdxJaMm/RyUkBHjuJTZsdB4XpIhfj73ZugTfGPCHTENtnr++yldYLpYD+MXDWNUvhEf4NQFMKtBt9fh7xheS0hNM07taUojLUlFyTCmIAQSAgHD02GVr0hk7px+MxUgDefKJlqCtoD7QSHgNoTn6gerAnH0dHnpOHLC2qR5zShIbclrsgJeQkSSAd/R/stE+K0ZCZYsXO2COci3LuiErEC1FdlhrwJrwtMi4I6OL7pUA78vkOdOoVVH5nORfYKucavcOKGTTQElNp6dT4GZT2RfXUdLFa+SEHRkgqoyirFLy7AASdQ9I9BH5/59FhU3888lNXo5LE/99oa0nielwx2pBJss/81+6lH/mYhaxCG0y25kfARjA2uJCriFaJ+rbE+JbrCkCPwuJyL0BChAZqhpBudGTkTDcqp7RaDAtofXYfbg0XyXVNcfFIgQP+rFIMHlZYHo8e0GhfsNZ6k/9NcN5eP1dpkJzWXdTz52GksEDkSRC88cwcBqYHCgA2wPqZX1r2x3sPK0EDyKx0hmFC/Ou6qsy2z9667q8le0QBD/wzXl337UMStb+Eh3B1EIhnuKFut424RXwWnGx9Avq9+7HLk6RvB8FJHJXyw7dgqjV3Ho8aK1PgXdgG1IuV9cg3Ug165xDM/6XfR2TgPr9yS+dCnCuoKjSCmMRhZimCJlXaGb0uWth2tWMNmi1BCoLYvrUCuw5fI9+2G3LBibRbDDjbMDsDr2fWKyLUEEtKwK6Qy5yoEmfZXvAHyekmKLa7kgRzmZVs0xA/4dzOrlgXMwwHmkYg44JO0aivPB1eXnFz+jdZmL10+G+xWdV/gotOHk/NkfyFFIYZIUEmHCvjBAGfwhVDxaNHQdNpybz1c4TZJAAd5l403qxLPVwQExUvWfptBMFncn2o4WkIWBrgTtEdtnQMgpD3f63qqYGil0eEir3LJxI/9S7eyzVcwDpU+AEatXuHHwIxuFAZaq16L116CsVbVfKECSFOeEOHkhx65aCSYT2Q+a7fKcrc6JjP1FhUmHmyRLM0KkdH9VLgslvpxWn9CFzvKaFDtlGD+caeaXbuELjPrlr/gSXJYyLZGGTT+Pebg4xOP2wNENQi7SyUWNkscpZkM9KP3gWLRiUn/uAZdXQME1i+Jl5Mfgqf26dtliE/HxGPch07mj3qoK6IHr4qn+rJSR5wDzaROdfxqzg3mDXV6/1DZGU7WSt2k5Qk2g8HC8m6jGYW0twIQzsYzniGi3j6t8HG97g+2aSOY4ynMyp3fWMOxAZIExzCGhuZ0YjehbjKKVpDiGS84Ki01xjvqnFI9Sau9HIoU1hc0WKnmzVNCvepCgXK7DlYrN9W/iofOKZIkidQq+rVJSEUxrU91kzL0al9z978WhRdLeeXt7CgoQoJYLivXlOgvPvNSZafqeLnvUxf7lwmCH+TJuXdpcrHeizbiSU/qvCxEPK16x0Pxin7DaqGtTZWW6SoDII0urwUrtbI98OcXYCOgHiwd3jjsfaOyg4we kangchaewoon@gangchaeuns-Mac-mini.local",
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA+XpFW8WRZcu3noIrPVidAyADg52sv/tjlV3OZ+zHHN chaewoon@spaceship"
  ]

  ubuntu_template_id_26_04 = data.terraform_remote_state.templates.outputs.ubuntu_template_id["ubuntu_26_04"]
  frroute_ip               = data.terraform_remote_state.frr.outputs.frr_ip[1]

  k8s_nodes = {
    "cp-1" : {
      vm_name     = "cp-1"
      vm_id       = 1010,
      cpu_cores   = 2
      memory      = 4096
      disk_size   = 100
      extra_disks = []
      networks = [
        { bridge = "vmbr1", ip = "192.168.10.10/24", gw = local.frroute_ip }
      ]
    }
    "worker-1" : {
      vm_name     = "worker-1"
      vm_id       = 1100,
      cpu_cores   = 4
      memory      = 8192
      disk_size   = 100
      extra_disks = []
      networks = [
        { bridge = "vmbr1", ip = "192.168.10.100/24", gw = local.frroute_ip }
      ]
    }
    "worker-2" : {
      vm_name     = "worker-2"
      vm_id       = 1101,
      cpu_cores   = 4
      memory      = 8192
      disk_size   = 100
      extra_disks = []
      networks = [
        { bridge = "vmbr1", ip = "192.168.10.101/24", gw = local.frroute_ip }
      ]
    }
  }
}

module "k8s-node" {
  source       = "../../../modules/proxmox_vm"
  node_name    = "pve-01"
  for_each     = local.k8s_nodes
  vm_name      = each.value.vm_name
  vm_id        = each.value.vm_id
  template_id  = local.ubuntu_template_id_26_04
  cpu_cores    = each.value.cpu_cores
  memory       = each.value.memory
  disk_size    = each.value.disk_size
  extra_disks  = each.value.extra_disks
  datastore_id = "local"
  nameservers  = ["192.168.0.1", "1.1.1.1", "8.8.8.8"]
  networks     = each.value.networks
  cloud_init_data = templatefile("${local.cloud_init_templates_dir}/general_vm_config.yaml", {
    hostname = each.value.vm_name
    username = "ubuntu"
    ssh_keys = local.ssh_keys
  })
}
