output "vm_id" {
  description = "ID do container criado"
  value       = proxmox_virtual_environment_container.ubuntu_lxc.vm_id
}

output "hostname" {
  description = "Hostname do container"
  value       = var.hostname
}
