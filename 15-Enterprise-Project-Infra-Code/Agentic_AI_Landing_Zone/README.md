# Agentic AI Landing Zone

![Agentic AI आधार संरचना](Agentic_AI_Architecture.png)

यह Terraform उदाहरण Agentic AI के लिए सुरक्षित cloud foundation बनाता है। यह मॉडल तक नियंत्रित पहुँच, निजी नेटवर्क, पहचान, encryption, logs और image registry की तैयारी करता है। **यह किसी agent, orchestration service, model deployment, application, vector database या data pipeline को deploy नहीं करता।** इसे production-oriented शुरुआती आधार समझें, तैयार production system नहीं।

## बनावट

हर cloud का `main.tf` parent है; वह क्रमांकित `modules_child/` में छोटे संसाधन समूह जोड़ता है। `env_parent/dev`, `qa`, `prod` अलग Terraform roots हैं, इसलिए उनकी state अलग रखी जा सकती है। `terraform.tfvars.example` की copy को `terraform.tfvars` बनाकर अपने non-secret मान भरें। असली `terraform.tfvars` Git में न रखें।

```text
Agentic_AI_Landing_Zone/
├── AWS/       # AWS parent और बच्चे
├── azurerm/   # AzureRM parent और बच्चे
├── google/    # Google Cloud parent और बच्चे
├── Agentic_AI_Architecture.png
└── README.md
```

## तीनों clouds में संसाधन

| उद्देश्य | AWS | Azure | Google Cloud |
|---|---|---|---|
| निजी जाल और AI सेवा तक पहुँच | `aws_vpc`, निजी `aws_subnet`, `aws_route_table`, HTTPS interface और S3 gateway `aws_vpc_endpoint`, सीमित endpoint security group | `azurerm_virtual_network`, runtime/private-endpoint `azurerm_subnet`, AI और Key Vault के `azurerm_private_endpoint`, private DNS zones और links | custom `google_compute_network`, निजी `google_compute_subnetwork`, Private Google Access |
| मॉडल तक पहचान-आधारित पहुँच | चुने मॉडल पर `bedrock:InvokeModel` वाली IAM role और सीमित trust | `azurerm_user_assigned_identity` और `Cognitive Services OpenAI User` role assignment | `google_service_account` और `roles/aiplatform.user` IAM binding |
| AI API | Bedrock Runtime PrivateLink endpoint; मॉडल अलग से चुनना होगा | निजी Azure OpenAI `azurerm_cognitive_account`; मॉडल deployment नहीं | Vertex AI API चालू; मॉडल/API उपयोग runtime से होगा |
| encryption और secret आधार | घूमती `aws_kms_key`; ECR और CloudWatch Logs encryption | private `azurerm_key_vault`, RBAC, purge protection, soft delete | घूमती `google_kms_crypto_key` |
| images | immutable, scan-on-push `aws_ecr_repository` और lifecycle policy | इस उदाहरण में registry नहीं; agent image deploy नहीं होता | निजी `google_artifact_registry_repository` |
| logs | KMS से सुरक्षित `aws_cloudwatch_log_group` | `azurerm_log_analytics_workspace` और AI सेवा diagnostics | audit `google_logging_project_sink`, bucket और sink writer IAM |

## सुरक्षा और जरूरी सीमाएँ

- AWS में VPC के subnet में internet gateway/NAT route नहीं है; Bedrock, registry, logs और secrets के interface endpoints बनते हैं। IAM role को केवल एक दिए गए model ARN पर अनुमति है। `trusted_runtime_role_arn` को स्वीकृत runtime भूमिका से बदलें।
- Azure AI और Key Vault सार्वजनिक पहुँच बंद करके private endpoint/DNS से उपलब्ध हैं। Azure OpenAI resource बनना किसी model deployment की गारंटी नहीं। `name` Azure में globally unique होना चाहिए और Key Vault नाम 24 अक्षर से छोटा होना चाहिए।
- Google subnet में Private Google Access है; IAM role project स्तर पर Vertex AI user है, इसलिए IAM Conditions/अधिक सूक्ष्म resource permissions की production समीक्षा करें। KMS key अभी log bucket या registry से जुड़ी नहीं है।
- Cloud model API पर prompt/response data भेजने से पहले data residency, provider retention, privacy और logging policy जाँचें। उदाहरण में prompt/response logging चालू नहीं है।
- Runtime compute/orchestration, network egress नीति, vector/search store, data connectors, guardrails, model selection/deployment, secrets के वास्तविक मान, alerting, backup/restore test, DR, patching और incident runbooks शामिल नहीं हैं। इन्हें जोड़कर परीक्षण किए बिना production उपयोग न करें।
- Remote state को संगठन के स्वीकृत encrypted backend, access control और locking के साथ अलग-अलग environment में configure करें। यहां backend अनुमान से सक्रिय नहीं है।

## प्रमाणीकरण

- AWS: `aws configure sso` या स्वीकृत IAM Identity Center/role profile से login करें; access key repository में न रखें।
- Azure: `az login` या workload identity federation उपयोग करें; `ARM_SUBSCRIPTION_ID` जैसे non-secret context values environment में दें। `tenant_id` example placeholder है।
- Google: `gcloud auth application-default login` या workload identity federation उपयोग करें; चुने project में जरूरी API enable करने की अनुमति चाहिए। Service account key file न बनाएं।

## चलाने के चरण

पहले सही cloud/environment चुनें और example copy करें:

```sh
cd AWS/env_parent/dev   # या azurerm/env_parent/dev, google/env_parent/dev
cp terraform.tfvars.example terraform.tfvars
terraform fmt -recursive ../.. # केवल एक बार cloud folder पर चलाने के लिए cloud root से चलाएँ
terraform init -backend=false
terraform validate
terraform plan
```

`terraform fmt -recursive` को cloud root (`AWS`, `azurerm`, `google`) से चलाएँ, environment folder से नहीं। `plan` cloud credentials/configuration पढ़ सकता है; इसे केवल review के बाद चलाएँ। Apply से पहले CIDR overlap, region/model availability, IAM/RBAC, quotas, ખર્ચ और destructive changes जाँचें। `destroy` resources मिटाता है; state और backup review के बिना न चलाएँ।

```sh
terraform destroy # केवल स्वीकृत environment में, plan जाँचने के बाद
```

इस repository कार्य में कोई `plan`, `apply` या `destroy` नहीं चलाया गया। Static validation cloud की उपलब्धता, खर्च या सुरक्षा समीक्षा का विकल्प नहीं है।
