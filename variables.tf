###############################################################################
# Variables — Proxmox Talos VM
###############################################################################

# --- Proxmox connection ------------------------------------------------------

variable "pve_api_url" {
  description = "Proxmox VE API endpoint, e.g. https://pve01.example.com:8006/"
  type        = string
}

variable "pve_token_id" {
  description = "Proxmox API token ID, e.g. root@pam!terraform"
  type        = string
}

variable "pve_token_secret" {
  description = "Proxmox API token secret (UUID)."
  type        = string
  sensitive   = true
}

variable "pve_node" {
  description = "Name of the Proxmox node on which to create the VM."
  type        = string
  default     = "pve-nzxt"
}

variable "pve_tls_insecure" {
  description = "Skip TLS verification against the Proxmox API (homelabs often use self-signed certs)."
  type        = bool
  default     = true
}

variable "pve_ssh_username" {
  description = "SSH username the Proxmox provider uses for snippet uploads and host-side operations."
  type        = string
  default     = "root"
}

# --- VM identity -------------------------------------------------------------

variable "vm_type" {
  description = "Recipe: talos, linux, win11 or custom. VM name becomes <vm_type>-<workload_name>."
  type        = string
}

variable "workload_name" {
  description = "Workload name used in the VM name."
  type        = string
}

variable "iso_file_name" {
  description = "File name of the ISO already uploaded to iso_datastore_id."
  type        = string
}

variable "custom_recipe" {
  description = "Full recipe, required when vm_type = \"custom\" (all fields). See pve-vm/variables-vm.tf."
  type = object({
    os_type        = string, bios = string, machine = string
    efi            = bool, secure_boot = bool, tpm = bool, cloud_init = bool, agent = bool
    disk_interface = string, scsi_hardware = string, nic_model = string
    cpu            = number, memory = number, disk_size = number
  })
  default = null
}

variable "vmid" {
  description = "Optional fixed VMID. Null = stable random ID in 1000-7999."
  type        = number
  default     = null
}

variable "vm_description" {
  description = "Human-readable VM description."
  type        = string
  default     = "Managed by Terraform"
}

variable "tags" {
  description = "Tags applied to the VM (vm_type is added automatically)."
  type        = list(string)
  default     = ["terraform"]
}

# --- VM sizing (null = recipe default) ---------------------------------------

variable "cpu" {
  type    = number
  default = null
}

variable "memory" {
  description = "Memory in MiB."
  type        = number
  default     = null
}

variable "disk_size" {
  description = "Boot disk size in GiB."
  type        = number
  default     = null
}

variable "cpu_type" {
  description = "QEMU CPU type."
  type        = string
  default     = "host"
}

# --- Storage -----------------------------------------------------------------

variable "vm_datastore_id" {
  type    = string
  default = "local-lvm"
}

variable "cloudinit_datastore_id" {
  type    = string
  default = "local-lvm"
}

variable "iso_datastore_id" {
  description = "Datastore holding the ISO (must support 'iso' content)."
  type        = string
  default     = "local"
}

# --- Networking --------------------------------------------------------------

variable "network_bridge" {
  description = "Proxmox bridge interface the VM NIC attaches to."
  type        = string
  default     = "vmbr0"
}

variable "vlan_id" {
  description = "Optional VLAN tag for the VM NIC. Set to null to disable tagging."
  type        = number
  default     = null
}

variable "ip_address" {
  description = "Static IPv4 address (cloud_init recipes such as talos). Null = DHCP."
  type        = string
  default     = null
}

variable "network_prefix" {
  description = "Network prefix length (e.g. 24 for /24)."
  type        = number
  default     = 24
}

variable "gateway" {
  description = "Default gateway (needed with ip_address)."
  type        = string
  default     = null
}

variable "dns_servers" {
  description = "DNS servers for the VM."
  type        = list(string)
  default     = ["1.1.1.1", "8.8.8.8"]
}
