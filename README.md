# Azure platform with Terraform

[![Terraform](https://github.com/DevOpsDerek/azure-platform-terraform/actions/workflows/terraform.yml/badge.svg)](https://github.com/DevOpsDerek/azure-platform-terraform/actions/workflows/terraform.yml)

A small Azure platform that starts secure: an AKS cluster, its network, a key vault, logging and subscription policies, built from Terraform modules with tests.

**Status:** every pull request is validated, tested and scanned without Azure access. It has not been applied to a live subscription yet.

## What you get

```mermaid
flowchart LR
    user[Named IP ranges<br/>+ Entra ID sign-in] --> api
    subgraph sub[Subscription: tag and HTTPS policies]
        subgraph rg[Platform resource group]
            subgraph aks[AKS]
                api[API server]
                system[System pool<br/>1 to 3 nodes]
                apps[Application pool<br/>0 to 3 nodes]
            end
            kv[Key Vault]
            logs[Log Analytics]
        end
    end
    apps -->|workload identity| kv
    aks --> logs
```

| Default | What it prevents |
| --- | --- |
| Entra ID sign-in only, no local admin account | A shared admin credential leaking |
| API and key vault limited to named address ranges | Attacks from the open internet |
| Workload identity | Azure passwords stored in the cluster |
| Cilium network policy | NetworkPolicy rules that are accepted but do nothing |
| Automatic patches, early on Sundays | Running with known vulnerabilities |
| Application pool that scales to zero, and a daily log cap | A surprise bill |

[ADR 0003](docs/adr/0003-aks-baseline.md) explains each choice, and when a business should choose differently.

## Modules

| Module | What it creates |
| --- | --- |
| [network](modules/network) | Virtual network and node subnet |
| [aks](modules/aks) | Cluster, its identity, and both node pools |
| [key-vault](modules/key-vault) | Vault with role-based access |
| [governance](modules/governance) | Tag and HTTPS policies, with exemptions that must expire |

## Check it without Azure

You need Terraform 1.12 or newer.

```bash
terraform init -backend=false
terraform test
```

The tests use a mocked Azure provider. They check that the secure defaults are in place, and that unsafe settings are refused, such as opening the API to the internet.

Pull requests run the same tests with formatting, TFLint and a security scan, through my [shared Terraform workflow](https://github.com/DevOpsDerek/workflows/blob/main/docs/catalog.md#check-terraform). Three optional [agent workflows](.github/workflows) can comment on the risk in a change or a dependency update, or explain a failed build. They are off by default and cannot change anything.

## Deploy it

This creates resources that cost money. The main cost is the node that always runs. Delete everything when you finish.

```bash
cp examples/safe.tfvars terraform.tfvars   # then set your subscription and IP address
az login
terraform init
terraform plan -out=tfplan
terraform apply tfplan

terraform destroy
```

- You need the Owner role on the subscription, because this assigns a role and creates policies.
- State is stored on your machine by default. Before sharing this with anyone, add an [azurerm backend](https://developer.hashicorp.com/terraform/language/backend/azurerm).
- To use the cluster, give yourself the **Azure Kubernetes Service RBAC Cluster Admin** role on it, or list a group in `admin_group_object_ids`.
- Policies only report problems by default. `enforcement_mode = "Default"` blocks them **across the whole subscription**, including other projects, so review the report first.

A separate [deployment exercise](docs/azure-deployment-exercise.md) creates, checks and deletes one storage account from GitHub, to prove the sign-in works before trusting it with more.

## Decisions

- [Subscription policies and exemptions](docs/adr/0002-governance-policy-contract.md)
- [AKS baseline](docs/adr/0003-aks-baseline.md)

## Licence

[MIT](LICENSE)
