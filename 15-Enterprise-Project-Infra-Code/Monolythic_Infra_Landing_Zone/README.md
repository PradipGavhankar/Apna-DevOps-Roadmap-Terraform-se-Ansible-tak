# Monolithic Landing Zone | AWS, Azure and Google Cloud

**Purpose:** production-minded infrastructure foundation for a centralized
monolithic application, implemented with Terraform for three cloud providers.

## Enterprise parent-child folder design

- Every provider uses `env_parent/<environment>/` for environment entry points.
- Every provider uses `modules_child/<numbered-module>/` for reusable modules.
- AWS uses a reusable numbered landing-zone child with responsibility files.
- Google Cloud uses numbered children 05–15 from VPC through logging.
- Azure reserves `modules_child/` for numbered Azure child modules while its
  existing shared root is preserved during migration.

## Quick start for beginners

Choose one cloud, open its provider README, and work in `dev` first:

- [AWS setup](./AWS/README.md)
- [Azure setup](./azurerm/README.md)
- [Google Cloud setup](./google/README.md)

Copy the provider's `terraform.tfvars.example` before planning, replace every
example value with a real approved value, and never commit `terraform.tfvars`.

> **Production-readiness statement:** This repository is a strong starting
> foundation, not a claim that a workload is approved or ready for production.
> The Terraform creates real cloud resources, but it does not create the
> application, database, full operations process, or every organization-specific
> control. Close the production gates in this document, review the exact plan,
> and get the relevant platform/security approvals before applying it.
> Terraform code has not been applied or validated against your cloud accounts
> as part of writing this document.

## 1. Simple overview

Monolithic ka matlab hai application ke main business features ek coordinated
application/release ke roop mein run hote hain. Iska matlab yeh **nahi** hai
ki network flat hona chahiye. Is design mein public traffic ek controlled edge
par aata hai, phir private application compute tak jaata hai. Data aur
management ke liye alag network segments rakhe gaye hain.

Typical request flow:

```text
Customer/browser
      |
      | HTTPS
      v
Cloud load balancer + WAF
      |
      | private backend traffic
      v
Private application compute
      |
      +----> Database/cache (not provisioned in these Terraform stacks)
      +----> Secret, logging and other cloud services
```

Current VM/instance startup scripts install a small Nginx health/demo page.
Yeh production business application nahi hai. A real deployment should use a
reviewed application image and a controlled release/rollback pipeline.

## 2. Repository map

| Path | Role |
| --- | --- |
| `AWS/` | Shared landing-zone module plus independent `dev`, `qa`, and `prod` roots. See [AWS README](./AWS/README.md). |
| `azurerm/` | Shared Azure root module plus independent `dev`, `qa`, and `prod` roots. See [Azure README](./azurerm/README.md). |
| `google/` | Shared network, application, edge, and foundation modules plus independent `dev`, `qa`, and `prod` roots. See [Google Cloud README](./google/README.md). |

Each environment directory is a separate Terraform root. Initialize and plan
from that environment root, not from the shared parent directory. Each root
normally manages a separate state.

## 3. What is actually implemented

नीचे दिए गए मुख्य resources और तीनों cloud की तुलना इस directory में उपलब्ध
implementation को स्पष्ट रूप से दिखाती है:

| Capability | AWS | Microsoft Azure | Google Cloud |
| --- | --- | --- | --- |
| Network | VPC with ingress, application, data, and management subnets across two AZs; NAT egress for app subnets. | Resource Group, VNet, frontend, application, data, management, and dedicated Application Gateway subnets; NAT Gateway for app egress. | Custom VPC with regional application, data, and management subnets; Cloud Router/NAT. Global load balancer is outside the subnet. |
| Public edge | Internet-facing Application Load Balancer, AWS WAF, HTTP-to-HTTPS redirect. | WAF_v2 Application Gateway, OWASP managed rules, HTTP-to-HTTPS redirect. | Global external managed HTTPS load balancer, Cloud Armor, HTTP-to-HTTPS redirect. |
| TLS | Must provide an existing, issued ACM certificate in the ALB region. | Must provide an existing PFX certificate as a Key Vault secret. | Terraform creates a Google-managed certificate; public DNS must point each certificate name to the output IP before it becomes active. |
| App compute | Private EC2 Auto Scaling Group across two AZs; sample Nginx/CloudWatch agent bootstrap. | One private Linux VM per environment; sample Nginx cloud-init. Application Gateway autoscaling does not scale this VM. | Private regional Managed Instance Group across up to two zones, CPU autoscaler and health-based autohealing; sample Nginx/Ops agent bootstrap. |
| Identity | EC2 instance profile for SSM and application log delivery; no public IP or SSH key. | User-assigned identity is used by Application Gateway to read its certificate. VM login requires an SSH public key, but no public VM IP or admin jump path is provisioned. | Dedicated runtime service account with log/metric writer roles; OS Login and IAP settings are enabled. Human access grants must be arranged separately. |
| Logs and storage | Encrypted CloudWatch log groups and VPC Flow Logs; private, versioned, KMS-encrypted S3 bucket. The S3 bucket is not connected as the ALB access-log destination. | Log Analytics Workspace, VM boot diagnostics, and a Storage Account. Resource diagnostic routing is not configured. | Project log sink and regional Logging bucket, VM Cloud Ops agent, and private CMEK-encrypted artifact bucket with retention. |
| Data services | No database or cache; data subnets only. | No database or cache; data subnet only. | No database or cache; data subnet only. |

