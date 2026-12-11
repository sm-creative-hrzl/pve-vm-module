###############################################################################
# Outputs
###############################################################################

output "vmid" {
  description = "Proxmox VMID of the created VM."
  value       = module.vm.vmid
}

output "name" {
  description = "VM name."
  value       = module.vm.name
}

output "ip_address" {
  description = "Configured static IP address."
  value       = module.vm.ip_address
}

output "mac_address" {
  description = "MAC address of the primary NIC."
  value       = module.vm.mac_address
}
