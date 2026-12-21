# Terraform × OpenTofu — caderno de comparação

Preenchido conforme as diferenças aparecem na prática (cada linha diz em que fase foi observada).

| Tema | Terraform | OpenTofu | Visto em |
|---|---|---|---|
| Licença | BSL 1.1 (HashiCorp/IBM) desde 2023 | MPL 2.0 (Linux Foundation), fork do 1.5 | — |
| Binário | `terraform` | `tofu` | fase 1 |
| Registro de providers | registry.terraform.io | registry.opentofu.org (espelha a maioria) | fase 2 |
| Criptografia do state | não nativa (depende do backend) | **nativa** (`encryption {}` no bloco `terraform {}`) | fase 2 |
| Comandos | `init/plan/apply/destroy` | iguais | fase 1 |
| Mesmo código `.tf` | sim | sim (o CI valida os dois em matrix) | fase 2 |
