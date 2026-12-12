variable "vm_type" {
  description = "Recipe: talos, linux, win11 or custom (then custom_recipe is required)."
  type        = string
  validation {
    condition     = contains(concat(keys(local.recipes), ["custom"]), var.vm_type)
    error_message = "vm_type must be one of: ${join(", ", concat(keys(local.recipes), ["custom"]))}."
  }
  validation {
    condition     = var.vm_type != "custom" || var.custom_recipe != null
    error_message = "custom_recipe must be set when vm_type = \"custom\"."
  }
}

variable "custom_recipe" {
  description = "Full recipe used when vm_type = \"custom\". Every field is required; see locals.tf for examples."
  type = object({
    os_type        = string # l26, win11, ...
    bios           = string # seabios | ovmf
    machine        = string # pc | q35
    efi            = bool   # add efi_disk (needed for ovmf)
    secure_boot    = bool   # pre-enrolled secure boot keys
    tpm            = bool   # TPM 2.0 state disk
    cloud_init     = bool   # attach cloud-init drive
    agent          = bool   # qemu-guest-agent enabled
    disk_interface = string # scsi0, sata0, virtio0, ...
    scsi_hardware  = string
    nic_model      = string # virtio, e1000e, ...
    cpu            = number
    memory         = number
    disk_size      = number
  })
  default = null
}

variable "iso_file_name" {
  description = "File name of the ISO already uploaded to iso_datastore_id on the node."
  type        = string
}

variable "iso_datastore_id" {
  description = "Proxmox datastore holding the ISO. Must support 'iso' content (e.g. local)."
  type        = string
  default     = "local"
}

variable "pve_node" {
  description = "Proxmox node to create the VM on."
  type        = string
  default     = "pve-nzxt"
}

variable "workload_name" {
  description = "Workload name. The VM is named <vm_type>-<workload_name>."
  type        = string
}

variable "vmid" {
  description = "Optional fixed VMID. When null a stable random ID in 1000-7999 is used."
  type        = number
  default     = null
}

variable "smbios_uuid" {
  description = "Optional fixed SMBIOS UUID (e.g. so Omni can pre-register the machine). null = Proxmox generates one."
  type        = string
  default     = null
}

variable "description" {
  description = "Human-readable VM description."
  type        = string
  default     = "Managed by Terraform"
}

variable "tags" {
  description = "Tags applied to the VM (vm_type is added automatically)."
  type        = list(string)
  default     = []
}

# Sizing: null = use the recipe default.
variable "cpu" {
  description = "vCPU cores (null = recipe default)."
  type        = number
  default     = null
}

variable "memory" {
  description = "Memory in MiB (null = recipe default)."
  type        = number
  default     = null
}

variable "disk_size" {
  description = "Boot disk size in GiB (null = recipe default)."
  type        = number
  default     = null
}

variable "cpu_type" {
  description = "QEMU CPU type. 'host' gives best performance; use a stable model for live migration."
  type        = string
  default     = "host"
}

variable "datastore_id" {
  description = "Datastore for the boot disk and EFI/TPM disks."
  type        = string
}

variable "cloudinit_datastore_id" {
  description = "Datastore for the cloud-init drive (only used when the recipe has cloud_init)."
  type        = string
}

variable "network_bridge" {
  description = "Bridge the NIC attaches to."
  type        = string
  default     = "vmbr0"
}

variable "vlan_id" {
  description = "Optional VLAN tag."
  type        = number
  default     = null
}

# Static IP only applies to recipes with cloud_init. ip_address = null -> DHCP.
variable "ip_address" {
  description = "Static IPv4 address (cloud_init recipes). null = DHCP."
  type        = string
  default     = null
}

variable "network_prefix" {
  description = "Network prefix length (e.g. 24)."
  type        = number
  default     = 24
}

variable "gateway" {
  description = "Default gateway (required with ip_address)."
  type        = string
  default     = null
}

variable "dns_servers" {
  description = "DNS servers."
  type        = list(string)
  default     = ["1.1.1.1", "8.8.8.8"]
}

variable "wait_for_agent_ip" {
  description = "Wait for the QEMU guest agent to report an IP on create/refresh. Set false for installer-ISO VMs, where no agent runs yet."
  type        = bool
  default     = true
}

variable "user_data_file_id" {
  description = "Optional snippet (e.g. local:snippets/user-data.yaml) attached as a cloud-init NoCloud drive. For installer ISOs this carries the Ubuntu autoinstall config, so the OS installs unattended."
  type        = string
  default     = null
}

variable "keyboard_layout" {
  description = "Proxmox console (VNC) keyboard layout, e.g. de-ch. null = Proxmox default. Controls how typed characters reach the guest; the guest's own layout is set inside the OS."
  type        = string
  default     = null
}
