# Azure Landing Zone: Step-by-Step Guide

This folder creates an Azure network and private Linux application backend
behind an Application Gateway with WAF.

## 1. What is created

```text
Internet
   |
   v
Application Gateway + WAF
   |
   v
Private Linux VM
   |
   v
Key Vault, Log Analytics, Storage, NAT, and private subnets
```

The VM runs a sample Nginx page. It is infrastructure for a real application,
not the production application itself.

## 2. Folder meaning

| Location | Purpose |
| --- | --- |
| `env_parent/dev` | Development environment entry point |
| `env_parent/qa` | QA environment entry point |
| `env_parent/prod` | Production-oriented environment entry point |
| `modules_child/01_azurerm_resource_group` | Resource Group child |
| `modules_child/02_azurerm_virtual_network` | Virtual Network child |
| `modules_child/03_azurerm_subnet` | Subnet child |
| `modules_child/04_azurerm_public_ip` | Public IP child |
| `modules_child/05_azurerm_network_interface_card` | NIC child |
| `modules_child/06_azurerm_virtual_machine` | Linux VM child |
| `modules_child/07_...` through `13_...` | NSG, NAT, identity, Key Vault, monitoring, storage, and Application Gateway children |
| `main.tf` | Parent module that calls children in dependency order |
| `variables.tf` | Allowed inputs for the parent module |
| `providers.tf` | AzureRM provider |
| `backend.tf` | Commented remote-state example |

All `.tf` files in one directory are a single Terraform root.

## Resource folder structure

| File | Resources it manages |
| --- | --- |
| `locals.tf` | Shared resource-name prefix and common tags |
| `networking.tf` | Resource Group, VNet, subnets, NSGs, public IP, and NAT Gateway |
| `security.tf` | Managed identity, Key Vault access policy, and WAF policy |
| `compute.tf` | Application Gateway and private Linux VM network interface/VM |
| `monitoring.tf` | Log Analytics Workspace |
| `storage.tf` | Storage Account |
| `data.tf` | Azure subscription, tenant, and client configuration lookups |

Simple resource meanings:

- **Resource Group**: a container that keeps related Azure resources together.
- **Virtual Network**: the private Azure address space.
- **Subnet**: a smaller section of the Virtual Network.
- **NSG**: a firewall attached to a subnet or network interface.
- **NAT Gateway**: lets private servers use a controlled internet exit.
- **Application Gateway**: receives public HTTPS traffic and sends it to the application.
- **WAF**: blocks common dangerous web requests.
- **Linux VM**: the private application server.
- **Managed identity**: a cloud identity used by a resource without passwords.
- **Key Vault**: securely stores certificates and secrets.
- **Log Analytics**: stores and searches central logs.
- **Storage Account**: stores files and approved diagnostic data.

## 3. Install tools

Install:

- Terraform 1.16 or newer.
- Azure CLI.

Check the tools:

```powershell
terraform version
az version
```

Sign in and choose a subscription:

```powershell
az login
az account show --output table
az account set --subscription "YOUR_SUBSCRIPTION_ID"
```

Your identity needs permission to create Resource Groups, VNets, NSGs,
Application Gateway, public IPs, NAT Gateway, VM resources, Key Vault,
Log Analytics, Storage, and managed identities.

## 4. Create an SSH public key

The VM does not have a public IP and password login is disabled.

```powershell
ssh-keygen -t ed25519 -f "$env:USERPROFILE\.ssh\azure-monolith"
Get-Content "$env:USERPROFILE\.ssh\azure-monolith.pub"
```

Keep the private key on your computer. Copy only the public key line.

## 5. Import a PFX certificate

Application Gateway needs an existing PFX certificate in Azure Key Vault.
This deployment expects a **versionless secret URI**.

The minimum sequence is:

1. Create a Key Vault.
2. Import a real PFX certificate.
3. Copy the secret URI.
4. Add the URI to the environment variable file.

Use the Azure portal or approved IaC/process for the certificate. Never commit
the PFX file or its password.

Example secret URI format:

```text
https://YOUR-VAULT-NAME.vault.azure.net/secrets/YOUR-CERTIFICATE-NAME/
```

The value must end in the certificate secret name and `/`, with no secret
version.

## 6. Create the dev variable file

```powershell
cd 15-Enterprise-Project-Infra-Code\Monolythic_Infra_Landing_Zone\azurerm
Copy-Item env_parent\dev\terraform.tfvars.example env_parent\dev\terraform.tfvars
```

Edit `env_parent/dev/terraform.tfvars`:

```hcl
admin_ssh_public_key = "ssh-ed25519 YOUR_PUBLIC_KEY"
app_gateway_certificate_secret_id =
  "https://YOUR-VAULT-NAME.vault.azure.net/secrets/YOUR-CERTIFICATE-NAME/"
```

Do not commit this file if it contains organization-specific values.

## 7. Plan the dev environment

Run:

```powershell
terraform fmt -recursive

terraform -chdir=env_parent/dev init
terraform -chdir=env_parent/dev validate
terraform -chdir=env_parent/dev plan
```

The plan shows changes only. It does not approve or deploy resources.

Review:

- Subscription and region
- Resource names
- CIDR ranges
- VM size
- Public IP
- Key Vault secret URI
- Replacements and deletions
- Estimated cost

Repeat with `qa` or `prod` only after changing their environment variable
files and reviewing the result.

## 8. Environment defaults

| Environment | Region | VM | Gateway scale | Storage |
| --- | --- | --- | --- | --- |
| dev | `eastus` | `Standard_B2s` | 1 to 2 | LRS |
| qa | `eastus` | `Standard_D2s_v5` | 1 to 3 | LRS |
| prod | `eastus` | `Standard_D2s_v5` | 2 to 10 | GRS |

The VM is currently one instance in every environment. Application Gateway
autoscaling does not add VM instances. Production therefore needs VM scale set
or an equivalent HA design before the platform is considered highly available.

## 9. State and production use

The environments use local state by default. Local state is not team-safe.

Before team or production use:

1. Create a private Azure Storage Account for state.
2. Enable versioning and soft delete.
3. Restrict state access with Azure RBAC.
4. Use a separate state key for every environment.
5. Configure `backend.tf` and migrate state carefully.
6. Never commit state or certificate private values.

## 10. Important understanding

- The data subnet is only a network boundary; no Azure SQL or Redis is created.
- The management subnet is only a network boundary; no Bastion host is created.
- Log Analytics is created, but resource diagnostic settings must be configured
  and tested.
- No database backup or DR system is created.
- No alert rules or action group is created.
- NAT Gateway, Application Gateway, VM, Log Analytics, Storage, public IP, and
  data transfer can cost money.
- Production must use approved OIDC/WIF authentication and CI/CD approvals.

## 11. Common problems

| Problem | What to do |
| --- | --- |
| Certificate secret URI is invalid | Confirm the vault, secret name, and versionless URI |
| SSH key validation fails | Paste one complete valid OpenSSH public key |
| Resource provider or SKU unavailable | Change to an approved region or VM/Gateway SKU |
| State is locked | Find and stop the conflicting Terraform process |
| Subnet CIDR conflict | Use a non-overlapping network range |
| Plan wants unexpected replacements | Stop and review the plan with the infrastructure owner |
