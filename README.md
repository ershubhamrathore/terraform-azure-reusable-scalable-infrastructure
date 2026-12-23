# Reusable Azure Infrastructure with Terraform

Build Azure infrastructure from small, reusable Terraform modules. This repository demonstrates a map-driven approach to provisioning networking and Linux virtual machine resources, with a separate root configuration for each environment.

> **Current scope:** The repository currently contains a **Dev** environment configuration. QA and Prod are not implemented yet. The code is a learning and starting-point project; review the security and production-readiness notes below before using it for real workloads.

## What it provisions

The Dev configuration composes modules to create:

- Azure resource groups
- Virtual networks and subnets
- Static public IP resources
- Network security groups
- Network interfaces
- Ubuntu 22.04 Linux virtual machines

Each module uses `for_each` over a map, so multiple resources of a type can be described as map entries rather than duplicated Terraform blocks.

```mermaid
flowchart TD
    Env["Dev environment<br/>variables and module composition"]
    Env --> RG["Resource groups"]
    RG --> VNet["Virtual networks"]
    VNet --> Subnet["Subnets"]
    RG --> PIP["Public IP resources"]
    RG --> NSG["Network security groups"]
    Subnet --> NIC["Network interfaces"]
    PIP -. "created separately; not attached yet" .-> NIC
    NSG -. "created separately; not attached yet" .-> NIC
    NIC --> VM["Linux virtual machines"]
```

## Repository layout

```text
NextOps_Deployement/
├── environment/
│   └── dev/                         # Environment root module
│       ├── main.tf                  # Wires modules together
│       ├── provider.tf              # AzureRM provider (v5.0.1)
│       ├── variable.tf              # Environment input declarations
│       └── .terraform.lock.hcl      # Provider dependency lock file
└── modules/
    ├── azurerm_linux_virtual_machine/
    ├── azurerm_network_interface/
    ├── azurerm_network_security_group/
    ├── azurerm_public_ip/
    ├── azurerm_resource_group/
    ├── azurerm_subnet/
    └── azurerm_virtual_network/
```

Terraform state, local variable files, downloaded providers, and plans are excluded by the repository's `.gitignore`. Keep `.terraform.lock.hcl` under version control so Terraform can use the locked provider version consistently.

## Prerequisites

- Terraform CLI installed
- Azure CLI installed and authenticated (the default AzureRM provider authentication flow)
- An Azure subscription and permissions to create the listed resources

Authenticate and select the subscription you intend to use:

```shell
az login
az account set --subscription "<SUBSCRIPTION_ID>"
az account show
```

## Configure and deploy Dev

1. Change to the environment directory:

   ```shell
   cd NextOps_Deployement/environment/dev
   ```

