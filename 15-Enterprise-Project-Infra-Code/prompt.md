# Enterprise Multi-Cloud Terraform Landing Zone — Master Prompt

नीचे दिया गया prompt किसी AI coding assistant को दें। `[WORKLOAD_TYPE]` को
`Monolythic_Infra_Landing_Zone`, `Microservices_Landing_Zone`, या अपने नए
workload नाम से बदलें। यदि दोनों architectures बनाने हों, तो दोनों के लिए अलग-अलग
चलाएँ और उनके code तथा state को अलग रखें।

---

## Prompt

आप एक अनुभवी Cloud Platform Engineer और Terraform विशेषज्ञ हैं। इस repository में
`15-Enterprise-Project-Infra-Code/[WORKLOAD_TYPE]/` के अंदर AWS, AzureRM और
Google Cloud के लिए एक complete, maintainable और security-conscious Terraform
landing zone बनाइए या मौजूदा implementation को उसी अनुरोध के अनुसार सुधारिए।

### 1. काम शुरू करने से पहले

1. Repository की मौजूदा directory structure, coding conventions, Terraform
   version/provider constraints, `.gitignore`, README और आसपास के उदाहरण पढ़ें।
2. पहले से मौजूद files को बिना देखे overwrite या delete न करें। असंबंधित बदलाव न
   छुएँ और किसी user के स्थानीय बदलाव को न हटाएँ।
3. यदि इसी architecture का code मौजूद है, तो पहले उसे समझें और केवल आवश्यक
   बदलाव करें। एक ही resource या logic की duplicate implementation न बनाएँ।
4. Cloud credentials, access keys, passwords, private keys या अन्य secrets को
   code, `terraform.tfvars`, output, README या commit में न डालें।
5. यदि कोई जरूरी requirement स्पष्ट न हो, तो सुरक्षित और स्पष्ट default चुनें,
   उसे documentation में बताएं, और वास्तविक cloud deployment न करें।

### 2. लक्ष्य और scope

`[WORKLOAD_TYPE]` के लिए AWS, AzureRM और Google Cloud में समान उद्देश्य वाला
landing-zone foundation बनाएं। प्रत्येक cloud की directory और provider configuration
अलग हो; एक cloud का provider/resource दूसरे cloud की directory में न रखें।

- **Monolithic architecture चुनने पर:** एक सुरक्षित application-hosting foundation
  दें जिसमें network, subnet, public IP/load-balancing जहाँ आवश्यक हो, NIC/compute
  (जैसे VM) और supporting identity, encryption तथा monitoring resources हों।
- **Microservices architecture चुनने पर:** Kubernetes platform foundation दें:
  AWS में EKS और ECR, Azure में AKS और ACR, Google Cloud में GKE और Artifact
  Registry; साथ में network, private worker nodes, identity, encryption और logs।
- केवल वही resources जोड़ें जो चुने गए workload के लिए उचित हों। Database, cache,
  service mesh, application deployment या disaster recovery मौजूद न हों तो उन्हें
  बना हुआ बताने के बजाय README के “बाद में जोड़ना आवश्यक” भाग में लिखें।

### 3. Parent-child directory structure

हर cloud के लिए environment entry points और क्रमांकित, पुनः उपयोग योग्य child
modules रखें। Resource definitions को एक बड़े `main.tf` में न भरें।

```text
[WORKLOAD_TYPE]/
├── README.md
├── <workload>_Architecture.png
├── AWS/
│   ├── main.tf                 # environment root द्वारा बुलाया जाने वाला parent
│   ├── provider.tf
│   ├── variable.tf
│   ├── outputs.tf
│   ├── modules_child/
│   │   ├── 01_<resource_or_layer>/
│   │   │   ├── main.tf
│   │   │   ├── variable.tf
│   │   │   └── outputs.tf      # जहाँ output उपयोगी हो
│   │   └── ...
│   └── env_parent/
│       ├── dev/
│       ├── qa/
│       └── prod/
├── azurerm/
│   └── ...                     # AWS जैसा स्वतंत्र parent/environment ढाँचा
└── google/
    └── ...                     # AWS जैसा स्वतंत्र parent/environment ढाँचा
```

