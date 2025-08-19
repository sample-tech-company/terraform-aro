# 🚀 ARO Terraform + GitHub Actions

This repository automates the creation and management of **Azure Red Hat OpenShift (ARO)** clusters using **Terraform** and **GitHub Actions**.

It supports:

- Multiple clusters per organization.
- Per-cluster `.tfvars` configs.
- Safe remote state isolation in Azure Storage.
- Automated `plan` on PRs and `apply` on main or manual runs.
- GitHub OIDC for passwordless Azure auth (no client secrets).

---

## 📂 Repo Layout

```text
infra/
  modules/
    aro/                 # Reusable Terraform module
      main.tf
      variables.tf
      outputs.tf
  clusters/              # One .tfvars file per cluster
    prod-westeurope-01.tfvars
    prod-northeurope-01.tfvars
  main.tf                # Calls aro module once
  providers.tf
  backend.tf
  versions.tf
.github/
  workflows/
    tf-plan.yml          # Runs on PRs (plan only)
    tf-apply.yml         # Runs on main push / manual (apply)
README.md
```

---

## ⚙️ Prerequisites

1. **Azure**

   - Resource group + Storage Account + Container for remote state.
   - A Service Principal (App Registration) for ARO cluster auth.
   - Quota for VM sizes (`Standard_D8s_v5` or your choice).

2. **GitHub**
   - Configure **OIDC Federated Credential** for your repo → App Registration in Azure AD.
   - Repo/Environment variables (not secrets):
     - `AZURE_CLIENT_ID`
     - `AZURE_TENANT_ID`
     - `AZURE_SUBSCRIPTION_ID`
   - Store **SP client secret** and **Red Hat pull secret** as **GitHub Secrets** or fetch from Key Vault.

---

## 🏗️ Usage

### 1. Add a new cluster

Create a `.tfvars` file in `infra/clusters/`:

```hcl
subscription_id        = "00000000-0000-0000-0000-000000000000"
tenant_id              = "11111111-1111-1111-1111-111111111111"

tfstate_rg_name        = "tfstate-rg"
tfstate_sa_name        = "tfstatesa"
tfstate_container_name = "tfstate"

cluster_name           = "stage-westeurope-01"
location               = "westeurope"
resource_group_name    = "rg-aro-stage-weu-01"

create_network         = true
vnet_name              = "vnet-aro-stage-weu-01"
vnet_cidr              = "10.30.0.0/20"
master_subnet_cidr     = "10.30.0.0/23"
worker_subnet_cidr     = "10.30.2.0/23"

domain_prefix          = "stage-weu-01"
openshift_version      = "4.17.9"
api_server_visibility  = "Private"
ingress_visibility     = "Private"

master_vm_size         = "Standard_D8s_v5"
worker_vm_size         = "Standard_D8s_v5"
worker_count           = 3

sp_client_id           = "xxxxxxx"
sp_client_secret       = "****"    # Inject via GitHub secrets
pull_secret            = "****"    # Inject via GitHub secrets

tags = {
  env  = "stage"
  team = "platform"
}
```

### 2. PR workflow (`tf-plan.yml`)

- Runs on every PR that touches `infra/**`.
- Matrix builds → one job per cluster file.
- Produces Terraform plan artifacts.

### 3. Apply workflow (`tf-apply.yml`)

- Runs on push to `main` or via manual dispatch.
- Safe concurrency → one apply per cluster at a time.
- Uses remote state key per cluster: `aro/<cluster>.tfstate`.

### 4. Backend state

All clusters share one Storage Account, but each has a unique key.
Set at runtime by the pipeline.

---

## 🔐 Secrets & Variables

- **Repo/Environment variables (non-secret)**:

  - `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`

- **Secrets**:
  - `TF_VAR_sp_client_secret`
  - `TF_VAR_pull_secret`

> ⚠️ Prefixing with `TF_VAR_` makes them automatically available to Terraform.

---

## 🧰 Local Development

```bash
cd infra
terraform init -backend-config="key=aro/prod-westeurope-01.tfstate"
terraform plan -var-file=clusters/prod-westeurope-01.tfvars
terraform apply -var-file=clusters/prod-westeurope-01.tfvars
```

---

## 📖 References

- [Terraform AzureRM provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure Red Hat OpenShift docs](https://learn.microsoft.com/en-us/azure/openshift/)
- [GitHub OIDC for Azure](https://learn.microsoft.com/en-us/azure/developer/github/connect-from-azure)
