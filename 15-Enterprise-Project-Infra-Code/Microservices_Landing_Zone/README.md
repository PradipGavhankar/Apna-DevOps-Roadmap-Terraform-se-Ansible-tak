# माइक्रोसर्विस लैंडिंग ज़ोन | AWS, AzureRM और Google Cloud

यह directory उद्यम-स्तरीय Kubernetes आधारित माइक्रोसर्विस प्लेटफॉर्म के लिए
Terraform parent-child structure देती है। हर provider में अलग
`env_parent/<पर्यावरण>/` entry point और numbered reusable child modules हैं।

## व्यवसाय उद्देश्य

यह landing zone independent microservices की तैनाती के लिए सुरक्षित network,
private container compute, container registry, encryption, centralized logging,
identity और autoscaling foundation देता है। यह application deployment नहीं,
बल्कि application infrastructure platform है।

## architecture

```text
उपयोगकर्ता
  -> सार्वजनिक web load balancer
  -> private Kubernetes workload plane
  -> internal microservice communication
  -> private database/cache/endpoints

सुरक्षा: workload identity, encryption, private endpoints, network firewall
ऑपरेशन: metrics, logs, alerts, registry और state isolation
```

| cloud | Kubernetes platform | container registry | networking foundation |
| --- | --- | --- | --- |
| AWS | Amazon EKS | Amazon ECR | VPC, private/public subnets, NAT |
| Azure | Azure Kubernetes Service | Azure Container Registry | VNet, private subnets, NAT Gateway |
| Google | Google Kubernetes Engine | Google Artifact Registry | VPC, regional subnet, Cloud NAT |

## तीनों clouds का resource comparison

| नियंत्रण | AWS | AzureRM | Google Cloud |
| --- | --- | --- | --- |
| Cluster | EKS | AKS | GKE |
| Registry | ECR | Azure Container Registry Premium | Artifact Registry |
| Private compute | निजी EC2 managed node group | निजी AKS node subnet | निजी GKE nodes |
| Cluster endpoint | private | private | private nodes; configurable control-plane endpoint |
| Workload identity | Pod Identity/IRSA को अलग integrate करना है | Workload Identity और OIDC सक्षम | GKE Workload Identity |
| Encryption | KMS | Key Vault और Azure platform encryption | Cloud KMS और database encryption |
| Registry security | immutable tag और push scan | Premium registry और role isolation | immutable Docker tag और cleanup |
| Central logs | CloudWatch | Log Analytics | Cloud Logging components |
| Autoscaling | node desired size और node max | node pool autoscale | node pool autoscale |
| Network | VPC, NAT, private subnet | VNet और subnet | VPC, secondary ranges, Cloud NAT |

## production gate

- Remote state और state locking।
- Private container registry network और approved image sources।
- Database/cache private services तथा backups।
- Pod network policy और cluster admission policies।
- Workload identity/secret delivery।
- Vulnerability, SBOM और image signing。
- SLO, logs, metrics, alerts और runbooks।
- Cluster, registry और database backup/restore tests।
- Upgrade, patch, certificate और key rotation।
- Multi-AZ या regional disaster recovery।

## directory structure

```text
Microservices_Landing_Zone/
├── README.md
├── AWS/
│   ├── main.tf
│   ├── provider.tf
│   ├── variable.tf
│   ├── modules_child/
│   └── env_parent/{dev,qa,prod}/
├── azurerm/
│   ├── main.tf
│   ├── provider.tf
│   ├── variable.tf
│   ├── modules_child/
│   └── env_parent/{dev,qa,prod}/
└── google/
    ├── main.tf
    ├── provider.tf
    ├── variable.tf
    ├── modules_child/
    └── env_parent/{dev,qa,prod}/
```

## production से पहले ज़रूरी decisions

- अलग dev/QA/prod cloud identity और अलग Terraform state।
- S3/GCS/Azure Storage में encrypted remote state और state locking।
- वास्तविक database, cache, service mesh और private DNS।
- Pod/workload identity और image signing।
- Network policies और private cluster endpoint।
- centralized alerts, dashboards और incident response।
- disaster recovery, backup और restore testing।
- budget, quota और autoscaling policies।

## सुरक्षा standards

- Kubernetes control plane और node group private configuration।
- Managed workload identity या minimal IAM role।
- encrypted Kubernetes secrets और data encryption।
- private container registry या approved network access।
- least-privilege firewall/network policies।
- image vulnerability scanning और immutable release tags।
- EKS/AKS/GKE supported version और regular upgrade process।

## Terraform workflow

```powershell
terraform fmt -recursive
terraform -chdir=AWS/env_parent/dev init
terraform -chdir=AWS/env_parent/dev validate
terraform -chdir=AWS/env_parent/dev plan
```

Azure और Google के लिए उसी pattern में `azurerm` या `google` चुनें।
Plan ही अंतिम preview नहीं है: application security, cost, RBAC, CIDR और
replacement/deletion changes की स्वतंत्र review आवश्यक है।