**महत्वपूर्ण:** सबनेट या खाली secret resource बनने का अर्थ database, secret value,
cache या management application बनने से नहीं है। नीचे दी गई स्थिति और उत्पादन
गैप को ध्यान से पढ़ें।

## 3.1 AWS में बनाए गए resources

| Resource | बनाया गया काम | सुरक्षा या संचालन |
| --- | --- | --- |
| `aws_vpc` | Environment का अलग निजी network | DNS support और hostnames सक्रिय हैं |
| `aws_internet_gateway` | Ingress subnet को internet देता है | निजी application को सीधा public IP नहीं मिलता |
| `aws_subnet` | Ingress, application, database और management subnet बनाता है | प्रत्येक tier दो AZ में रखा गया है |
| Route table और route | Public traffic तथा NAT internet route नियंत्रित करते हैं | Database और management केवल VPC-local मार्ग रखते हैं |
| `aws_eip` और `aws_nat_gateway` | Private application की सुरक्षित बाहरी connectivity | Dev/QA में shared NAT, Prod में प्रति AZ NAT |
| Security groups | ALB और EC2 के बीच traffic सीमित करते हैं | केवल ALB का application HTTP traffic स्वीकार है |
| `aws_lb` और target/listeners | Public Application Load Balancer देता है | HTTP को HTTPS पर redirect करता है |
| `aws_wafv2_web_acl` | Managed common web rules लागू करता है | WAF logs और metrics CloudWatch में जाते हैं |
| ACM certificate | बाहरी उपयोग से पहले जारी certificate लेना जरूरी है | Certificate ARN source code में नहीं रखा जाता |
| Launch template और ASG | Private EC2 को scalable रखता है | कोई public IP नहीं, IMDSv2 अनिवार्य |
| EC2 IAM role/profile | SSM और CloudWatch logs की सीमित अनुमति | Long-lived access key नहीं बनाया जाता |
| KMS और alias | Logs, S3 और Secrets Manager encryption | Key rotation सक्रिय |
| Secrets Manager secret | खाली application secret container | Secret value अलग approved workflow से देना है |
| Private S3 bucket | Versioned diagnostic storage | Public access ब्लॉक, ownership और encryption सक्रिय |
| CloudWatch groups | WAF, nginx और VPC flow logs रखते हैं | Retention और KMS encryption लागू |
| VPC Flow Logs | VPC traffic auditing करता है | Flow-log IAM role अलग उपयोग होता है |

## 3.2 AzureRM में बनाए गए resources

| Child module | Resource | बनाया गया काम |
| --- | --- | --- |
| `01_azurerm_resource_group` | Resource Group | सभी environment resources का container |
| `02_azurerm_virtual_network` | Virtual Network | निजी network boundary |
| `03_azurerm_subnet` | Frontend, application, data, management और gateway subnet | Network tiers अलग करता है |
| `04_azurerm_public_ip` | NAT और Application Gateway public IP | Static Standard public IP |
| `05_azurerm_network_interface_card` | Linux VM network interface | Private application IP |
| `06_azurerm_virtual_machine` | Linux virtual machine | Private Nginx demo backend |
| `07_azurerm_network_security_groups` | App Gateway और application NSG | Inbound traffic सीमित करता है |
| `08_azurerm_nat_gateway` | Application subnet egress | VM को public IP के बिना outbound access |
| `09_azurerm_managed_identity` | Application Gateway managed identity | Certificate Vault access के लिए |
| `10_azurerm_key_vault` | Certificate और secret vault | Purge protection तथा access policy |
| `11_azurerm_log_analytics` | Central log workspace | 30 दिन retention |
| `12_azurerm_storage_account` | Encrypted storage foundation | Dev/QA में LRS, Prod में GRS |
| `13_azurerm_application_gateway` | WAF_v2 application gateway | HTTPS listener और HTTP redirect |

