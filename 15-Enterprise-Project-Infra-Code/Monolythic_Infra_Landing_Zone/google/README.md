# Google Cloud Landing Zone: Step-by-Step Guide

This folder creates a private Google Compute application platform behind a
global HTTPS load balancer.

## 1. What is created

```text
Public DNS name
      |
      v
Global HTTPS Load Balancer + Cloud Armor
      |
      v
Private Managed Instance Group
      |
      v
VPC, subnets, Cloud NAT, logging, KMS, Storage, and Secret Manager
```

The VMs use a sample Nginx page. Replace the startup image and script with the
real application before production use.

## 2. Folder meaning

| Folder | Purpose |
| --- | --- |
| `modules_child/01_network` | VPC, subnets, NAT, firewall |
| `modules_child/02_application` | Private MIG and autoscaler |
| `modules_child/03_edge` | Load balancer, TLS, Cloud Armor |
| `modules_child/04_foundation` | Logging, KMS, bucket, secret |
| `env_parent/dev`, `env_parent/qa`, `env_parent/prod` | Separate environment entry points and states |

## Resource folder structure

| Folder/file | Resources it manages |
| --- | --- |
| `modules_child/05_vpc_subnets` | Custom VPC and private application, data, and management subnets |
| `modules_child/06_router_nat` | Cloud Router and Cloud NAT |
| `modules_child/07_firewall` | Load-balancer, IAP, DNS, web, and deny-other firewall rules |
| `modules_child/08_runtime_identity` | Runtime service account and least-privilege IAM roles |
| `modules_child/09_compute` | Shielded instance template, regional MIG, health check, and autoscaler |
| `modules_child/10_waf` | Cloud Armor WAF policy |
| `modules_child/11_load_balancer` | Managed certificate, HTTPS/HTTP proxies, IP, forwarding rules, and backend service |
| `modules_child/12_kms` | KMS key ring, crypto key, rotation, and service identities |
| `modules_child/13_artifact_storage` | Private versioned CMEK artifact bucket |
| `modules_child/14_secret_manager` | Empty CMEK application secret |
| `modules_child/15_logging` | Regional operations logging bucket, sink, and writer identity |

Simple resource meanings:

- **VPC**: the private Google Cloud network.
- **Subnet**: a smaller network area for application, data, or operations.
- **Cloud NAT**: gives private VMs controlled internet egress.
- **Firewall**: permits or blocks network traffic.
- **MIG**: keeps a group of private virtual machines running.
- **Health check**: asks whether an instance is ready for traffic.
- **Autoscaler**: adds or removes instances according to use.
- **Cloud Armor**: filters dangerous web traffic.
- **Load balancer**: receives public traffic and chooses a healthy VM.
- **Managed certificate**: proves HTTPS identity for controlled domain names.
- **KMS**: protects data with encryption keys.
- **Cloud Storage**: stores private artifacts.
- **Secret Manager**: stores application secrets.
- **Cloud Logging**: collects operational logs.

## 3. Install tools

Install Terraform 1.9 or newer and the Google Cloud CLI.

```powershell
terraform version
gcloud --version
gcloud auth application-default login
gcloud auth login
```

Select an existing project that has billing enabled:

```powershell
gcloud projects list
gcloud config set project YOUR_PROJECT_ID
```

Your account needs permission to enable APIs and create Compute, IAM, Logging,
KMS, Storage, and Secret Manager resources.

## 4. Prepare three values

1. `project_id`: an existing billing-enabled Google Cloud project.
2. `certificate_domains`: public domain names that you control.
3. `artifact_bucket_name`: a globally unique bucket name.

Example bucket names must be unique worldwide, for example:

```text
my-company-monolith-dev-artifacts-2026
```

## 5. Choose environment settings

| Environment | Region | App subnet | Machine | MIG |
| --- | --- | --- | --- | --- |
| dev | `us-central1` | `10.20.0.0/20` | `e2-small` | 2 to 4 |
| qa | `us-central1` | `10.30.0.0/20` | `e2-medium` | 2 to 6 |
| prod | `us-central1` | `10.40.0.0/20` | `e2-standard-2` | 3 to 12 |

## 6. Create the local variable file

```powershell
cd 15-Enterprise-Project-Infra-Code\Monolythic_Infra_Landing_Zone\google
Copy-Item env_parent\dev\terraform.tfvars.example env_parent\dev\terraform.tfvars
```

Edit `env_parent/dev/terraform.tfvars` and replace:

- `YOUR_PROJECT_ID`
- `app.example.com`
- `YOUR_GLOBALLY_UNIQUE_BUCKET_NAME`

Do not commit this file if it contains organization-specific values.

## 7. Plan dev

```powershell
terraform fmt -recursive

terraform -chdir=env_parent/dev init
terraform -chdir=env_parent/dev validate
terraform -chdir=env_parent/dev plan
```

Plan creates no resources. It only shows the resources Terraform may create.
Repeat for `qa` or `prod` after reviewing their variables.

## 8. After approved deployment

Get the public address:

```powershell
terraform -chdir=env_parent/dev output load_balancer_ipv4
```

Create an A record for each certificate domain. The record must point to this
address. Google Managed TLS can take time to become active after DNS is correct.

## 9. Important understanding

- State is local. Configure an encrypted GCS remote backend before team use.
- Cloud NAT, load balancing, VMs, logging, Storage, KMS, and egress can cost money.
- No database or cache is created.
- The Secret Manager secret is empty.
- VMs have no public IP; SSH should use IAP and OS Login.
- Public DNS must be ready for the Google-managed certificate.
