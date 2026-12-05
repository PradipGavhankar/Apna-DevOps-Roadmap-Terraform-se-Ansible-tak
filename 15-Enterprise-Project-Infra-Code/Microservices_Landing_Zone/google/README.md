# Google Cloud माइक्रोसर्विस लैंडिंग ज़ोन

## बनाए जाने वाले संसाधन

| क्रमांक | मॉड्यूल | मुख्य संसाधन |
| --- | --- | --- |
| 01 | VPC | Custom VPC और node/pod/service CIDRs |
| 02 | NAT और firewall | Cloud NAT और IAP firewall |
| 03 | Runtime Identity | GKE node service account |
| 04 | KMS | 90-day key rotation |
| 05 | Artifact Registry | Immutable Docker repository |
| 06 | GKE | private nodes, Workload Identity, CMEK, autoscaling |

## सुरक्षा

- GKE nodes बिना public IP के।
- Master endpoint public IP रहे सकता है, लेकिन organization policy इसे private बना सकती है।
- Workload Identity pods को workload-specific identity देती है।
- Shielded nodes और secure boot।
- Network policy और Advanced Datapath।
- KMS के साथ application data और secret encryption foundation।
- Artifact Registry immutable tags और cleanup policy।

## environment

| Environment | Machine | Default count | VPC |
| --- | --- | --- | --- |
| dev | e2-standard-4 | 2 | 10.70.0.0/20 |
| qa | e2-standard-4 | 3 | 10.73.0.0/20 |
| prod | e2-standard-8 | 3 | 10.76.0.0/20 |

## उपयोग

```powershell
Copy-Item env_parent\dev\terraform.tfvars.example env_parent\dev\terraform.tfvars
terraform -chdir=env_parent/dev init
terraform -chdir=env_parent/dev validate
terraform -chdir=env_parent/dev plan
```