## 3.3 Google Cloud में बनाए गए resources

| Child module | Resource | बनाया गया काम |
| --- | --- | --- |
| `05_vpc_subnets` | Custom VPC और तीन regional subnet | Application, data और management separation |
| `06_router_nat` | Cloud Router और Cloud NAT | Private VM की सुरक्षित outbound connectivity |
| `07_firewall` | VPC firewall rules | LB/IAP इनबाउंड और DNS/HTTP/HTTPS outbound |
| `08_runtime_identity` | Runtime service account | Cloud Logging और Monitoring permissions |
| `09_compute` | Shielded instance template, health check, MIG और autoscaler | Regional private application compute |
| `10_waf` | Cloud Armor security policy | SQLi, XSS और LFI protection |
| `11_load_balancer` | Global HTTPS LB, certificate, URL maps और proxies | Public HTTPS तथा HTTP redirect |
| `12_kms` | KMS ring और crypto key | 90 दिन key rotation |
| `13_artifact_storage` | Private uniform-access GCS bucket | Versioning, retention और CMEK encryption |
| `14_secret_manager` | Application secret container | कोई secret value स्वचालित नहीं बनाया गया |
| `15_logging` | Regional Logging bucket और project sink | GCE तथा subnet logs का central collection |

## 3.4 तीनों clouds का सरल comparison

| क्षमता | AWS | AzureRM | Google Cloud |
| --- | --- | --- | --- |
| Private network | VPC, चार tier, दो AZ | VNet, पांच subnet | Custom VPC, तीन regional subnet |
| Public entry | Application Load Balancer | Application Gateway WAF_v2 | Global external HTTPS Load Balancer |
| Web security | AWS Managed WAF | OWASP 3.2 WAF policy | Cloud Armor SQLi/XSS/LFI |
| TLS | Existing ACM certificate | Existing Key Vault PFX secret | Google-managed certificate और public DNS |
| Application compute | EC2 ASG across two AZ | एक Linux VM, कोई VMSS नहीं | Regional MIG across zones |
| Scaling | ASG capacity, scaling policy production gap | Gateway scale, VM नहीं scale होता | CPU autoscaler और autoheal |
| Secret identity | Secrets Manager plus EC2 IAM role | Key Vault और user-assigned identity | Secret Manager और runtime service account |
| Encryption | KMS for logs/S3/secrets | Azure encryption और Key Vault/Purge protection | CMEK and 90-day key rotation |
| Central logs | CloudWatch and VPC Flow Logs | Log Analytics workspace | Cloud Logging bucket and sink |
| Database/cache | नहीं बनाया गया | नहीं बनाया गया | नहीं बनाया गया |
| DNS/DR/alerts | नहीं बनाया गया | नहीं बनाया गया | नहीं बनाया गया |

## 3.5 क्या production-ready नहीं है

यह repository production-oriented है, पूरी production application नहीं।
Deploy करने से पहले कम से कम ये कार्य पूरे करें:

- Remote state, state locking, encryption और recovery configure करें।
- Real database, cache, private DNS, backup और cross-region DR जोड़ें।
- Azure VMSS या comparable HA compute दें।
- AWS ASG CPU/target scaling policy और production observability alert दें।
- Alert channels, dashboards, audit-log routing और incident response जोड़ें।
- Certificate/secret renewal, DNS ownership और WAF false-positive tuning करें।
- Organization policies, Defender/GuardDuty/SCC controls और compliance evidence जोड़ें।
- Budget, quota, cost alerts, disaster recovery test और cleanup process लागू करें।

## 4. Environment defaults

These are code defaults, not a recommendation to use the same sizing in every
real workload. Confirm region availability, quotas, workload sizing, resilience
objectives, and cost before changing or applying them.

