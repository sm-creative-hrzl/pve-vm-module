# Stable per VM name; stays out of the Talos Kubernetes ID range.
resource "random_integer" "vmid" {
  min     = 1000
  max     = 7999
  keepers = { name = local.vm_name }
}

resource "proxmox_virtual_environment_vm" "this" {
  name        = local.vm_name
  vm_id       = local.vmid
  node_name   = var.pve_node
  description = var.description
  tags        = distinct(concat(var.tags, [var.vm_type]))

  on_boot         = true
  keyboard_layout = var.keyboard_layout
  bios            = local.recipe.bios
  machine         = local.recipe.machine
  scsi_hardware   = local.recipe.scsi_hardware

  agent {
    enabled = local.recipe.agent
    timeout = "2m" # don't block create for the 15m default if the agent never starts

    wait_for_ip {
      disabled = !var.wait_for_agent_ip
    }
  }

  operating_system {
    type = local.recipe.os_type
  }

  cdrom {
    file_id   = "${var.iso_datastore_id}:iso/${var.iso_file_name}"
    interface = "ide2" # ide3 does not exist on q35
  }

  # Empty disk on first boot falls through to the ISO; afterwards boots disk.
  boot_order = [local.recipe.disk_interface, "ide2"]

  cpu {
    cores = local.cpu
    type  = var.cpu_type
  }

  memory {
    dedicated = local.memory
  }

  disk {
    datastore_id = var.datastore_id
    interface    = local.recipe.disk_interface
    size         = local.disk_size
    file_format  = "raw"
    iothread     = local.iothread
    discard      = "on"
    ssd          = true
  }

  dynamic "efi_disk" {
    for_each = local.recipe.efi ? [1] : []
    content {
      datastore_id      = var.datastore_id
      type              = "4m"
      pre_enrolled_keys = local.recipe.secure_boot
    }
  }

  dynamic "tpm_state" {
    for_each = local.recipe.tpm ? [1] : []
    content {
      datastore_id = var.datastore_id
      version      = "v2.0"
    }
  }

  dynamic "smbios" {
    for_each = var.smbios_uuid == null ? [] : [1]
    content {
      uuid = var.smbios_uuid
    }
  }

  network_device {
    bridge   = var.network_bridge
    model    = local.recipe.nic_model
    vlan_id  = var.vlan_id
    firewall = false
  }

  dynamic "initialization" {
    for_each = local.recipe.cloud_init || var.user_data_file_id != null ? [1] : []
    content {
      datastore_id      = var.cloudinit_datastore_id
      user_data_file_id = var.user_data_file_id
      interface         = "ide0" # provider defaults to ide2, which the cdrom owns; q35 only has ide0/ide2

      ip_config {
        ipv4 {
          address = var.ip_address == null ? "dhcp" : "${var.ip_address}/${var.network_prefix}"
          gateway = var.ip_address == null ? null : var.gateway
        }
      }

      dns {
        servers = var.dns_servers
      }
    }
  }

  lifecycle {
    ignore_changes = [disk[0].file_format]
  }
}