हर `env_parent/<environment>/` में उस root के लिए आवश्यक `main.tf`,
`provider.tf`/`providers.tf`, `variable.tf`/`variables.tf`, `outputs.tf`, तथा
non-secret example values (`terraform.tfvars.example`) रखें। Provider lock file
केवल सही तरीके से generate और verify होने पर रखें। Terraform module labels किसी
अंक से शुरू न हों; folders क्रमांकित रह सकते हैं, लेकिन `module` labels वैध
Terraform identifiers हों।

### 4. Modules और dependencies

1. हर child module एक स्पष्ट resource या tightly-related capability का मालिक हो।
   उदाहरण: network, subnet, identity, key management, registry, logging और
   compute/Kubernetes अलग modules।
2. Parent `main.tf` ही child modules को जोड़कर पूरा environment बनाये। Inputs
   variables के माध्यम से लें और आवश्यक outputs प्रकाशित करें।
3. वास्तविक data dependency से Terraform graph बनती हो तो उसी को प्राथमिकता दें।
   `depends_on` केवल वहाँ लगाएँ जहाँ implicit dependency पर्याप्त न हो; दिखावे के
   लिए dependency न जोड़ें।
4. एक module में provider configuration hard-code न करें; provider और region,
   subscription या project का चयन environment root से हो।
5. dev, QA और prod के CIDR, नाम, आकार, versions और capacity उचित रूप से अलग और
   स्पष्ट हों। Non-production और production के लिए सुरक्षित, लागत-सचेत defaults
   लिखें; कोई भी default वास्तविक cloud में बिना review apply न किया जाए।
6. Naming और tags/labels एकरूप हों; प्रत्येक resource पर project, environment,
   owner/managed-by जैसे आवश्यक tags/labels लगाएँ।

### 5. Cloud security और reliability

हर resource को provider के वर्तमान supported arguments और versions के अनुरूप
कॉन्फ़िगर करें। अनुमान से resource arguments या security settings न बनाएं।

- Least privilege IAM/RBAC; static credentials या broad wildcard permissions न
  जोड़ें।
- Private subnets/worker nodes और जरूरत के अनुसार private control plane/API रखें।
  Public endpoints/ingress केवल स्पष्ट आवश्यकता, सीमित exposure और documented
  controls के साथ हों।
- Network rules में न्यूनतम ports और source CIDRs रखें; `0.0.0.0/0` से management
  ports खोलना मना है।
- Encryption at rest और जहाँ संभव हो in transit; key rotation तथा key access
  policy का ध्यान रखें।
- Container registry में encryption, image scanning, immutable tags और retention/
  cleanup policy जहाँ provider support करे।
- Kubernetes में supported version, private nodes, workload identity, secrets
  encryption, autoscaling limits, logging/monitoring और network controls का उपयोग
  करें। Deprecated API/version या पुराना cluster version न चुनें।
- Logs और diagnostics को enable करें। Alerts, dashboards, backups, restore tests,
  DR, patching और incident runbooks यदि implementation में नहीं हैं, तो उन्हें
  स्पष्ट production gap के रूप में बताएं।
- Secrets को Terraform outputs में expose न करें। Secret values को repository में
  न रखें; cloud secret manager या approved external secret workflow का सुझाव दें।
- एक environment का Terraform state दूसरे environment से अलग रखें।
- Production में remote state, encryption, access control और locking का स्पष्ट
  सुझाव दें। Backend को बिना वास्तविक संगठन-विशिष्ट configuration के अनुमान से
  सक्रिय न करें।

“Production-ready” या “enterprise-grade” का दावा तभी करें जब संबंधित controls
वास्तव में code में हों। अन्यथा इसे “production-oriented foundation/reference
implementation” कहें और शेष आवश्यक controls की सूची दें। Terraform configuration
का static validation वास्तविक cloud plan, security review, quota/cost review या
deployment का विकल्प नहीं है।

### 6. Hindi comments और documentation

1. प्रत्येक Terraform code file में महत्वपूर्ण resource/module logic के पास
   **शुद्ध और सरल हिन्दी** में छोटे comments लिखें, ताकि नया learner समझ सके कि
   block क्या करता है और क्यों है।
