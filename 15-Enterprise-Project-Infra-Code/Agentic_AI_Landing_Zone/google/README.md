# Google Cloud Agentic AI आधार

यह अलग Google Cloud parent Vertex AI API access, निजी subnet, workload service account, KMS key, Artifact Registry और audit-log sink/bucket बनाता है। Vertex AI model deployment, agent या runtime नहीं बनता।

## मॉड्यूल और संसाधन

- `01_apis`: `google_project_service` से Vertex AI, Artifact Registry, Cloud KMS, Logging, Compute, IAM, Service Usage और Cloud Resource Manager APIs चालू करता है।
- `02_network`: custom `google_compute_network` और `private_ip_google_access` वाला `google_compute_subnetwork`। कोई inbound firewall rule या public IP नहीं बनता।
- `03_runtime_identity`: `google_service_account` और project-level `roles/aiplatform.user` binding। यह भूमिका भविष्य के runtime को project के Vertex AI संसाधनों तक पहुँच देती है; production में IAM Conditions/सीमा की समीक्षा करें।
- `04_kms`: 90-दिन rotation वाली `google_kms_key_ring` और `google_kms_crypto_key`। `prevent_destroy` key को आकस्मिक हटने से रोकता है।
- `05_artifact_registry`: निजी `google_artifact_registry_repository`।
- `06_logging`: audit `google_logging_project_bucket_config`, Cloud Audit Logs वाला `google_logging_project_sink` और sink writer binding। Data Access audit logs तभी आएँगे जब project/org में वे enable हों।

## चलाना

gcloud ADC या workload identity federation से login करें और placeholder `project_id` बदलें। चुने project में API enable करने की अनुमति चाहिए। `env_parent/dev` (या qa/prod) में:

```sh
cp terraform.tfvars.example terraform.tfvars
terraform fmt -recursive ../../..
terraform init -backend=false
terraform validate
terraform plan
```

Project/region, CIDR, API usage लागत, IAM, logs retention और destructive बदलाव जाँचें। `destroy` key पर `prevent_destroy` के कारण रुक सकता है।

## तुलना और सीमाएँ

Google service account, Azure managed identity और AWS IAM role के समान है। Artifact Registry, Azure Container Registry और ECR के समान image store है। Private Google Access निजी subnet से Google APIs पहुँचाता है; यह public API endpoint को project स्तर पर बंद नहीं करता। इस उदाहरण में Vertex AI PSC endpoint, Cloud NAT/egress policy, model encryption key attachment, vector store, runtime, registry scanning/cleanup policy, alerts, backup/DR और remote state नहीं हैं।
