# AWS Agentic AI आधार

यह अलग AWS parent है। यह निजी VPC और Bedrock तक PrivateLink पहुँच, model-specific IAM role, KMS-सुरक्षित ECR और CloudWatch log group बनाता है। Agent या model deploy नहीं होता।

## मॉड्यूल और संसाधन

- `01_network`: `aws_vpc`, दो निजी `aws_subnet`, निजी `aws_route_table` और उनके associations, `aws_security_group`; Bedrock Runtime/Bedrock, ECR API/Docker, CloudWatch Logs तथा Secrets Manager के HTTPS interface `aws_vpc_endpoint`; ECR छवि-परतों के लिए निजी S3 gateway endpoint। Endpoint का सुरक्षित ingress केवल VPC CIDR से है। कोई management port या internet route नहीं खुलता।
- `02_identity`: `aws_iam_role`, trust policy और `aws_iam_role_policy`; सिर्फ `model_arn` पर invoke/stream invoke की अनुमति। `trusted_runtime_role_arn` बदलें।
- `03_kms_logs`: सीमित सेवा-अधिकार नीति और rotation वाली `aws_kms_key`; उससे encrypted `aws_cloudwatch_log_group`। Runtime को log group में साफ किए हुए अभिलेख भेजने के लिए बाद में जोड़ना होगा।
- `04_registry`: KMS-सुरक्षित `aws_ecr_repository`, immutable tags, push scan और `aws_ecr_lifecycle_policy`।
- Parent outputs VPC, subnet, role, key, log group और repository की पहचान देते हैं। Secret output नहीं है।

## चलाना

`terraform.tfvars.example` में AWS region/AZ, CIDR, स्वीकृत model ARN और भरोसेमंद runtime role के नमूने हैं। Placeholder ARN को deployment से पहले बदलें। AWS SSO/role login करें, फिर `env_parent/dev` (या qa/prod) में:

```sh
cp terraform.tfvars.example terraform.tfvars
terraform fmt -recursive ../../..
terraform init -backend=false
terraform validate
terraform plan
```

Plan में संसाधन, model ARN, IAM trust, region/AZ, लागत और बदलाव जाँचें। `apply`/`destroy` केवल स्पष्ट अनुमति और समीक्षा के बाद चलाएँ। `terraform.tfvars`, state और plan files साझा न करें।

## तुलना और सीमाएँ

Azure OpenAI Private Endpoint और Google Private Google Access के समान उद्देश्य के लिए Bedrock Runtime PrivateLink है। ECR, Azure Container Registry और Artifact Registry छवि-भंडार के तुलनीय हैं; Google सेवा-खाता, Azure प्रबंधित पहचान और AWS भूमिका काम करने वाली सेवा की पहचान के तुलनीय हैं। इस उदाहरण में VPC Flow Logs/CloudTrail खाते की सेटिंग, सूचनाएँ, prompt/response logging, model guardrails, runtime, vector store, NAT/egress proxy, backup/DR और remote state नहीं बनते। Bedrock invocation log में संवेदनशील prompt आ सकते हैं, इसलिए इसे अलग privacy review के बिना चालू न करें।
