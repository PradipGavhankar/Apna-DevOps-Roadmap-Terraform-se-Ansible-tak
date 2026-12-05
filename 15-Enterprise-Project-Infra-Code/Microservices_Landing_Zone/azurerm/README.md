# Azure माइक्रोसर्विस लैंडिंग ज़ोन

## बनाए जाने वाले संसाधन

| क्रमांक | मॉड्यूल | मुख्य संसाधन |
| --- | --- | --- |
| 01 | Resource Group | Environment resource container |
| 02 | Virtual Network | निजी Azure network |
| 03 | Subnet | AKS node subnet |
| 04 | Managed Identity | AKS cluster identity |
| 05 | Container Registry | Premium private container registry |
| 06 | Key Vault | 90-day soft delete और purge protection |
| 07 | Log Analytics | AKS और operations logs |
| 08 | AKS | private cluster, autoscaling और ACR integration |

## सुरक्षा

- Private AKS control plane।
- Azure Policy और workload identity सक्षम।
- OIDC issuer सक्षम।
- System and workload managed node pool।
- Ephemeral OS disks।
- ACR के लिए Kubernetes kubelet की सीमित `AcrPull` भूमिका।
- OMS Agent के माध्यम से centralized logs।
- Production में Azure CNI और private DNS planning आवश्यक।

## environment

| Environment | Node | Default count | VNet |
| --- | --- | --- | --- |
| dev | Standard_D2s_v5 | 2 | 10.60.0.0/16 |
| qa | Standard_D4s_v5 | 3 | 10.61.0.0/16 |
| prod | Standard_D8s_v5 | 3 | 10.62.0.0/16 |

## उपयोग

```powershell
Copy-Item env_parent\dev\terraform.tfvars.example env_parent\dev\terraform.tfvars
terraform -chdir=env_parent/dev init
terraform -chdir=env_parent/dev validate
terraform -chdir=env_parent/dev plan
```
