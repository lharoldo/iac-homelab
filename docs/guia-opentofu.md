# Guia rápido: OpenTofu no homelab

O **OpenTofu** é uma ferramenta de **Infraestrutura como Código (IaC)**: a infraestrutura (VMs, containers,
redes) é descrita em arquivos de texto versionados, em vez de cliques numa interface web.
É um fork do Terraform mantido pela **Linux Foundation** (licença MPL 2.0) e aceita o mesmo código.

## Conceitos

**Provider** — plugin que ensina a ferramenta a falar com uma API. Aqui: [`bpg/proxmox`](https://registry.terraform.io/providers/bpg/proxmox/latest).

**Resource** — o que se quer que exista:
```hcl
resource "proxmox_virtual_environment_container" "ubuntu_lxc" {
  node_name = "pve"
  vm_id     = 900
  # ...
}
```

**State** — o arquivo `terraform.tfstate` é a memória da ferramenta: é por ele que ela sabe o que já criou.
Apagar um recurso do código + `apply` = o recurso é removido do servidor. O state pode conter segredos:
**nunca vai para o git** (ver `.gitignore`); no OpenTofu ele pode ser cifrado com `encryption {}`.

**Variables** — valores que mudam por ambiente (IP, nó, token). Segredos entram por `TF_VAR_*` (arquivo `.env`)
ou `terraform.tfvars`, os dois fora do git.

## Ciclo de vida

| Comando | O que faz |
|---|---|
| `tofu init` | baixa os providers |
| `tofu plan` | compara o código com o que existe e mostra o que vai criar/alterar/remover |
| `tofu apply` | aplica as mudanças |
| `tofu destroy` | remove tudo o que aquele código criou |

## Na prática (`terraform/proxmox-lxc/`)
```bash
cd terraform/proxmox-lxc
cp .env.example .env                       # endpoint + token da API
cp terraform.tfvars.example terraform.tfvars
./aplicar.sh tofu plan                     # ou: ./aplicar.sh terraform plan
./aplicar.sh tofu apply
./aplicar.sh tofu destroy
```
Exercício: mude `hostname` no `terraform.tfvars`, rode `plan` e veja a ferramenta propor só essa alteração.
