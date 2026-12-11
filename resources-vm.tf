###############################################################################
# Proxmox VM — recipe-driven (talos | linux | win11 | custom)
# The ISO must already be uploaded to the node's ISO datastore.
###############################################################################

module "vm" {
  source = "./pve-vm"

  vm_type       = var.vm_type
  custom_recipe = var.custom_recipe
  iso_file_name = var.iso_file_name

  pve_node      = var.pve_node
  workload_name = var.workload_name
  vmid          = var.vmid
  description   = var.vm_description
  tags          = var.tags

  iso_datastore_id = var.iso_datastore_id

  cpu       = var.cpu
  memory    = var.memory
  disk_size = var.disk_size
  cpu_type  = var.cpu_type

  datastore_id           = var.vm_datastore_id
  cloudinit_datastore_id = var.cloudinit_datastore_id

  network_bridge = var.network_bridge
  vlan_id        = var.vlan_id
  ip_address     = var.ip_address
  network_prefix = var.network_prefix
  gateway        = var.gateway
  dns_servers    = var.dns_servers
}
