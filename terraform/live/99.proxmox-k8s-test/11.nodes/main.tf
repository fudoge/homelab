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