2. Comments हिन्दी में हों; Terraform syntax, provider resource/type names,
   identifiers और आवश्यक तकनीकी शब्दों का अनुवाद करके code न तोड़ें।
3. हर cloud की अपनी `README.md` और workload की मुख्य `README.md` लिखें।
   भाषा सरल हिन्दी हो, जैसे पाँचवीं कक्षा का विद्यार्थी steps समझ सके, पर सुरक्षा
   की सीमाओं को गलत या हल्का न बताएं।
4. चुने हुए workload को दिखाने वाला साफ़, सही और पढ़ने योग्य architecture diagram
   `.png` format में उसी landing-zone root folder में रखें। Main README में उसे
   relative path से दिखाएँ। Diagram में cloud boundaries/resources और request/data
   flow सही दर्शाएँ; केवल generic या भ्रामक चित्र न जोड़ें।
5. README में स्पष्ट रूप से शामिल करें:
   - यह landing zone किस काम के लिए है और क्या नहीं करती।
   - Directory tree और parent/child module का सरल अर्थ।
   - Cloud-specific रूप से बनाए जाने वाले सभी Terraform resources/modules और
     हर resource का आसान उद्देश्य।
   - AWS/AzureRM/Google के equivalent resources की comparison table।
   - सुरक्षा controls और लागू न किए गए controls/production gaps।
   - Authentication setup के सुरक्षित निर्देश; कोई secret value नहीं।
   - dev/QA/prod के लिए variables और `terraform.tfvars.example` का उपयोग।
   - `terraform fmt`, `init`, `validate`, `plan` और `destroy` चलाने के commands।
   - Apply से पहले plan, CIDR, permissions, खर्च और destructive changes जाँचने
     की चेतावनी।
6. यदि resource inventory पहले से मुख्य README में हो, उसे वहीं सही रखें। केवल
   CSV या duplicate resource list बनाने के लिए नई file न जोड़ें।

### 7. Variables, outputs और repository hygiene

- Inputs को typed variables, descriptions, validations तथा सुरक्षित defaults के
  साथ परिभाषित करें।
- Environment-specific, गैर-संवेदनशील उदाहरण `terraform.tfvars.example` में दें।
  वास्तविक `terraform.tfvars`, credentials और state files को `.gitignore` में
  रखें; यदि repository में `.gitignore` पहले से है तो उसे सावधानी से update करें।
- Outputs केवल आवश्यक non-secret IDs, names, endpoints या उपयोगी जानकारी दें।
  Sensitive values को output न करें।
- `.terraform/`, plan files, state files, crash logs और generated secrets commit
  न करें।
- Existing conventions और filenames का पालन करें। अनावश्यक नई files, abstractions
  या unrelated refactoring न करें।

### 8. काम पूरा करने और जाँचने के नियम

1. पहले सभी cloud/environment roots में formatting चलाएँ:

   ```sh
   terraform fmt -recursive
   ```

2. फिर प्रत्येक cloud के `dev`, `qa`, और `prod` root में उचित provider dependencies
   उपलब्ध होने पर ये जाँचें चलाएँ:

   ```sh
   terraform init -backend=false
   terraform validate
   ```

   यदि backend की वजह से `-backend=false` लागू न हो, तो कारण बताएं और बिना किसी
   remote backend/resource provisioning के validation का सुरक्षित विकल्प चुनें।
3. `terraform plan` केवल तभी चलाएँ जब आवश्यक cloud configuration उपलब्ध हो और
   उपयोगकर्ता ने cloud-side operation की अनुमति दी हो। कभी भी स्वतः `apply` या
   `destroy` न चलाएँ।
4. उपलब्ध repository lint/test commands चलाएँ। अनावश्यक packages install न करें।
5. सभी errors ठीक करें; formatting या validation न चल पाने पर सटीक कारण और बाकी
   न चली जाँचें बताएं।
6. अंत में संक्षिप्त सार दें: बदली/बनाई गई files, प्रति-cloud resources, security
   सीमाएँ/production gaps और चलाए गए checks के वास्तविक परिणाम। Checks पास न हुए
   हों तो पास होने का दावा न करें।

**अब repository की स्थिति जाँचें और `[WORKLOAD_TYPE]` के लिए आवश्यक implementation
पूरा करें।**
