# मशीन अधिगम आधार क्षेत्र

यह आधार क्षेत्र AWS, Azure और Google Cloud में निजी मशीन अधिगम कार्यस्थल, सुरक्षित आंकड़ा भंडार, छवि भंडार, पहचान, सुरक्षा कुंजी और संचालन अभिलेख बनाता है। यह कोई मॉडल नहीं सिखाता, प्रशिक्षण काम नहीं चलाता और अनुमान सेवा तैनात नहीं करता। इन कामों के लिए आंकड़े, मॉडल, स्वीकृति नियम और सेवा की अलग योजना चाहिए।

![मशीन अधिगम आधार क्षेत्र का चित्र](ML_Infra_Architecture.png)

चित्र का क्रम: 1) उपयोगकर्ता और पहचान, 2) निजी नेटवर्क, 3) सुरक्षित कार्यस्थल, 4) आंकड़े और छवि भंडार, 5) सुरक्षा कुंजी और अभिलेख। तीर और रंग सेवा के रास्ते दिखाते हैं।

## संरचना

```text
ML_Infra_Landing_Zone/
├── README.md
├── ML_Infra_Architecture.png
├── AWS/       # AWS का अलग parent और modules_child/01_... क्रम
│   └── env_parent/{dev,qa,prod}/
├── azurerm/   # Azure का अलग parent और modules_child/01_... क्रम
│   └── env_parent/{dev,qa,prod}/
└── google/    # Google Cloud का अलग parent और modules_child/01_... क्रम
    └── env_parent/{dev,qa,prod}/
```

हर `env_parent` अलग Terraform root और state है। उसका `main.tf` cloud parent को चलाता है। Parent क्रमांकित छोटे modules को जोड़ता है। सभी cloud की सूची, संसाधन और चलाने के चरण उनके अपने `README.md` में हैं।

## Cloud संसाधनों की तुलना

| काम | AWS | Azure | Google Cloud |
| --- | --- | --- | --- |
| निजी जाल | VPC, निजी उप-जाल, सुरक्षा समूह, सेवा अंतिम सिरे | Virtual Network, निजी-सिरा उप-जाल और Private Endpoint | VPC, निजी उप-जाल, Cloud Router और Cloud NAT |
| कार्यस्थल | SageMaker Domain और उपयोगकर्ता प्रोफ़ाइल | निजी Azure Machine Learning Workspace | निजी IP वाला Vertex AI Workbench |
| आंकड़े | S3, संस्करण और ग्राहक-प्रबंधित KMS कुंजी | निजी Storage Account और blob डिब्बा | GCS, संस्करण और Cloud KMS कुंजी |
| छवि भंडार | ECR, छवि जाँच और अटल नाम | निजी ACR Premium | निजी Artifact Registry |
| पहचान | सीमित IAM भूमिका | User Assigned Managed Identity और सीमित RBAC | अलग Service Account और सीमित IAM |
| अभिलेख | CloudWatch Log Group | Log Analytics और Application Insights | Cloud Logging भंडार और sink |
| मॉडल प्रशिक्षण / अनुमान | सेवा उपलब्ध, कोई job/model/endpoint नहीं | सेवा उपलब्ध, कोई compute/job/online endpoint नहीं | सेवा उपलब्ध, कोई custom job/model/endpoint नहीं |

## सुरक्षा और सीमा

- जहाँ संभव है सार्वजनिक पहुँच बंद है। AWS में कोई सार्वजनिक subnet नहीं है; Azure सेवाएँ निजी अंतिम सिरों से जुड़ती हैं; Google कार्यस्थल में सार्वजनिक IP बंद है।
- आंकड़े निजी और गुप्त कुंजी से सुरक्षित हैं; सभी cloud में भंडारण सेवा भी अपने स्तर पर encryption करती है।
- पहचान और भंडार की पहुँच सीमित है। कोई पासवर्ड, token या निजी कुंजी इस repository में नहीं है।
- AWS और Google के निजी कार्यस्थल में बाहर जाने का रास्ता सीमित सेवा सिरों/NAT से है। Google NAT बाहर जाने के लिए है, आने वाले संपर्क के लिए नहीं।
- ये production-oriented आधार हैं, पूर्ण उत्पादन व्यवस्था नहीं। Remote state, अलग खाता/project/subscription, नीति नियम, लागत और quota जाँच, निगरानी सूचना, बैकअप/वापसी अभ्यास, आपदा पुनर्प्राप्ति, जोखिम जाँच और घटना पुस्तिका अभी अलग से बनानी होंगी। Azure के कुछ सेवा-नियंत्रण और निजी DNS का वास्तविक संगठन में परीक्षण जरूरी है।
- कोई apply या cloud plan इस बदलाव में नहीं चला। `terraform validate` केवल विन्यास जाँच है; यह cloud deployment, अनुमति, खर्च या सुरक्षा समीक्षा नहीं है।

## पहचान और चलाने का तरीका

पहले संबंधित cloud में अपना सुरक्षित login करें। AWS में IAM Identity Center/role या profile, Azure में `az login`, Google में `gcloud auth application-default login` इस्तेमाल करें। CI में अल्पकालिक पहचान चुनें। किसी key को tfvars या source में न डालें। अपने cloud की `env_parent/dev/terraform.tfvars.example` की प्रति `terraform.tfvars` बनाकर केवल पहचान-रहित मान भरें; यह प्रति git से बाहर रहती है। QA और prod के लिए अलग-अलग मान और अलग state रखें।

```sh
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone fmt -recursive
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/AWS/env_parent/dev init -backend=false
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/AWS/env_parent/dev validate
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/AWS/env_parent/dev plan
terraform -chdir=15-Enterprise-Project-Infra-Code/ML_Infra_Landing_Zone/AWS/env_parent/dev destroy
```

`AWS` को `azurerm` या `google` से बदलें। `plan` और `destroy` cloud से संपर्क कर सकते हैं; इन्हें केवल मानवीय स्वीकृति, सही login और लागत/हटाने की समीक्षा के बाद चलाएँ। पहले हर परिवर्तन और विनाशकारी बदलाव जाँचें। उदाहरण में दिए project, tenant और subscription मान केवल placeholder हैं।
