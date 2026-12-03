locals {
  node_name          = "pve-01"
  local_datastore_id = "local"

  ssh_keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAII08LI9t910Yh1nhRlogHAdNUp8PvrXA5a+xXE6NMAfH chaewoon@gangchaeun-ui-MacBookAir.local",
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIA+XpFW8WRZcu3noIrPVidAyADg52sv/tjlV3OZ+zHHN chaewoon@spaceship"
  ]

  nixos_template_id_26_05 = data.terraform_remote_state.templates.outputs.nixos_template_id
}

data "terraform_remote_state" "templates" {
  backend = "s3"
  config = {
    bucket = var.state_bucket_name
    key    = "proxmox/global/templates/terraform.tfstate"
    region = var.region
  }
}

module "couchdb" {
  source       = "../../modules/proxmox_lxc_container"
  node_name    = local.node_name
  description  = "CouchDB LXC"
  datastore_id = local.local_datastore_id
  protection   = false

  vm_id             = 500
  network_interface = "vmbr0"
  disk_size         = 32
  hostname          = "couchdb"

  template_file_id = "local:vztmpl/debian-13-standard_13.1-2_amd64.tar.zst"
  os_type          = "debian"
  ssh_keys         = local.ssh_keys

  tags = ["debian", "couchdb", "obsidian"]
}

module "k8s" {
  source = "../../modules/proxmox_vm"

  node_name    = local.node_name
  datastore_id = local.local_datastore_id

  vm_id       = 501
  template_id = local.nixos_template_id_26_05
  vm_name     = "home-cp-1"


  cpu_cores = 4
  memory    = 8192

  networks    = []
  nameservers = []

  disk_size = 64
  extra_disks = [
    { interface = "virtio1", size = 128 },
    { interface = "virtio2", size = 256 }
  ]

  cloud_init_data = ""
}
