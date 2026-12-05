# Google Cloud मशीन अधिगम आधार क्षेत्र

यह Google Cloud में निजी Vertex AI Workbench, GCS डेटा भंडार, Artifact Registry, Cloud KMS, service identity, VPC/NAT और Cloud Logging बनाता है। कोई प्रशिक्षण काम, model या inference endpoint नहीं बनता।

## संसाधन सूची

| क्रमांकित module | बनने वाले संसाधन | काम |
| --- | --- | --- |
| `01_project_services` | आठ `google_project_service` API चालू | Compute, Vertex AI, Workbench, Storage, Registry, KMS, Logging और Monitoring सेवा उपयोग |
| `02_network` | VPC, निजी-IP subnet, Cloud Router और Cloud NAT | Workbench को निजी IP और केवल बाहर जाने का रास्ता |
| `03_kms` | Key Ring, Crypto Key, Storage service account data और IAM member | घूमती KMS कुंजी से GCS वस्तुओं की सुरक्षा |
| `04_data_store` | GCS Bucket, public access रोक, versioning, CMEK और bucket IAM | निजी आंकड़े और Workbench service account की सीमित वस्तु पहुँच |
| `05_registry` | Artifact Registry Docker repository और IAM member | निजी छवि भंडार और Workbench की केवल पढ़ने की पहुँच |
| `06_identity` | Service Account तथा Logs/Metrics IAM | Workbench के लिए अलग पहचान और संचालन अभिलेख लिखना |
| `07_logging` | Logging Bucket और Project Sink (सेवा sink को लिखने का अधिकार देती है) | Workbench/VM संचालन अभिलेख को सीमित अवधि रखना |
| `08_workbench` | `google_workbench_instance` | बिना सार्वजनिक IP वाला Vertex AI कार्यस्थल, सुरक्षित boot disk और सीमित सेवा पहचान |

## चलाना

उदाहरण `project_id` को अपने पहले से बने Google Cloud project ID से बदलें। `gcloud auth application-default login` करें और `terraform.tfvars.example` की प्रति `terraform.tfvars` बनाएं। API चालू करने का अधिकार, region/zone, subnet और लागत की समीक्षा करें। repository के मुख्य folder से चलाएँ:

```sh
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone fmt -recursive
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/google/env_parent/dev init -backend=false
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/google/env_parent/dev validate
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/google/env_parent/dev plan
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/google/env_parent/dev destroy
```

`plan` और `destroy` cloud से बात करते हैं। पहले Workbench और NAT का खर्च, API/role की अनुमति और सभी बदलने या मिटने वाले संसाधन जाँचें; बिना मंजूरी इन्हें न चलाएँ।
## बाकी काम

Cloud NAT और Workbench VM का खर्च होता है; dev/QA में काम के बाद VM रोकें। Artifact Registry platform-managed key से encrypt होता है; GCS ग्राहक-प्रबंधित key का उपयोग करता है। VPC firewall ingress नियम न होने पर भी संगठन की hierarchy firewall policy जाँचें। Workbench के भीतर स्थानीय प्रशासक अधिकार अलग से सीमित करें। Training, model, inference, data lifecycle, alert, backup, remote state और disaster recovery अभी नहीं हैं।
