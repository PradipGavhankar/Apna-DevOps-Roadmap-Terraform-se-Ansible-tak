# AzureRM डेटा आधार

यह parent module Azure में ADLS Gen2 lake, private endpoints, Purview catalog foundation और logs बनाता है। यह ingest या query workload नहीं बनाता।

## संसाधनों की सूची

| Child module | बनाए गए संसाधन | काम |
|---|---|---|
| `01_network` | `azurerm_virtual_network`, `azurerm_subnet` | private endpoints के लिए VNet और subnet। |
| `02_resource_group` | `azurerm_resource_group` | संसाधनों का साझा समूह। |
| `03_key_vault` | `azurerm_key_vault`, `azurerm_key_vault_key`, `azurerm_private_dns_zone`, `azurerm_private_dns_zone_virtual_network_link`, `azurerm_private_endpoint` | निजी Key Vault और RSA key। |
| `04_data_lake` | `azurerm_storage_account`, `azurerm_storage_container`, `azurerm_private_dns_zone`, `azurerm_private_dns_zone_virtual_network_link`, `azurerm_private_endpoint` | private ADLS Gen2 और निजी `raw` container। |
| `05_identity` | `azurerm_user_assigned_identity`, `azurerm_role_assignment` | storage account पर Blob Data Reader वाली managed identity। |
| `06_governance` | `azurerm_purview_account` | Purview account; scan अपने आप नहीं चलता। |
| `07_monitoring` | `azurerm_log_analytics_workspace` | logs के लिए workspace। |

## सुरक्षा और बाकी काम

Storage public access बंद है, shared key बंद है, TLS 1.2 और infrastructure encryption चालू हैं; private endpoint और private DNS जोड़े गए हैं। Key Vault भी private endpoint से जुड़ा है। Storage का encryption Azure-managed है; Key Vault key अभी ADLS को encrypt नहीं करती। Hierarchical namespace के साथ Blob versioning यहाँ चालू नहीं है; data recovery के लिए अलग backup और restore योजना बनाएँ। Purview private endpoint, data scan और RBAC, diagnostic settings, alerts, dashboards, DR और remote state अलग से जोड़ें और जाँचें। Azure के कुछ नाम पूरे Azure में अनोखे होने चाहिए।

## चलाने का तरीका

Azure CLI से सही tenant में `az login` करें। subscription ID और उपलब्ध, अनोखे account names `terraform.tfvars.example` से कॉपी कर भरें। Azure की deployment identity को आवश्यक संसाधन बनाने और role assignment की अनुमति चाहिए।

```sh
terraform -chdir=env_parent/dev init -backend=false
terraform -chdir=env_parent/dev validate
terraform -chdir=env_parent/dev plan
```

QA/Prod में `dev` बदलें। लागत, क्षेत्रीय उपलब्धता, private DNS resolution, RBAC और सभी delete/replace actions देखें।
