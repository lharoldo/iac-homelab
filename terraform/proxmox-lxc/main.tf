# Container LXC Ubuntu 24.04 sem privilégio, com IP por DHCP.
# O provider bpg/proxmox configura a rede no próprio CT (initialization.ip_config),
# então não precisa de provisioner nem de "pct exec" — o código roda de qualquer máquina com acesso à API.
resource "proxmox_virtual_environment_container" "ubuntu_lxc" {
  node_name    = var.node_name
  vm_id        = var.vm_id
  unprivileged = true
  started      = true

  features {
    nesting = true # systemd moderno dentro do CT
  }

  initialization {
    hostname = var.hostname

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    user_account {
      keys = var.ssh_public_keys
    }
  }

  operating_system {
    type             = "ubuntu"
    template_file_id = var.template_file_id
  }

  cpu {
    cores = var.cores
  }

  memory {
    dedicated = var.memoria_mb
  }

  disk {
    datastore_id = var.datastore_id
    size         = var.disco_gb
  }

  network_interface {
    name   = "eth0"
    bridge = var.bridge
  }

  lifecycle {
    ignore_changes = [started]
  }
}
