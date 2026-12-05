# Azure Agentic AI आधार

यह अलग AzureRM parent निजी Azure OpenAI API, private DNS/endpoint, managed identity, private Key Vault और Log Analytics workspace का आधार बनाता है। Azure OpenAI account बनता है; model deployment, agent या runtime नहीं।

## मॉड्यूल और संसाधन

- `01_network`: `azurerm_resource_group`, `azurerm_virtual_network`, runtime और private endpoint `azurerm_subnet`।
- `02_identity`: runtime के लिए `azurerm_user_assigned_identity`। वास्तविक compute अभी नहीं है; identity को बाद में runtime से जोड़ें।
- `03_ai_service`: public access बंद `azurerm_cognitive_account` (OpenAI), `privatelink.openai.azure.com` DNS zone/link, private endpoint, identity को `Cognitive Services OpenAI User` role, और Log Analytics diagnostics।
- `04_key_vault`: public access बंद `azurerm_key_vault`, RBAC, purge protection/soft delete, `privatelink.vaultcore.azure.net` DNS zone/link, private endpoint और `Key Vault Secrets User` assignment। कोई secret value नहीं बनती।
- `05_logging`: AI diagnostics के लिए `azurerm_log_analytics_workspace`।

## चलाना

Azure CLI या workload identity से login करें। Example का `tenant_id` placeholder बदलें। `name` globally unique रखें; नाम Key Vault सीमा के भीतर रहे। फिर `env_parent/dev` (या qa/prod) में:

```sh
cp terraform.tfvars.example terraform.tfvars
terraform fmt -recursive ../../..
terraform init -backend=false
terraform validate
terraform plan
```

Apply से पहले subscription, region में OpenAI उपलब्धता/quota, private DNS, role assignment, खर्च और destructive बदलाव जाँचें। `destroy` Key Vault purge-protection के कारण तुरंत पूरा न हो सकता है।

## तुलना और सीमाएँ

Azure Private Endpoint/DNS का उद्देश्य AWS PrivateLink और Google private API access जैसा है। Managed identity AWS IAM role/Google service account के समान है; Key Vault Azure secret/key service है। इस उदाहरण में user-managed key से AI model encryption, key rotation integration, registry, private runtime, vector search, alerts, backup/DR, central policy, remote state और private DNS resolver/peering नहीं हैं। Private subnet egress/NSG policy भी workload जोड़ने पर तय करनी होगी।
