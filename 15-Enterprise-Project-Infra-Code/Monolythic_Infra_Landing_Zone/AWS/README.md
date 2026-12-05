# AWS Landing Zone: Step-by-Step Guide

This folder creates a simple AWS network and private application platform with
Terraform. It uses the same reusable module for `dev`, `qa`, and `prod`.

## 1. What is created

```text
User
  |
  v
Application Load Balancer + AWS WAF
  |
  v
Private EC2 servers (no public IP)
  |
  v
Data and management subnets (network boundaries only)
```

The code also creates a VPC, two Availability Zones, NAT gateways, security
groups, KMS encryption, CloudWatch logs, VPC Flow Logs, S3 storage, an IAM
role, and an Auto Scaling Group.

> The EC2 servers run a sample Nginx page. They do not contain a real
> production application or a database.

## 2. Folder meaning

| Folder | Why it exists |
| --- | --- |
| `modules_child/01_landing_zone` | Shared numbered child module for every environment |
| `env_parent/dev` | Development environment entry point |
| `env_parent/qa` | QA environment entry point |
| `env_parent/prod` | Production-oriented environment entry point |

## Enterprise child structure

AWS uses `modules_child/01_landing_zone` as the reusable parent-owned child
module. The child module is separated into resource responsibility files:

| File | Responsibility |
| --- | --- |
| `network.tf` | VPC, subnets, routing, NAT, and network security groups |
| `security.tf` | Encryption, secrets, and regional WAF |
| `edge.tf` | Application Load Balancer and listeners |
| `compute.tf` | Launch template and Auto Scaling Group |
| `identity.tf` | IAM roles, instance profile, SSM, and application logs |
| `storage.tf` | Private versioned KMS-encrypted S3 bucket |
| `observability.tf` | CloudWatch groups, delivery policy, and VPC Flow Logs |
| `locals.tf` | Common names and tags |
| `data.tf` | Account, region, partition, AZ, and AMI lookups |

## Resource folder structure

| Folder/file | Resources it manages |
| --- | --- |
| `modules_child/01_landing_zone/network.tf` | VPC, subnets, internet gateway, route tables, routes, Elastic IPs, NAT gateways |
| `modules_child/01_landing_zone/security.tf` | Load-balancer and application security groups, KMS key, Secrets Manager secret, WAF |
| `modules_child/01_landing_zone/edge.tf` | Application Load Balancer, target group, and HTTP/HTTPS listeners |
| `modules_child/01_landing_zone/compute.tf` | EC2 launch template and Auto Scaling Group |
| `modules_child/01_landing_zone/identity.tf` | EC2 instance role, instance profile, SSM and log permissions |
| `modules_child/01_landing_zone/storage.tf` | Versioned private S3 diagnostics bucket and S3 security settings |
| `modules_child/01_landing_zone/observability.tf` | CloudWatch log groups, flow-log role, and VPC Flow Logs |
| `modules_child/01_landing_zone/locals.tf` | Shared names, tags, AZ selection, and subnet mapping |
| `modules_child/01_landing_zone/data.tf` | AWS account, region, partition, AZ, and AMI lookups |

Resource meanings for a beginner:

- **VPC**: the private address space for the environment.
- **Subnet**: a smaller section of the VPC.
- **NAT Gateway**: lets private servers download updates without public IP addresses.
- **Security Group**: a firewall for AWS resources.
- **ALB**: receives web traffic and sends it to healthy servers.
- **WAF**: filters common dangerous web requests.
- **EC2**: the virtual server.
- **Auto Scaling Group**: keeps the requested number of EC2 servers running.
- **IAM**: controls permissions for AWS resources.
- **KMS**: creates and protects encryption keys.
- **S3**: private encrypted object storage.
- **CloudWatch**: stores logs and metrics.

## 3. Install the tools

Install:

1. [Terraform](https://developer.hashicorp.com/terraform/install) 1.9 or newer.
2. [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html).

Open PowerShell and check both tools:

```powershell
terraform version
aws --version
```

Sign in to AWS and confirm the account:

```powershell
aws configure
aws sts get-caller-identity
```

## 4. Prepare one required certificate

Before planning, create or import an issued TLS certificate in AWS Certificate
Manager (ACM) for the same AWS region. Record its ARN, for example:

```text
arn:aws:acm:us-east-1:123456789012:certificate/example-certificate-id
```

Do not use a placeholder ARN.

## 5. Choose an environment

| Environment | Instance | ASG size | NAT | VPC |
| --- | --- | --- | --- | --- |
| dev | `t3.micro` | 1 to 2 | One shared NAT | `10.20.0.0/16` |
| qa | `t3.small` | 2 to 3 | One shared NAT | `10.30.0.0/16` |
| prod | `t3.medium` | 2 to 6 | One NAT per AZ | `10.40.0.0/16` |

The following example uses `dev`. Repeat the commands with `qa` or `prod`
only after reviewing the environment values.

## 6. Create a local variable file

Copy the example:

```powershell
cd 15-Enterprise-Project-Infra-Code\Monolythic_Infra_Landing_Zone\AWS
Copy-Item env_parent\dev\terraform.tfvars.example env_parent\dev\terraform.tfvars
```

Open `env_parent/dev/terraform.tfvars` and replace
`REPLACE_WITH_REAL_ACM_CERTIFICATE_ARN` with the ARN you prepared.

Never commit this file or AWS credentials.

## 7. Run Terraform safely

```powershell
terraform fmt -recursive

terraform -chdir=environments/dev init
terraform -chdir=environments/dev validate
terraform -chdir=environments/dev plan
```

The `plan` command only previews changes. Read the complete plan. Stop if
you see unexpected replacements or deletions. Deployment is intentionally
not documented as an automatic next step.

## 8. Important understanding

- State is stored locally by default. Do not share or commit it.
- Production teams must configure an encrypted S3 remote backend with
  DynamoDB locking or an approved equivalent.
- NAT, EC2, ALB, WAF, CloudWatch, S3, KMS, and public IPv4 resources can cost
  money.
- The database subnets do not contain a database.
- The S3 bucket does not automatically receive Application Load Balancer logs.
- ALB DNS and certificate DNS must be connected in Route 53 or another DNS
  provider by the deployment owner.

## 9. Common errors

| Error | Solution |
| --- | --- |
| `No valid credential sources found` | Run `aws configure` or configure an approved AWS role |
| Invalid ACM ARN | Use a real ARN from ACM in the same region as the ALB |
| Terraform state permission denied | Check AWS credentials and folder permissions |
| Unexpected resource replacement | Stop and ask the infrastructure owner to review the plan |
| Plan is not complete | Confirm required variables and AWS service availability |
