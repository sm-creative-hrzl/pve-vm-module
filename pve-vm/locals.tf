###############################################################################
# VM recipes — pick one with var.vm_type. "custom" uses var.custom_recipe,
# where every field must be set.
###############################################################################

locals {
  recipes = {
    talos = {
      os_type        = "l26", bios = "ovmf", machine = "q35"
      efi            = true, secure_boot = false, tpm = false
      cloud_init     = true  # Talos nocloud reads the cloud-init drive (static IP)
      agent          = false # stock ISO has no qemu-guest-agent extension
      disk_interface = "scsi0", scsi_hardware = "virtio-scsi-single", nic_model = "virtio"
      cpu            = 2, memory = 2048, disk_size = 32
    }
    linux = {
      os_type        = "l26", bios = "ovmf", machine = "q35"
      efi            = true, secure_boot = false, tpm = false
      cloud_init     = false # installer ISOs ignore it
      agent          = true
      disk_interface = "scsi0", scsi_hardware = "virtio-scsi-single", nic_model = "virtio"
      cpu            = 2, memory = 4096, disk_size = 32
    }
    win11 = {
      os_type    = "win11", bios = "ovmf", machine = "q35"
      efi        = true, secure_boot = true, tpm = true # Win11 requires UEFI + TPM 2.0
      cloud_init = false
      agent      = true
      # sata + e1000e install with no extra drivers. After installing virtio-win,
      # switch to scsi0 / virtio via a custom recipe.
      disk_interface = "sata0", scsi_hardware = "virtio-scsi-single", nic_model = "e1000e"
      cpu            = 4, memory = 8192, disk_size = 80
    }
  }

  recipe = var.vm_type == "custom" ? var.custom_recipe : local.recipes[var.vm_type]

  vm_name   = "${var.vm_type}-${var.workload_name}"
  vmid      = coalesce(var.vmid, random_integer.vmid.result)
  cpu       = coalesce(var.cpu, local.recipe.cpu)
  memory    = coalesce(var.memory, local.recipe.memory)
  disk_size = coalesce(var.disk_size, local.recipe.disk_size)

  # iothread is only valid on scsi/virtio disks
  iothread = can(regex("^(scsi|virtio)", local.recipe.disk_interface))
}
