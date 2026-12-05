# AWS डेटा आधार

यह parent module AWS में निजी S3 data lake, catalog, Athena query आधार और logs बनाता है। यह data pipeline या compute नहीं बनाता।

## संसाधनों की सूची

| Child module | बनाए गए संसाधन | काम |
|---|---|---|
| `01_network` | `aws_vpc`, `aws_subnet`, `aws_route_table`, `aws_route_table_association`, `aws_vpc_endpoint` | दो निजी subnet और S3 का gateway रास्ता; internet/NAT route नहीं। |
| `02_kms` | `aws_kms_key`, `aws_kms_alias` | key rotation सहित data encryption key। |
| `03_storage` | `aws_s3_bucket`, `aws_s3_bucket_public_access_block`, `aws_s3_bucket_ownership_controls`, `aws_s3_bucket_versioning`, `aws_s3_bucket_server_side_encryption_configuration` | निजी, versioned और KMS-encrypted lake। |
| `04_identity` | `aws_caller_identity`, `aws_iam_role`, `aws_iam_role_policy` | Glue service को केवल `raw/` पढ़ने और KMS decrypt की अनुमति। |
| `05_catalog_analytics` | `aws_glue_catalog_database`, `aws_glue_crawler`, `aws_athena_workgroup` | schema catalog, हाथ से चलने वाला crawler, encrypted query results। |
| `06_logging` | `aws_cloudwatch_log_group` | Glue crawler logs के लिए encrypted log group। |

## सुरक्षा और बाकी काम

Public access block, bucket owner control, versioning, KMS encryption, बिना public route वाला VPC और सीमित IAM policy लागू हैं। S3 gateway endpoint केवल S3 पहुँच देता है; internet/NAT egress नहीं। Glue crawler schedule नहीं है और शुरू में `raw/` खाली है। Alert, dashboard, data pipeline, backup/restore, lifecycle, multi-region DR और remote Terraform state बाकी हैं। Athena चलाने वाले लोगों की IAM permission अलग से दें।

## चलाने का तरीका

AWS profile/SSO या role से login करें। `terraform.tfvars.example` को उसी env में `terraform.tfvars` नाम दें और अनोखा bucket नाम भरें। हर env स्वतंत्र state रखे:

```sh
terraform -chdir=env_parent/dev init -backend=false
terraform -chdir=env_parent/dev validate
terraform -chdir=env_parent/dev plan
```

QA/Prod में `dev` बदलें। Plan में खर्च और हटने/बदलने वाले संसाधन जाँचें। बिना जाँच apply/destroy न करें।
