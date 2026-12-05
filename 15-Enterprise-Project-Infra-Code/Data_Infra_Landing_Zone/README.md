# डेटा आधार संरचना

![डेटा आधार की बनावट](Data_Infra_Architecture.png)

यह repository डेटा झील, catalog और query के लिए तीन clouds में अलग Terraform आधार देती है। यह storage, network isolation, encryption, identity और चुने हुए catalog/query/logging resources बनाती है। यह data pipeline, ingestion jobs, data quality, dashboards, backups या disaster recovery नहीं बनाती। इसे production-oriented शुरुआती आधार समझें, पूर्ण production सेवा नहीं।

## बनावट और चलाने का तरीका

`AWS/`, `azurerm/` और `google/` में अलग parent modules और numbered `modules_child/` हैं। `env_parent/dev`, `qa`, `prod` अलग Terraform roots हैं, इसलिए state अलग रखें। हर root की `terraform.tfvars.example` को `terraform.tfvars` में कॉपी कर गैर-secret मान भरें। असली credentials या state को repository में न रखें।

सभी Terraform टिप्पणियाँ सरल हिन्दी में हैं। किसी cloud में दूसरे cloud का provider या resource नहीं है।

## क्लाउड संसाधनों की तुलना

| काम | AWS | AzureRM | Google Cloud |
|---|---|---|---|
| निजी नेटवर्क | VPC, दो private subnet, route table, S3 gateway endpoint | Virtual Network, private endpoint subnet, Private DNS | Custom VPC, private-access subnet |
| डेटा झील | S3 bucket, versioning, KMS encryption, public access block | ADLS Gen2 Storage Account और private `raw` container | Cloud Storage bucket, uniform access, public access prevention, versioning, CMEK |
| कुंजी | KMS key और alias, rotation चालू | Key Vault और RSA key, private endpoint | Cloud KMS key ring/key, 90 दिन rotation |
| पहचान | Glue crawler IAM role, सीमित S3 read/KMS decrypt | Managed identity, Blob Data Reader भूमिका | Service account, bucket object viewer और dataset data viewer |
| catalog/query | Glue database/crawler, Athena workgroup | Microsoft Purview account | BigQuery dataset |
| logs | CloudWatch log group | Log Analytics workspace | Cloud Logging project log bucket |

## सुरक्षा और लागू सीमाएँ

- S3, ADLS और GCS में सार्वजनिक पढ़ना रोका गया है; cloud-विशिष्ट encryption चालू है। Azure ADLS private endpoint और private DNS से जुड़ा है। Google VPC में public IP वाली compute मशीन नहीं बनती।
- यह code किसी VM, cluster, database, ingestion service या data pipeline को नहीं बनाता। AWS crawler हाथ से चलाना होगा; `raw/` शुरू में खाली है। Azure Purview scan/data-source registration अपने आप नहीं होता। Google audit log bucket बनाया जाता है, पर project audit log routing/sink यहाँ configure नहीं है।
- Azure Key Vault key मौजूद है, लेकिन ADLS account को उस key से encrypt करने की wiring नहीं है; storage का built-in encryption उपयोग होता है। इसकी CMK wiring से पहले Azure identity/permission और key lifecycle का अलग परीक्षण करें।
- Azure Purview private connectivity, diagnostic routing और permission setup को deployment के बाद जाँचें। Google Cloud APIs पहले से enabled होनी चाहिए; BigQuery job चलाने की भूमिका अलग से न्यूनतम scope में दें।
- S3/GCS versioning या Purview/BigQuery datasets backup और restore योजना का विकल्प नहीं हैं। alerts, dashboards, pipeline monitoring, retention approval, data classification policy, DR और restore drill बाकी हैं।
- Production से पहले remote encrypted state, lock/access control, अलग cloud identities, संगठन के tags, quota/cost review, least-privilege review, key recovery तथा deletion policy तय करें।

## सुरक्षित पहचान

AWS में AWS CLI SSO/profile या workload role; Azure में `az login` अथवा managed identity/service principal federation; Google में `gcloud auth application-default login` अथवा Workload Identity Federation इस्तेमाल करें। Access key, client secret, service-account key या password files में न रखें। Google project ID और Azure subscription ID secret नहीं, पर सही tenant/project चुनें।

## Terraform जाँच

```sh
terraform fmt -recursive
terraform -chdir=AWS/env_parent/dev init -backend=false
terraform -chdir=AWS/env_parent/dev validate
terraform -chdir=azurerm/env_parent/dev init -backend=false
terraform -chdir=azurerm/env_parent/dev validate
terraform -chdir=google/env_parent/dev init -backend=false
terraform -chdir=google/env_parent/dev validate
```

इसी तरह `qa` और `prod` के roots चलाएँ। पहले `terraform plan` का ध्यान से अध्ययन करें। CIDR overlap, permissions, अनुमानित खर्च, replacement और delete actions जाँचें। समीक्षा और अनुमति के बिना `apply` या `destroy` न चलाएँ। `destroy` में डेटा हट सकता है।

## हर क्लाउड के संसाधनों का विवरण

प्रत्येक cloud की `README.md` में numbered module और बनाए गए provider resources की सूची, उनका काम, सीमाएँ और commands दिए हैं।