| Cloud / environment | Region | App compute defaults | Scaling / resilience defaults | Network / storage notes |
| --- | --- | --- | --- | --- |
| AWS dev | `us-east-1` | `t3.micro`, ASG min/desired/max `1/1/2` | Two AZ subnets; a single shared NAT Gateway | VPC `10.20.0.0/16` |
| AWS qa | `us-east-1` | `t3.small`, `2/2/3` | Two AZ subnets; a single shared NAT Gateway | VPC `10.30.0.0/16` |
| AWS prod | `us-east-1` | `t3.medium`, `2/2/6` | Two AZ subnets; one NAT Gateway per AZ; ALB deletion protection | VPC `10.40.0.0/16` |
| Azure dev | `eastus` | One `Standard_B2s` Linux VM | WAF_v2 Application Gateway autoscale `1–2`; backend remains one VM | Storage replication LRS |
| Azure qa | `eastus` | One `Standard_D2s_v5` Linux VM | WAF_v2 Application Gateway autoscale `1–3`; backend remains one VM | Storage replication LRS |
| Azure prod | `eastus` | One `Standard_D2s_v5` Linux VM | WAF_v2 Application Gateway autoscale `2–10`; backend remains one VM | Storage replication GRS |
| Google dev | `us-central1` | `e2-small`; minimum/maximum MIG `2/4` | Regional MIG across up to two zones; CPU autoscaler | App subnet `10.20.0.0/20`; data `10.20.16.0/20`; management `10.20.32.0/20` |
| Google qa | `us-central1` | `e2-medium`; `2/6` | Regional MIG across up to two zones; CPU autoscaler | App subnet `10.30.0.0/20`; data `10.30.16.0/20`; management `10.30.32.0/20` |
| Google prod | `us-central1` | `e2-standard-2`; `3/12` | Regional MIG across up to two zones; CPU autoscaler | App subnet `10.40.0.0/20`; data `10.40.16.0/20`; management `10.40.32.0/20`; 90-day log retention |

AWS `single` NAT saves cost but creates a zonal egress dependency. Azure currently
has a single backend VM in every environment, so the application tier is not
highly available even when its Application Gateway scales out. Review these
trade-offs against the service's availability target.

## 5. Production gates before the first real deployment

Treat these as go-live requirements, not optional polish. Record the decision,
owner, and evidence in your normal change process.

| Gate | Current code status | Production action |
| --- | --- | --- |
| Terraform state | All provider environment roots use local state by default. Azure's sample backend block is commented out. | Configure a secure remote backend per environment with encryption, locking, restricted access, versioning/backup, recovery procedure, and audit logs. Do not commit state or plan files. |
| Environment/account isolation | Separate Terraform roots exist, but the code does not create cloud accounts, subscriptions, or projects. | Confirm which cloud account/subscription/project each root targets; use separate production identity and approval boundaries. |
| Application deployment | Bootstrap installs demo Nginx; there is no business application release pipeline. | Build/scanning/signing process for immutable images, secret injection, staged rollout, rollback, and ownership. |
| Application availability | AWS has an ASG but no scaling policy and dev permits one node. Azure has one VM. Google has a regional MIG/autoscaler. | Meet the workload's availability/SLO target; add or tune scale-out, health checks, capacity reservation, and failure testing where needed. |
| Database and cache | No provider deploys a database or cache. Data subnets are network segments only. | Select managed services; design private access/DNS, HA, encryption, backup, restore, patching, failover, and RPO/RTO. |
| Network and admin access | No end-to-end enterprise connectivity or admin jump service is provisioned. | Validate CIDRs, private DNS, VPN/interconnect, egress allowlists, subnet NSGs/firewalls, privileged access, and break-glass procedures. Test that required admin access works without opening public SSH. |
| Identity and secrets | Empty secret containers exist in AWS/GCP; Azure expects an existing Key Vault PFX. | Review least-privilege deployer/runtime roles, certificate and secret rotation, access reviews, audit logs, and delivery to the application. Never commit credentials or secret values. |
| Logging and alerting | Some log collection exists, but alerts are not configured; Azure resource diagnostic routing is not configured. | Define SLO dashboards, actionable alerts, notification ownership, audit/security log retention, redaction, and incident runbooks. Test a notification end-to-end. |
| Backup and disaster recovery | No complete application/data backup or tested regional recovery plan is included. | Agree RPO/RTO, implement backups/replication, and regularly test restore and failover—including key and DNS dependencies. |
| Security controls | WAF, network rules, encryption, and some identity controls exist; organization-wide policy/compliance is outside these stacks. | Tune WAF using representative traffic; run code/IaC/image scans; apply cloud guardrails; review exposure, patching, vulnerability response, and compliance evidence. |
| Lifecycle protection | AWS production ALB deletion protection is enabled; Azure Resource Group/storage `prevent_destroy` is false; Google artifact bucket is non-force-destroy. | Add appropriate deletion/retention protection, controlled break-glass changes, and a tested decommission procedure. Verify provider-specific deletion and recovery behavior. |
| Cost and quota | Cloud resources incur ongoing charges; no budget/alert policy is created here. | Estimate regional compute, gateway/WAF, NAT, public IP, storage, logging, and egress costs; set budgets/alerts and check quotas before approval. |
| Change governance | Terraform plan is the review artifact; no CI/CD approval workflow is included. | Require peer-reviewed plan, automated policy/security checks, environment-specific approval, protected state, and an auditable apply identity. |

