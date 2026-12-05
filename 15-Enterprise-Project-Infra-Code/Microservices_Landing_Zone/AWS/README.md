# AWS माइक्रोसर्विस लैंडिंग ज़ोन

## बनाए जाने वाले संसाधन

| क्रमांक | मॉड्यूल | मुख्य संसाधन |
| --- | --- | --- |
| 01 | VPC | VPC, public/private subnets, Internet Gateway, NAT और route tables |
| 02 | KMS | rotating encryption key |
| 03 | IAM | EKS cluster और node managed roles |
| 04 | ECR | immutable, scanned container repositories |
| 05 | CloudWatch | encrypted control-plane log group |
| 06 | EKS | private endpoint cluster और private managed node group |

## सुरक्षा

- EKS public API endpoint बंद है।
- Worker nodes को निजी subnet में रखा गया है।
- Kubernetes secrets के लिए KMS envelope encryption।
- ECR image tagging immutable है और push पर scan होता है।
- EC2 worker nodes के लिए अलग role तथा managed least-privilege policies।
- CloudWatch control-plane logs KMS से encrypted हैं।
- IMDSv2 और private cluster setup की आगे की node hardening ज़रूरी है।

## environment

| Environment | EKS | Node | Desired capacity | VPC |
| --- | --- | --- | --- | --- |
| dev | 1.31 | t3.medium | 2 | 10.50.0.0/16 |
| qa | 1.31 | t3.large | 3 | 10.51.0.0/16 |
| prod | 1.31 | m6i.large | 3 | 10.52.0.0/16 |

## उपयोग

```powershell
Copy-Item env_parent\dev\terraform.tfvars.example env_parent\dev\terraform.tfvars
terraform -chdir=env_parent/dev init
terraform -chdir=env_parent/dev validate
terraform -chdir=env_parent/dev plan
```
