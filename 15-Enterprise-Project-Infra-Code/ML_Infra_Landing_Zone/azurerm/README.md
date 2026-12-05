# Azure मशीन अधिगम आधार क्षेत्र

यह Azure में निजी Azure Machine Learning कार्यस्थल और उसके लिए storage, ACR, Key Vault, पहचान, निजी नेटवर्क और संचालन अभिलेख बनाता है। कोई compute cluster, training job, model या online inference endpoint नहीं बनता।

## संसाधन सूची

| क्रमांकित module | बनने वाले संसाधन | काम |
| --- | --- | --- |
| `01_resource_group` | Resource Group | इस वातावरण के संसाधनों को एक जगह रखता है |
| `02_network` | Virtual Network और निजी endpoint Subnet | सेवा निजी सिरों को network में रखता है |
| `03_key_vault` | Key Vault और RSA key | निजी, purge-सुरक्षित, बदलती encryption key |
| `04_identity` | User Assigned Managed Identity और Role Assignment | केवल key vault कुंजी उपयोग का अधिकार |
| `05_data_store` | Storage Account और private blob container | TLS, सार्वजनिक पहुँच बंद, versioning और retention |
| `06_registry` | Premium Azure Container Registry | admin/password login बंद, निजी endpoint के लिए तैयार |
| `07_monitoring` | Log Analytics Workspace और Application Insights | संचालन logs और telemetry destination |
| `08_private_endpoint` | Private Endpoint, Private DNS Zone और VNet link | storage, Key Vault, registry और ML workspace को निजी रूप से जोड़ता है |
| `09_ml_workspace` | Azure Machine Learning Workspace | managed workspace, customer key, managed identity और public access बंद |
| `10_workspace_access` | Storage Blob Data Contributor, AcrPull और Key Vault Secrets User Role Assignment | कार्यस्थल पहचान को केवल जरूरी सेवा पहुँच |

## चलाना

Azure CLI से `az login` करें और `terraform.tfvars.example` की प्रति `terraform.tfvars` बनाएं। Tenant और subscription की जगह अपने मान भरें; कोई secret न रखें। Region, CIDR, DNS और नीति की उपलब्धता जाँचें। repository के मुख्य folder से चलाएँ:

```sh
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone fmt -recursive
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/azurerm/env_parent/dev init -backend=false
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/azurerm/env_parent/dev validate
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/azurerm/env_parent/dev plan
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/azurerm/env_parent/dev destroy
```

`plan` और `destroy` cloud से बात करते हैं। पहले खर्च, role assignment की अनुमति और सभी बदलने या मिटने वाले संसाधन जाँचें; बिना मंजूरी इन्हें न चलाएँ।
## बाकी काम

Private DNS को संगठन की DNS व्यवस्था से जोड़कर जाँचें। निजी Workspace, storage और registry तक पहुँचने के लिए सही VNet/ExpressRoute/VPN चाहिए। ग्राहक कुंजी के लिए संगठन की भूमिका और recovery policy जाँचें। Compute, training, online inference, alerts, backup, remote state और DR अभी नहीं हैं। ACR में image scanning/immutable tag नीति और Azure Monitor alerts अलग से लागू करें।
