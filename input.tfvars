###############################################################################
# Default Talos configuration (recipe "talos": OVMF/q35, 2 vCPU, 2 GiB, 32 GiB)
###############################################################################

# --- VM ----------------------------------------------------------------------
vm_type       = "talos" # VM name -> talos-test-01
workload_name = "test-01"
iso_file_name = "talos-v1.14.7-nocloud-amd64.iso" # must already exist on the node

# Networking: DHCP on vmbr0 by default. Find the IP via the MAC (output mac_address)
# or your DHCP server leases.

###############################################################################
# Optional overrides (defaults come from the recipe)
###############################################################################
# pve_node         = "pve-nzxt"
# vmid             = 2000        # default: random 1000-7999
# network_bridge   = "vmbr0"
# vlan_id          = null
# Static IP instead of DHCP (cloud-init recipes such as talos):
# ip_address       = "10.10.20.20"
# network_prefix   = 24
# gateway          = "10.10.20.1"
# dns_servers      = ["10.10.20.1", "1.1.1.1"]
# cpu              = 2
# memory           = 2048
# disk_size        = 32
# iso_datastore_id = "local"
# vm_datastore_id  = "local-lvm"
