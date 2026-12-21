# Conexão com o Proxmox VE. Nada de senha no código: o token vem de variável
# (TF_VAR_proxmox_api_token no .env ou terraform.tfvars, os dois fora do git).
provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
  insecure  = var.proxmox_insecure # certificado autoassinado do Proxmox de casa
}
