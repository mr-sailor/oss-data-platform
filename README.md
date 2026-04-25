# Lakehouse Mastery

Deploy and operate a production-style Databricks Lakehouse using Terraform modules and stack-based environments.

It has 3 main components:

- `app`: hosts the Databricks Lakehouse application code
- `bundles`: contains Declarative Asset Bundles (DABs)
- `infra`: contains Terraform resources for cloud infrastructure deployment (currently Azure only)

## Repository Structure

```text
.
├── app/                    # Application code (src, tests)
├── bundles/                # Databricks Asset Bundles (DABs)
└── infra/
    ├── envs/               # Environment-specific tfvars (dev, preprod, prod)
    ├── global/             # Shared tfvars across environments
    ├── modules/
    │   └── azure/
    │       ├── databricks/ # Databricks workspace module
    │       ├── iam/        # IAM-related module(s)
    │       ├── networking/ # VNet, subnets, NSG, associations
    │       └── storage/    # Storage account and container
    ├── scripts/            # Helper scripts: deploy.sh, destroy.sh
    └── stacks/
        └── azure/
            ├── foundation/   # Core infra (networking, storage, workspace)
            └── data_platform/


## Azure Infrastructure Overview

The `foundation` stack composes Terraform modules to provision:

- Resource group and networking baseline
- Databricks workspace with VNet injection
- Storage account and container

Module dependencies are passed through outputs/inputs from `networking` into other modules (`databricks`, `storage`) to keep module boundaries clean.

## Important Security Notes

- Workspace public access control (`public_network_access_enabled = false`)
  - Ensures the Databricks workspace is not exposed to the public internet.
  - Direct access to `https://adb-<id>.azuredatabricks.net/` from the internet is blocked.
  - Access should happen through approved private enterprise paths, such as private networking and controlled Azure access flows.
- Cluster public IP control (`no_public_ip = true`)
  - Enables Secure Cluster Connectivity / NPIP so compute nodes are created without public IP addresses.
  - Cluster VMs do not accept direct inbound internet access; control-plane communication uses secure outbound channels over HTTPS.
  - Helps prevent accidental host exposure, reduces internet scanning attack surface, and supports stricter compliance requirements.
  - If set to `false`, compute resources may receive public IPs, which increases exposure risk and is generally not recommended for production.

## Prerequisites

- Azure CLI
  ```sh
  az --version

  >>> azure-cli     2.84.0
  ```
- Terraform
  ```sh
  terraform --version

  >>> Terraform v1.14.7 on darwin_arm64
  ```

## Initial Setup

Authenticate and select your subscription:

```sh
az login
az account set --subscription "<your-subscription-id>"
```

## Deployment

### Option A: Interactive script (recommended)

```sh
cd infra/scripts
sh deploy.sh
```

The script prompts for:

- cloud (`azure`)
- stack (for example `foundation`)
- environment (`dev`, `preprod`, `prod`)

It then runs `terraform init`, `terraform plan`, and `terraform apply`.

### Option B: Manual Terraform commands (example)

Example for `azure/foundation` with `dev`:

```sh
cd infra/stacks/azure/foundation
terraform init -backend-config="key=foundation-dev.tfstate"
terraform plan \
  -var-file=../../../global/global.tfvars \
  -var-file=../../../envs/dev.tfvars
terraform apply \
  -var-file=../../../global/global.tfvars \
  -var-file=../../../envs/dev.tfvars
```

## Destroy

### Option A: Interactive script

```sh
cd infra/scripts
sh destroy.sh
```

### Option B: Manual Terraform commands (example)

```sh
cd infra/stacks/azure/foundation
terraform init -backend-config="key=foundation-dev.tfstate"
terraform destroy \
  -var-file=../../../global/global.tfvars \
  -var-file=../../../envs/dev.tfvars
```

## Environment Files

- Global defaults: `infra/global/global.tfvars`
- Environment overlays:
  - `infra/envs/dev.tfvars`
  - `infra/envs/preprod.tfvars`
  - `infra/envs/prod.tfvars`

Keep shared values in `global.tfvars` and environment-specific overrides in `envs/*.tfvars`.

### Terraform Formatting

Format Terraform files using:

```sh
terraform fmt -recursive
```

dbutils.fs.ls("abfss://sa-container-lakehousemasterydev@salakehousemasterydev.dfs.core.windows.net")

https://medium.com/@lukkrool/databricks-azure-storage-account-connection-explained-7ed0b6ab32ff


STATUS:
1. I tried Managed identity, but the bitch did not work
2. use sh deploy.sh & sh destroy.sh 