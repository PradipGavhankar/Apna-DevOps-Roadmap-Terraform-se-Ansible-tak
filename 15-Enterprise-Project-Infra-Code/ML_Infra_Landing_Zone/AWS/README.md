# AWS मशीन अधिगम आधार क्षेत्र

यह AWS में निजी SageMaker कार्यस्थल, डेटा और छवि रखने की जगह, सेवा पहचान, नेटवर्क, कुंजी और log group बनाता है। यह SageMaker प्रशिक्षण काम, model, endpoint या अनुमान प्रक्रिया नहीं बनाता।

## संसाधन सूची

| क्रमांकित module | बनने वाले संसाधन | काम |
| --- | --- | --- |
| `01_network` | VPC, निजी Subnet, दो Security Group, Interface/Gateway VPC Endpoint, Route Table और जोड़ | सार्वजनिक IP और सार्वजनिक subnet के बिना सेवा तक निजी रास्ता |
| `02_kms` | KMS Key और Alias | डेटा की कुंजी घुमाता है; मिटाने से पहले 30 दिन की प्रतीक्षा |
| `03_data_store` | S3 Bucket, public access block, ownership control, versioning, KMS encryption और TLS नीति | निजी आंकड़े, पुराने संस्करण और असुरक्षित संपर्क रोकना |
| `04_registry` | ECR Repository और Lifecycle Policy | छवि को KMS से सुरक्षित करता, push पर scan और अटल tag लागू करता |
| `05_identity` | IAM Role और inline policy | SageMaker को केवल इस bucket, repository, key और log path की पहुँच |
| `06_logging` | CloudWatch Log Group | KMS से सुरक्षित सेवा log और पर्यावरण अनुसार retention |
| `07_workbench` | SageMaker Domain और User Profile | IAM login और VPC-only Studio कार्यस्थल |

## चलाना

`terraform.tfvars.example` की प्रति `terraform.tfvars` बनाएं। AWS CLI के IAM Identity Center login या role/profile से पहचान लें; कोई access key file में न लिखें। `region`, VPC CIDR और उसी क्षेत्र के दो अलग Availability Zone जाँचें। repository के मुख्य folder से चलाएँ:

```sh
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone fmt -recursive
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/AWS/env_parent/dev init -backend=false
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/AWS/env_parent/dev validate
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/AWS/env_parent/dev plan
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/AWS/env_parent/dev destroy
```

`plan` और `destroy` cloud से बात करते हैं। पहले लागत, service quotas और सभी बदलने या मिटने वाले संसाधन देखें; बिना मंजूरी इन्हें न चलाएँ।
## बाकी काम

इन private service endpoints के लिए खर्च आता है। बाहरी package repository चाहिए तो सुरक्षित egress/proxy अलग जोड़ें। Domain से कोई training, model, inference endpoint, data catalog, alert, backup, remote state या disaster recovery नहीं बनता। SageMaker access को संगठन की IAM Identity Center policy से सीमित करें और logs/alerts की निगरानी अलग जोड़ें।
