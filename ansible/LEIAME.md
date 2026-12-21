# Ansible: slicers 3D como AppImage nos desktops

## Estrutura (genérico × dados do usuário)
```
ansible/
├── roles/slicer_appimage/    ← GENÉRICO: instala/atualiza/desinstala qualquer AppImage publicado no GitHub
├── apps/<app>.yml            ← GENÉRICO: o que muda por programa (repo, arquivo, deps, env, plugin)
├── <app>.yml                 ← playbook de 3 linhas (hosts + apps/<app>.yml + role)
├── inventario.example.yml    ← copie para inventario.yml (fora do git) com as suas máquinas
├── host_vars/<host>.yml      ← SEU: senha do sudo, cifrada com ansible-vault (há um .example)
└── dados/<AppId>/config/     ← SEU, opcional: perfis (texto) + segredos *.vault (veja dados.example/)
```
Para usar com os seus dados: crie `inventario.yml`, `host_vars/` e `dados/` a partir dos `.example`,
e aponte `pacotes_url` (em `roles/slicer_appimage/defaults/main.yml`) para o seu registro de pacotes.
O role e os apps não mudam. Sem `dados/`, o role só instala o programa.

## Controlador
- **ansible-core ≥ 2.19** (`pipx install ansible-core`): o 2.14 do Debian 12 quebra contra Ubuntu 26.04 (`cert_file`).
- `ansible-galaxy collection install -r requirements.yml`
- Senha do vault em `~/.config/ansible-vault-iac` (no CI vem do secret `VAULT_PASS`).

## Uso
```bash
ansible-playbook orcaslicer.yml                              # instala/atualiza para a MAIS NOVA do GitHub
ansible-playbook bambustudio.yml -e app_versao=02.07.01.62   # trava/volta versão (rollback)
ansible-playbook orcaslicer.yml -e app_estado=ausente        # desinstala (config vai para backup)
ansible-playbook bambustudio.yml -e app_config_modo=espelho  # força perfis iguais aos do git
```
CI: aba Actions → **10 - Slicers (Orca/Bambu) nos desktops** → Run (app, versão, ação, máquinas).

## Lições (cada uma já está no código)
| Problema visto | Correção |
|---|---|
| AppImage não roda sem FUSE 2 | `libfuse2t64` |
| Orca não abre: `libGLU.so.1` (Ubuntu 26.04) | `libglu1-mesa` |
| Login/página inicial usam WebKitGTK | `libwebkit2gtk-4.1-0`, `libgstreamer-plugins-base1.0-0` |
| Orca/Bambu travam pedindo o "Bambu network plugin" | plugin como pacote no **registro do Forgejo** (+ sha256) |
| Login do Orca não migra (token preso à máquina) | não copiar; logar 1x por máquina |
| Bambu Studio precisa de X11 e locale inglês | `app_env` no atalho |
| `BambuStudio.conf` guarda o access_code da impressora | arquivo inteiro no **vault** |
| Ícone genérico/duplicado na barra | ícone oficial extraído do AppImage + `StartupWMClass` |
| Versão nova pode migrar perfis | backup automático `*-antes-vX` ao trocar de versão |
| Trocar/voltar versão | AppImage versionado + link; guarda 2 versões |
| Orca e Bambu = mesma receita | **um role genérico** + `apps/<app>.yml` |