2. Create a local `terraform.tfvars` file in this directory. The file is intentionally ignored by Git because it can contain credentials. Define the following maps using the field names consumed by the modules:

   | Variable | Fields |
   | --- | --- |
   | `rgs` | `rg-name`, `rg-location` |
   | `vnets` | `vnet-name`, `vnet-location`, `rg-name`, `address_space` |
   | `subnets` | `subnet-name`, `vnet-name`, `rg-name`, `address_prefixes` |
   | `pips` | `pip-name`, `pip-location`, `rg-name` |
   | `nsgs` | `nsg-name`, `nsg-location`, `rg-name`, `security-name`, `security-priority`, `security-direction`, `security-access` |
   | `nics` | `nic-name`, `nic-location`, `rg-name`, `subnet-name`, `vnet-name` |
   | `vms` | `vm-name`, `vm-location`, `rg-name`, `admin-username`, `admin-password`, `nic-name` |

   Every variable is a map. Use matching names and resource group values to connect the resources. For example, a VM entry's `nic-name` must identify a network interface created in `nics`; a NIC's `subnet-name` and `vnet-name` must identify the subnet and virtual network you define.

   Here is a single-resource starting template. Save it as `terraform.tfvars` and replace the VM password placeholder before running Terraform:

   ```hcl
   rgs = {
     dev = {
       rg-name     = "rg-nextops-dev"
       rg-location = "eastus"
     }
   }

   vnets = {
     dev = {
       vnet-name    = "vnet-nextops-dev"
       vnet-location = "eastus"
       rg-name      = "rg-nextops-dev"
       address_space = ["10.10.0.0/16"]
     }
   }

   subnets = {
     dev = {
       subnet-name      = "snet-app-dev"
       vnet-name        = "vnet-nextops-dev"
       rg-name          = "rg-nextops-dev"
       address_prefixes = ["10.10.1.0/24"]
     }
   }

   pips = {
     dev = {
       pip-name     = "pip-nextops-dev"
       pip-location = "eastus"
       rg-name      = "rg-nextops-dev"
     }
   }

   nsgs = {
     dev = {
       nsg-name          = "nsg-nextops-dev"
       nsg-location      = "eastus"
       rg-name            = "rg-nextops-dev"
       security-name      = "deny-inbound"
       security-priority  = 4096
       security-direction = "Inbound"
       security-access    = "Deny"
     }
   }

   nics = {
     dev = {
       nic-name     = "nic-nextops-dev"
       nic-location = "eastus"
       rg-name      = "rg-nextops-dev"
       subnet-name  = "snet-app-dev"
       vnet-name    = "vnet-nextops-dev"
     }
   }

   vms = {
     dev = {
       vm-name        = "vm-nextops-dev"
       vm-location    = "eastus"
       rg-name        = "rg-nextops-dev"
       admin-username = "azureadmin"
       admin-password = "REPLACE_WITH_A_STRONG_LOCAL_PASSWORD"
       nic-name       = "nic-nextops-dev"
     }
   }
   ```

   The NSG example denies inbound TCP traffic; change it only after narrowing the module's wildcard address and port settings to the access you actually require. The public IP and NSG are not attached to the NIC by the current modules.

3. Initialize, format, and validate the configuration:

   ```shell
   terraform init
   terraform fmt -recursive ../..
   terraform validate
   ```

4. Review the proposed changes, then apply:

   ```shell
   terraform plan -var-file="terraform.tfvars"
   terraform apply -var-file="terraform.tfvars"
   ```

5. When you no longer need the Dev resources, review and destroy them:

   ```shell
   terraform plan -destroy -var-file="terraform.tfvars"
   terraform destroy -var-file="terraform.tfvars"
   ```

Terraform currently uses its default **local state** backend. Keep the state file private and backed up; do not commit it. For team or production use, configure a secured remote backend with state locking before applying infrastructure collaboratively.

## Add another environment

The current directory structure is ready to grow, but only `dev` is implemented. To add QA or Prod:

1. Create a new directory under `NextOps_Deployement/environment/`.
2. Add an environment root configuration and variables, reusing the modules under `NextOps_Deployement/modules/`.
3. Keep each environment's values and state isolated.
4. Review the plan with the intended Azure subscription selected before applying.

Do not share a state file between environments.

## Security and production-readiness

**Do not use the current configuration for production without addressing these issues:**

- **Broad NSG rule:** The NSG module currently hardcodes wildcard source and destination addresses and port ranges, with TCP as the protocol. Restrict the rule to the required sources, destinations, and ports before deployment.
- **Network associations:** Public IP and NSG resources are created, but the network interface module does not associate either resource with a NIC. A VM created by this configuration should not be assumed to have a public IP or to be protected by the created NSG.
- **VM credentials:** The VM module uses password authentication and accepts `admin-password` as an input. Do not commit credentials in `.tfvars`, source control, or shared logs. Prefer SSH key authentication and an approved secrets-management workflow before production use.
- **State contents:** Terraform state can contain sensitive values. The configured backend is local, so protect the state file and use an appropriately secured remote backend for shared deployments.
- **Environment coverage:** QA and Prod configurations, automated tests, and CI/CD workflows are not currently included.

## Useful commands

Run these commands from `NextOps_Deployement/environment/dev`:

```shell
terraform fmt -recursive ../.. # Format Terraform files in this deployment tree
terraform validate             # Check configuration syntax and consistency
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
terraform destroy -var-file="terraform.tfvars"
```

## Contributing

Keep reusable resource logic in `NextOps_Deployement/modules/` and environment-specific composition and inputs under `NextOps_Deployement/environment/`. Before submitting changes, format the Terraform files, validate each affected environment, inspect the plan, and ensure credentials, state, and plan files are not included.
