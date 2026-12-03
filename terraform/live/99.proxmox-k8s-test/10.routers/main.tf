locals {
  cloud_init_templates_dir = "${path.module}/../../50.proxmox-global/99.cloud-init"

  ssh_keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII08LI9t910Yh1nhRlogHAdNUp8PvrXA5a+xXE6NMAfH chaewoon@gangchaeun-ui-MacBookAir.local",
    "ssh-mldsa44-ed25519@openssh.com AAAAH3NzaC1tbGRzYTQ0LWVkMjU1MTlAb3BlbnNzaC5jb20AAAVA4ww5vfwueCJKvthuiE706QmyT72ubiDT2/z2B35bVqgPwD8d7KkJzRduxBEJaNysPZmP/M52TV7SlTbqB3YnK9eI42qwImjx6QVy9n0dFQxr80btH9udC5oY9/ZdS6ZIX2KBk6n5JEx7BVaE95U0CnVopB6yWnxHEgmLaPv5a9AbzzF7Bk35+K3EgovaH2TSWmPW5sXiWJOnJkrhMWeHKvqh258p1YMURjcRbSMsn3//k9aPsKQkh223/yxZ7O3Q6LljLGQLOHBJtV8L/8Jutzz2bPAh+aBtQFjt/wiGr0ecpUcVQO+88TkNoMTkXfGAOSGIvJMZbIIbyhNFA0rQxmrRPrMnULkFblU+esi7HUp6z9Hr9oAAvR8d0o7KkgHi6S+VPHDSytuD9UC8LawpDBnXLODF1XhNXIyx6gDQEAJkxCuu4I8qDXQjSheHmFZPbYDoDeLq7GzI/LI0ciqekSnwqA1u9LANUQenG+DV2bVDkhNk2DOHDBfvqQgTDZGu5QoTj4PawObMEViwe+LbV2mqJvhQL9kn+Ih0jvqnFaQUEb4Ym0HJaPYUT3iN6iQYKE+tHrxEuhdLkZ45pfvRNlpRliVCotpC2HoPHHyvptedWpfwk4pU2hWGwyaBH784DhCWYt8V6uDNV6FnaZKsIc6hWn1cz+6qP0/dZH5nsUUxpAznEBkR06f+oV9UGLnshoc7aZwAP/HFJEbH0QQ3Li6MkjiyWOdp/tHumXcme/HahKnArL6xQCdpnKytJA4XCH6hegroJg4dWGLPQRf62a7nSRSqliKN62H5OnydigtNC5Pi89tPdiAhNdlXiB63VlZp1N3vxZToDNNSjfE2gleJ+PN5wWUGPG+t6sSyr7YhRiE4Fg7XCd+6pl3gNv4iv1H9jInZOK05esjDWOVOpDWfVjtNOK5srlJJwJu/fDlgfEDrrTRyHvs5ZKsPRjwGWnSBfA+MJkTOa2UZJ8QowAC+LoM9j/7pGYKoiWCkzFT5+dcf1zziR2vHOY7PXefN+Gkf/I7eOYkLniicfrIubMtdiCgscx0vQ0+KOUFzkqDXGU5MkJsHc6+z73YVQ8SQxpyui+WOI2sUT3tvHX+SbwGAF+wd+8fetMC3oMi950z7QN5me4cJpg7X6mkJxWDad50xZzyhv36H2iSb6E8lr/rhm791fYzzEcQXjimxtflOCRgYyQNGpguwN/hFXzNVkqg1Rv25lX4IGAikiEpS6AtO6Qr867Wolf4wIOx+24Ft8FmsMNs7n06N1S3gt3yD39GGZ54PgRAIuKfuyf8ebpUdTI86OpvA2o7W6Sw8cw4f686Fne98FrznMHAhwvZjgBVH6QU81YjYIbJ9YaI64xzDaom8CRjLjCMGmHQxq5RYaryOx07HQmtxt20MX+Bf9eC2+L/Ovrvy8lfDwnnVv10qCN43dthzhKMeNU6CfoCPb7NE5bOyAFWgNzKYaQ3n688jbfhTYBvJhTPt0z64VGDo1VOBF7wxujj4fWiKHpYy0fgNo++q59cK/3ArPxF2/5RV3HVxJn50rpEnYYIbWO58/5q8w24NGUMIVJL/aP8y7vjtwO/WhcPHFLCfIF9Xt83WyKhoAG/Dev7myK/vxn8APDGtV7Nxlx7wKGQBoWTRq3pwcSk89pV84OfQ+bWyUhLAMu30sOcMnBJmlmn78KMEV60Vsk0IkYbW7OIga3RpAFfnFA3TL7vqc9yeGhNosJLXotVtpEyCWNW32Y6LnOJ+f0vX1m5MGpdQALBqNaHhVaBJwO8XaDeRQiUVDcop chaewoon@gangchaeun-ui-MacBookAir.local",
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA+XpFW8WRZcu3noIrPVidAyADg52sv/tjlV3OZ+zHHN chaewoon@spaceship"
  ]

  vm_name  = "frr-router"
  username = "ubuntu"
}

data "terraform_remote_state" "templates" {
  backend = "s3"
  config = {
    bucket = var.state_bucket_name
    key    = "proxmox/global/templates/terraform.tfstate"
    region = var.region
  }
}

module "frrouter" {
  source       = "../../../modules/proxmox_vm"
  node_name    = "pve-01"
  vm_name      = local.vm_name
  vm_id        = 200
  template_id  = data.terraform_remote_state.templates.outputs.ubuntu_template_id["ubuntu_26_04"]
  cpu_cores    = 2
  memory       = 2048
  datastore_id = "local"
  disk_size    = 20
  extra_disks  = []
  nameservers  = ["192.168.0.1", "1.1.1.1", "8.8.8.8"]
  networks = [
    { bridge = "vmbr0", ip = "192.168.0.8/24", gw = "192.168.0.1" },
    { bridge = "vmbr1", ip = "192.168.10.1/24", gw = "" }
  ]
  cloud_init_data = templatefile("${local.cloud_init_templates_dir}/frr-cloud-config.yaml", {
    hostname = local.vm_name
    username = local.username
    ssh_keys = local.ssh_keys
  })
}
