# Google Cloud डेटा आधार

यह parent module Google Cloud में निजी GCS lake, BigQuery dataset, workload identity, KMS और log bucket बनाता है। यह data ingestion या query job नहीं चलाता।

## संसाधनों की सूची

| Child module | बनाए गए संसाधन | काम |
|---|---|---|
| `01_network` | `google_compute_network`, `google_compute_subnetwork` | custom VPC और private Google API access वाला subnet। |
| `02_kms` | `google_kms_key_ring`, `google_kms_crypto_key` | 90 दिन key rotation वाली encryption key; delete रोकने का guard। |
| `03_storage` | `google_storage_bucket` | public access निषिद्ध, uniform access, versioning और CMEK वाला lake। |
| `04_identity` | `google_service_account`, `google_storage_bucket_iam_member` | बिना service-account key वाली identity और सीमित object viewer access। |
| `05_analytics_catalog` | `google_bigquery_dataset`, `google_bigquery_dataset_iam_member` | CMEK dataset; reader identity को केवल data viewer मिलता है। |
| `06_logging` | `google_logging_project_bucket_config` | 90 दिन retention वाला Cloud Logging bucket। |

## सुरक्षा और बाकी काम

GCS public access prevention, uniform bucket access, versioning और CMEK लागू हैं। KMS key को नष्ट होने से रोकने वाला Terraform guard है। service account की स्थायी key नहीं बनती। BigQuery job चलाने की IAM अनुमति जानबूझकर शामिल नहीं है। Google Cloud APIs पहले चालू करें। VPC में subnet है, पर workload/compute या NAT नहीं। audit log sink/routing, alerts, dashboards, backup/restore, DR, data classification और remote state बाकी हैं।

## चलाने का तरीका

`gcloud auth application-default login` या Workload Identity Federation उपयोग करें। सक्रिय project ID को example tfvars में भरें; कोई credential file न रखें। IAM में project/serviceusage, KMS, Storage, BigQuery, Logging और network बनाने की उचित अनुमति चाहिए।

```sh
terraform -chdir=env_parent/dev init -backend=false
terraform -chdir=env_parent/dev validate
terraform -chdir=env_parent/dev plan
```

QA/Prod में `dev` बदलें। Region, API, लागत, IAM और delete/replace actions सावधानी से देखें।