## 6. Prerequisites and safe Terraform workflow

Install a Terraform version that satisfies the selected root's `required_version`,
the matching cloud CLI, and approved cloud credentials. Confirm that your
identity has only the permissions required for the planned resources. Keep
provider lock files under source control and review provider upgrades.

For each command below, replace placeholders with values belonging to your
organization. Store environment inputs in an untracked, access-controlled
`terraform.tfvars` in that environment root, or use your approved secrets
injection method. Do not put private keys, credentials, or production secrets
in this README or a committed tfvars file.

### AWS

```powershell
Set-Location .\AWS
terraform fmt -recursive
terraform -chdir=env_parent\dev init
terraform -chdir=env_parent\dev validate
terraform -chdir=env_parent\dev plan
```

Repeat `init`, `validate`, and `plan` from `env_parent\qa` and
`env_parent\prod` using the corresponding `-chdir` path. Provide a real,
issued ACM certificate ARN in the same region as the ALB; the required
`acm_certificate_arn` input has no deployable placeholder. Review the plan for
NAT cost, AZs, instance capacity, CIDRs, and certificate before approval.

### Microsoft Azure

```powershell
Set-Location .\azurerm
terraform fmt -recursive
terraform -chdir=env_parent\dev init
terraform -chdir=env_parent\dev validate
terraform -chdir=env_parent\dev plan
```

Repeat for `qa` and `prod`. Each environment root requires an OpenSSH public key
and a versionless Key Vault secret URI for an already imported PFX certificate.
Supply these through that environment's untracked tfvars or an approved
environment-variable/secret mechanism. The `terraform.tfvars` at
`azurerm\` is not automatically loaded when Terraform runs from a
nested environment root. Confirm that the selected Azure region supports the
requested VM and Application Gateway SKUs.

### Google Cloud

```powershell
Set-Location .\google
terraform fmt -recursive
terraform -chdir=env_parent\dev init
terraform -chdir=env_parent\dev validate
terraform -chdir=env_parent\dev plan `
  -var="project_id=YOUR_EXISTING_BILLING_ENABLED_PROJECT" `
  -var='certificate_domains=["app.your-real-domain.example"]' `
  -var="artifact_bucket_name=YOUR_GLOBALLY_UNIQUE_BUCKET_NAME"
```

Repeat for `qa` and `prod`, using an environment-specific project/prefix and a
globally unique bucket name. Use a public DNS domain you control. After the
approved deployment, point every certificate domain's A record to
`terraform output load_balancer_ipv4`; managed TLS remains pending until
Google can validate the DNS. Confirm API enablement permission, quotas, billing,
regional capacity, and the cost of the global load balancer, NAT, WAF, VMs, and
logging.

### Apply and change controls

`terraform plan` is a preview, not a deployment. Have an authorized reviewer
inspect the saved plan or the exact CI plan output, including replacements and
deletions, cost impact, IAM/network changes, and provider-specific warnings.
Apply only through the organization's approved change pipeline/identity after
the production gates are met. Do not apply all three clouds or environments
from one shared state. A failed or interrupted apply should be diagnosed from
the Terraform output and cloud activity logs before retrying.

## 7. Operational notes

- Terraform files in one directory form one root module even when split across
  multiple `.tf` files. The shared modules are called from independent
  environment roots.
- The AWS S3 bucket is a private diagnostic-storage foundation; ALB access
  logging is not configured to deliver to it.
- Azure's Log Analytics Workspace does not by itself route every resource's
  logs. Add and test the needed Azure Monitor diagnostic settings and alerts.
- AWS and Google Cloud secret resources are empty containers: no secret value
  is created. Azure's Application Gateway certificate secret must exist before
  its plan/apply can complete.
- Google Cloud log and artifact retention, Key Management Service dependencies,
  and Azure Key Vault soft-delete/purge protection can affect cleanup. Never
  remove encryption keys or retained data without checking dependencies and
  recovery requirements.
- Keep state, plan files, private keys, credentials, and production tfvars out
  of source control. Restrict access to CI logs and Terraform state as well.
- Provider READMEs contain provider-specific setup details and should be read
  alongside this overview.

## 8. Meaning of “production-ready”

Production-ready ka matlab sirf Terraform `apply` successful hona nahi hai.
Iska matlab hai ki design approved SLO/security/compliance requirements meet
karta hai, owners and responders assigned hain, recovery tested hai, cost
accepted hai, aur changes safely repeat/rollback kiye ja sakte hain. Is
repository ke code se ek production-oriented base milta hai; final readiness
workload, account configuration, operational controls, and evidence par depend
karti hai.
