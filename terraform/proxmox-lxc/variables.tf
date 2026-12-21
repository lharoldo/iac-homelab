# ---------- conexão ----------
variable "proxmox_endpoint" {
  description = "URL da API do Proxmox, ex.: https://192.168.1.10:8006/"
  type        = string
}

variable "proxmox_api_token" {
  description = "Token da API no formato usuario@realm!nome-do-token=uuid"
  type        = string
  sensitive   = true
}

variable "proxmox_insecure" {
  description = "Aceitar certificado autoassinado (true em laboratório)"
  type        = bool
  default     = true
}

# ---------- container ----------
variable "node_name" {
  description = "Nome do nó do Proxmox onde o CT será criado"
  type        = string
  default     = "pve"
}

variable "vm_id" {
  description = "ID do container (deixe livre no Proxmox)"
  type        = number
  default     = 900
}

variable "hostname" {
  description = "Hostname do container"
  type        = string
  default     = "ubuntu24-teste"
}

variable "template_file_id" {
  description = "Template LXC já baixado no storage (pveam download local <template>)"
  type        = string
  default     = "local:vztmpl/ubuntu-24.04-standard_24.04-2_amd64.tar.zst"
}

variable "cores" {
  description = "Núcleos de CPU"
  type        = number
  default     = 2
}

variable "memoria_mb" {
  description = "Memória RAM dedicada (MB)"
  type        = number
  default     = 1024
}

variable "disco_gb" {
  description = "Tamanho do disco raiz (GB)"
  type        = number
  default     = 8
}

variable "datastore_id" {
  description = "Storage do disco raiz"
  type        = string
  default     = "local-lvm"
}

variable "bridge" {
  description = "Bridge de rede do Proxmox"
  type        = string
  default     = "vmbr0"
}

variable "ssh_public_keys" {
  description = "Chaves SSH públicas autorizadas no root do container"
  type        = list(string)
  default     = []
}
