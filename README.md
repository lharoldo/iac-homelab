# iac-homelab — Terraform, OpenTofu, Ansible e CI/CD no Proxmox de casa

Laboratório de **Infraestrutura como Código** num homelab real (Proxmox VE + desktops Linux + Forgejo
self-hosted). O objetivo é praticar o que times de plataforma fazem no dia a dia: provisionar com código,
configurar com código e deixar um pipeline aplicar as mudanças, sem clique manual e sem segredo no repositório.

## O problema
- Criar containers no Proxmox pela interface web não deixa histórico, não se repete igual e não passa por revisão.
- Os desktops da casa usam slicers 3D (OrcaSlicer, Bambu Studio) distribuídos como **AppImage**: cada máquina
  tinha uma versão, os perfis de impressora divergiam e atualizar era manual, sem volta.
- Terraform mudou de licença (BSL) e o OpenTofu surgiu como fork aberto. Qual usar? Melhor medir que opinar.

## O que tem aqui

| Pasta | O que faz |
|---|---|
| `terraform/proxmox-lxc/` | Módulo que cria um container LXC Ubuntu 24.04 no Proxmox (provider `bpg/proxmox`, token de API, DHCP). Mesmo código roda em **Terraform e OpenTofu**. |
| `ansible/` | Role genérico `slicer_appimage`: instala, atualiza, faz rollback e desinstala qualquer AppImage do GitHub, com backup da config, perfis versionados e segredos no **ansible-vault**. |
| `.forgejo/workflows/` | Pipelines no **Forgejo Actions** (mesma sintaxe do GitHub Actions): versões lado a lado, validação de IaC nas duas ferramentas e deploy dos slicers por disparo manual. |
| `docs/` | Caderno de comparação Terraform × OpenTofu e um guia rápido. |

## Arquitetura

```mermaid
flowchart LR
    dev[Notebook<br/>git push] --> forgejo[(Forgejo<br/>repo + Actions<br/>+ registro de pacotes)]
    forgejo --> runner[Runner do CI<br/>container Docker]

    subgraph CI
      runner -->|02: fmt + validate| tf[Terraform]
      runner -->|02: fmt + validate| tofu[OpenTofu]
      runner -->|10: ansible-playbook| ans[Ansible]
    end

    tf -->|API + token| pve[Proxmox VE<br/>container LXC]
    tofu -->|API + token| pve
    ans -->|SSH + vault| desk[Desktops Linux<br/>OrcaSlicer / Bambu Studio]
    desk -.->|AppImage| gh[GitHub Releases]
    desk -.->|plugin + sha256| forgejo
```

Fluxo do role `slicer_appimage` em cada desktop:

```
consulta release no GitHub ──► baixa App-X.Y.Z.AppImage ──► backup da config (se trocar de versão)
        │                                                          │
        └── versão fixa (-e app_versao=...) = rollback             ▼
                                         link App.AppImage ──► mantém 2 versões antigas
                                                │
                                                ▼
                       ícone oficial + atalho .desktop ──► perfis (git) + segredos (vault) ──► plugin (sha256)
```

## Como usar

### Pré-requisitos
- Proxmox VE com um **token de API** (Datacenter → Permissions → API Tokens) e o template Ubuntu 24.04 baixado.
- `terraform` ≥ 1.6 ou `tofu` ≥ 1.6; `ansible-core` ≥ 2.19 (`pipx install ansible-core`).
- Um Forgejo (ou Gitea/GitHub) com runner de label `docker`, se quiser os pipelines.

### Terraform / OpenTofu
```bash
cd terraform/proxmox-lxc
cp .env.example .env                          # endpoint e token (fora do git)
cp terraform.tfvars.example terraform.tfvars  # nó, ID, hostname, chave SSH
./aplicar.sh tofu plan                        # ou: ./aplicar.sh terraform plan
./aplicar.sh tofu apply
./aplicar.sh tofu destroy
```

### Ansible
```bash
cd ansible
cp inventario.example.yml inventario.yml      # suas máquinas
ansible-galaxy collection install -r requirements.yml
ansible-playbook orcaslicer.yml                              # mais nova do GitHub
ansible-playbook bambustudio.yml -e app_versao=02.07.01.62   # trava/volta versão
ansible-playbook orcaslicer.yml -e app_estado=ausente        # desinstala (com backup)
```
Detalhes, estrutura de `dados/` e a tabela de problemas resolvidos: [`ansible/LEIAME.md`](ansible/LEIAME.md).

### CI/CD (Forgejo Actions)
| Pipeline | Gatilho | O que faz |
|---|---|---|
| `01-ola.yml` | push / manual | prova que o runner funciona; `terraform version` e `tofu version` em matrix |
| `02-validar-iac.yml` | push/PR em `terraform/` | `fmt -check` + `init -backend=false` + `validate` com as duas ferramentas |
| `10-slicers.yml` | manual (app, versão, ação, máquinas) | aplica o role nos desktops |

Secrets do repositório: `SSH_KEY_ANSIBLE`, `VAULT_PASS`, `INVENTARIO`.

## Segurança
- Nenhum segredo no repositório: token do Proxmox por `TF_VAR_*`, senhas e arquivos sensíveis por **ansible-vault**,
  credenciais do CI por secrets.
- `.gitignore` bloqueia `*.tfstate`, `*.tfvars`, `.terraform/`, `.env`, inventário real, `host_vars/` e `dados/`.
- Plugin binário baixado do registro de pacotes só é instalado se o **sha256** conferir.

## Roadmap
| # | Fase | Situação |
|---|---|---|
| 1 | CI/CD base: runner, gatilhos, matrix Terraform × OpenTofu | feito |
| 2 | Terraform no homelab: provider, state, variáveis, CT de teste no Proxmox | módulo `proxmox-lxc` pronto e validado |
| 2b | Ansible nos desktops: role genérico de AppImage com rollback e vault | feito |
| 3 | Pipeline de IaC: plan no PR, apply no merge, tflint/checkov | em andamento (validação pronta) |
| 4 | LLM local revisando o `plan` no PR (RAG com a doc dos providers) | planejado |

## Lições aprendidas
- **Idempotência se testa rodando duas vezes.** Segunda execução sem versão nova = 0 mudanças; se mudou algo, a tarefa está errada.
- **Genérico primeiro.** OrcaSlicer e Bambu Studio eram a mesma receita: um role + um arquivo de variáveis por programa.
- **Backup antes de trocar versão, não depois.** Versões novas de slicer migram perfis; o backup `*-antes-vX` torna o rollback seguro.
- **Versão do controlador importa.** `ansible-core` 2.14 (Debian 12) quebra contra Ubuntu 26.04; 2.19 via `pipx` resolve.
- **Nem todo estado migra.** Token de login preso à máquina não deve ser copiado; o resto da config vai cifrado no vault.
- **Terraform e OpenTofu ainda são intercambiáveis** para este código; o diferencial prático do OpenTofu é a criptografia nativa do state.
- **Provisioner é último recurso.** A primeira versão configurava a rede do CT com `pct exec` (só rodava no próprio Proxmox); o provider já faz isso via `initialization`.

## Licença
[MIT](LICENSE) © 2026 Luis Haroldo de Mattos
