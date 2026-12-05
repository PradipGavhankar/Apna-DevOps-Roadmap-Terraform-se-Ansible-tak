# Enterprise Landing Zone — उद्यम-स्तरीय Cloud Foundation

Landing Zone cloud में नए application/workload को सुरक्षित, नियंत्रित और समान
तरीके से चलाने के लिए तैयार किया गया संगठन-स्तरीय foundation है। इसमें केवल
network नहीं, बल्कि identity, governance, security, audit, operations, cost,
recovery और automation की साझा नींव शामिल होती है।

> यह दस्तावेज़ architecture और operating theory है, deploy करने योग्य Terraform
> module नहीं। वास्तविक architecture, policies, CIDR, retention, access और खर्च
> को अपने संगठन की आवश्यकताओं के आधार पर तय करें। Diagram HLD/LLD reference है;
> इसे बिना design review production blueprint न मानें।

## विषय-सूची

1. [Landing Zone का उद्देश्य](#1-landing-zone-का-उद्देश्य)
2. [Enterprise HLD](#2-enterprise-hld)
3. [मुख्य design principles](#3-मुख्य-design-principles)
4. [Organization और account structure](#4-organization-और-account-structure)
5. [Identity और access](#5-identity-और-access)
6. [Network architecture](#6-network-architecture)
7. [Security, governance और data protection](#7-security-governance-और-data-protection)
8. [Logging, monitoring और operations](#8-logging-monitoring-और-operations)
9. [Infrastructure as Code और LLD](#9-infrastructure-as-code-और-lld)
10. [Cloud provider mapping](#10-cloud-provider-mapping)
11. [Environment और workload lifecycle](#11-environment-और-workload-lifecycle)
12. [Reliability, backup और disaster recovery](#12-reliability-backup-और-disaster-recovery)
13. [FinOps और resource governance](#13-finops-और-resource-governance)
14. [Enterprise rollout चरण](#14-enterprise-rollout-चरण)
15. [Production readiness checklist](#15-production-readiness-checklist)
16. [Failure patterns और शब्दावली](#16-failure-patterns-और-शब्दावली)
17. [संबंधित project और references](#17-संबंधित-project-और-references)

---

## 1. Landing Zone का उद्देश्य

एक application team को हर बार identity, audit logs, network rules और encryption
शुरू से नहीं बनानी चाहिए। Platform team सुरक्षित default, reusable modules और
guardrails देती है; workload team उन सीमाओं के भीतर application संसाधन deploy
करती है।

### Landing Zone में सामान्यतः क्या शामिल होता है

- Organization hierarchy और account/subscription/project isolation।
- Identity federation, RBAC, break-glass तथा privileged access।
- IP plan, DNS, shared network, ingress/egress और private connectivity।
- Policy guardrails, encryption, key/secret management और vulnerability controls।
- Central audit, security monitoring, alerting और evidence retention।
- Infrastructure as Code, remote state, approvals और drift handling।
- Backup/recovery expectations, tagging, cost allocation और quotas।

### Landing Zone क्या नहीं है

- यह स्वयं application, database schema, deployment pipeline या business logic
  नहीं है।
- Terraform `apply` करने से compliance certification, threat model, backup restore
  या disaster recovery अपने-आप सिद्ध नहीं होते।
- एक architecture सभी कंपनियों, regions और regulatory contexts के लिए सही नहीं।
- किसी provider का control चालू होने से उसका संचालन, alert triage और incident
  response अपने-आप नहीं हो जाता।

## 2. Enterprise HLD

यह HLD management/governance plane, shared platform services और isolated workload
landing zones का संबंध दिखाता है। “Private” और “shared” network boundaries को
वास्तविक security zones के अनुसार design करना आवश्यक है।

![Enterprise multi-cloud landing zone HLD](./Snaps/Landing_Zone_HLD.svg)

### HLD पढ़ने का तरीका

1. ऊपर organization और identity का control plane है।
2. Governance/security baseline सभी accounts/subscriptions/projects पर लागू होती
   है।
3. Shared services में audit, DNS, connectivity, key/secret और image services
   शामिल हो सकते हैं।
4. Workload landing zone अलग security boundary में application और data रखती है।
5. Hybrid connectivity केवल approved routes और inspection के साथ जुड़ती है।

## 3. मुख्य design principles

### 3.1 Secure by default

Public access default रूप से बंद या सीमित रखें। Network, identity और storage पर
least privilege लागू करें। Deny/guardrail policies को break-glass और recovery
workflows के साथ test करें, ताकि emergency access संभव हो और audit भी हो।

### 3.2 Isolation और blast-radius control

Production को development से अलग account/subscription/project या कम-से-कम
अलग state, identity, network boundary और access policy में रखें। Shared platform
failure से सभी workloads प्रभावित न हों इसके लिए failure domains पहचानें।

### 3.3 Policy as code और exception lifecycle

Approved baseline policies version control में रखें। हर exception का owner,
business reason, scope, expiry date, compensating control और review record हो।
Policy का test non-production में करें; emergency exemption स्थायी सुविधा न बने।

### 3.4 Automate, review, observe

Infrastructure changes pull request, automated checks, plan review और approval से
आएँ। Drift, access changes, policy violations और cost anomalies का पता लगाएँ।
Automation में credentials/permissions न्यूनतम हों।

### 3.5 Recovery design शुरुआत से

Data classification के अनुसार RPO/RTO, backup location, immutability, recovery
identity और restore test तय करें। “Backup चालू है” recovery प्रमाण नहीं है।

## 4. Organization और account structure

एक आम संरचना में अलग organizational scopes होते हैं:

```text
Organization / Tenant
├── Security & Audit
├── Shared Platform / Connectivity
├── Sandbox / Innovation
├── Non-production workloads
│   ├── Development
│   └── QA / Staging
└── Production workloads
    ├── Product A
    └── Product B
```

यह केवल शुरुआती model है। Account/subscription/project को security boundary,
billing boundary, service quotas, ownership और operational responsibility के
आधार पर बाँटें। बहुत छोटी unit बनाने से governance overhead और cross-account
network complexity बढ़ सकती है; बहुत बड़ी unit blast radius और access scope बढ़ाती
है।

### Naming, tags और metadata

Resource names provider की naming limits में deterministic हों। Tag/label schema
में कम-से-कम ये fields तय करें:

| Field | उदाहरण/अर्थ |
|---|---|
| `environment` | dev, qa, staging, prod |
| `application` | product/service का stable नाम |
| `owner` | accountable team या group |
| `cost_center` | billing allocation ID |
| `data_classification` | public/internal/confidential/restricted |
| `managed_by` | terraform, platform-team आदि |
| `criticality` | business impact tier |

वास्तविक नाम और classification संगठन के approved taxonomy से लें। Tags से
authorization लागू न करें जब तक policy engine का behavior स्पष्ट रूप से verified
न हो।

## 5. Identity और access

- Central workforce identity provider से SSO/federation करें; local users न्यूनतम
  और monitored हों।
- Human access और workload/service identity अलग रखें। User credentials को
  machine workloads में copy न करें।
- Role/group-based permission, least privilege और time-bound privileged access
  अपनाएँ। Admin access के लिए MFA/PIM/JIT approval रखें।
- Root/owner/global admin accounts को daily automation में उपयोग न करें।
- Break-glass identity offline controlled हो, alert करे, नियमित रूप से test हो और
  use के बाद review/rotation हो।
- Workload के लिए short-lived federation/service identity चुनें; static access key
  को code, image या state में न डालें।
- Cross-account/tenant trust का scope, audience, issuer और allowed subject सीमित
  करें।
- Identity lifecycle (joiner/mover/leaver), access review, revocation और audit
  ownership तय करें।

## 6. Network architecture

### 6.1 IPAM और segmentation

Central IP address management में cloud, region, account, environment, on-premises,
VPN/peering, container और future growth ranges आरक्षित करें। CIDR overlap पहले
जाँचें; बाद में overlapping network route करना कठिन होता है।

| Zone | सामान्य भूमिका |
|---|---|
| Ingress/edge | Approved inbound endpoints, WAF, load balancer |
| Application | Private compute, service-to-service traffic |
| Data | Database/storage endpoints, restricted inbound sources |
| Management | Bastion/administration endpoints; direct internet access नहीं |
| Shared services | DNS, directory, logging, artifact/cache endpoints |

यह logical segmentation है; exact subnet count/shape service quota और region पर
निर्भर है।

### 6.2 Hub-and-spoke या alternative

Hub-and-spoke में shared hub routing, firewall, DNS और hybrid connectivity दे सकता
है। Mesh, transit gateway, virtual WAN या cloud-native network architectures भी
उपयुक्त हो सकते हैं। निर्णय route scale, inspection, latency, availability और
team ownership देखकर करें।

- Ingress को WAF/edge protection और approved TLS termination से नियंत्रित करें।
- Egress के लिए NAT/firewall/proxy, DNS filtering, allowlist और logging नीति तय
  करें। NAT स्वयं threat protection नहीं है।
- Private endpoints/service endpoints की DNS zone, route और failover behavior
  design करें।
- Security groups/NSG/firewall rules में source, destination, protocol, owner और
  expiry स्पष्ट रखें।
- On-premises links (VPN/Direct Connect/ExpressRoute/Interconnect) में encryption,
  redundant path, BGP/route filters, MTU और failover test करें।
- DDoS, volumetric limits, inbound exposure और IPv6 policy अलग review करें।
- Network flow logs को useful retention और alerting के साथ enable करें; अनावश्यक
  data collection से लागत/गोपनीयता असर भी समझें।

## 7. Security, governance और data protection

### Governance guardrails

- Allowed regions/services/SKUs, required tags, public exposure, encryption और
  logging के लिए enforceable policy निर्धारित करें।
- Policy changes को code review, staged rollout, exception process और audit trail
  से जारी करें।
- Organization/account-level deny policy के प्रभाव और emergency recovery को test
  करें।
- Cloud service quota, resource provider activation और API enablement का ownership
  तय करें।

### Data protection

- Data classify करें और residency, retention, deletion, backup तथा encryption
  requirements को classification से जोड़ें।
- Provider-managed encryption और customer-managed key में चयन threat model,
  regulatory need, key availability और operations के अनुसार करें।
- Key rotation के साथ key recovery, disable/delete protection, access log और
  separation of duties तय करें।
- Secrets को secret manager में रखें; Terraform state, plan, logs और outputs में
  secret plaintext न जाने दें।
- Object storage में public-access block, versioning/retention, lifecycle,
  replication और deletion guardrails आवश्यकता के अनुसार रखें।
- TLS certificate issuance, renewal, trust chain और private key access संभालें।
- Backup की immutability, अलग account boundary, retention lock और restore drill
  तय करें।

### Vulnerability और supply chain

- Base images, container images, dependencies और IaC scan करें।
- Approved registry, image provenance/signing और artifact retention policy रखें।
- Patch SLA, exception expiry और unsupported software decommission plan तय करें।
- Security findings के severity, owner, due date, accepted risk और closure evidence
  दर्ज करें।

Control mapping को CIS/NIST/ISO या स्थानीय regulation के साथ policy evidence से
जोड़ें। केवल framework का नाम लिखना compliance का प्रमाण नहीं है; auditor और
security team से applicability तथा evidence requirements सत्यापित करें।

## 8. Logging, monitoring और operations

### Central audit

Control-plane audit logs, identity events, policy changes, network flow logs और
security findings को अलग protected logging boundary में भेजें। Log account पर
source workload से delete permission न दें। Integrity, encryption, retention,
legal hold, data residency और access auditing तय करें।

### Operational telemetry

- Metrics, logs, traces और events को service owner और incident team तक पहुँचाएँ।
- SLO/error budget, alert thresholds, severity, on-call route और runbook तय करें।
- High-volume telemetry की retention, sampling और cost limit निर्धारित करें।
- Security alert के लिए triage, escalation, containment और evidence preservation
  प्रक्रिया हो।
- Baseline drift, unhealthy resources, quota exhaustion, certificate/key expiry
  और backup failures पर alert दें।

### Shared operational services

समय synchronization, DNS, package/image registries, secrets, certificate
management, vulnerability scanning, support tooling और service catalog की
availability/failure domain design करें। Shared service owner और consumer
responsibility लिखित रूप में तय हो।

## 9. Infrastructure as Code और LLD

Landing Zone HLD को लागू करने के लिए यह LLD path एक सामान्य example है:

![Landing Zone infrastructure-as-code LLD](./Snaps/Landing_Zone_LLD.svg)

### Terraform repository design

```text
platform-infra/
├── modules/                   # reviewed reusable building blocks
├── landing-zones/
│   ├── aws/
│   │   ├── dev/
│   │   ├── qa/
│   │   └── prod/
│   ├── azurerm/
│   └── google/
├── policies/
├── tests/
└── docs/
```

यह illustrative structure है। वास्तविक root modules को environment boundary,
provider, state और release process के अनुसार व्यवस्थित करें। Reusable module में
provider configuration hard-code न करें; explicit inputs/outputs और versioned
interface रखें।

### Terraform state और backend

- प्रत्येक environment/workspace boundary का अलग, access-controlled state रखें।
- Remote backend में encryption, locking, versioning/recovery और audit सक्षम करें।
- State में secrets या sensitive attributes हो सकते हैं; state read access को
  infrastructure admin के समान संवेदनशील मानें।
- Backend bucket/container/key naming और lock mechanism को cloud/provider के
  current documented behavior के अनुसार configure करें।
- State migration, restore और lock recovery का rehearsed procedure रखें।
- State file या plan artifact को Git में commit न करें।

### Change pipeline

1. Pull request पर format, validate, unit/static test और policy scan चलें।
2. Credential access सीमित करके plan generate करें; plan artifacts को secret
   leakage और retention के लिए सुरक्षित रखें।
3. Plan का human review, owner approval और change window/ITSM linkage हो।
4. Protected identity से apply करें; approval के बाद plan/config drift को दोबारा
   verify करें।
5. Apply result, state serial, commit, approver और cloud audit event को जोड़ें।
6. Drift detection और emergency manual change के बाद state reconciliation चलाएँ।
7. Module version, provider version और policy bundle को pin तथा controlled upgrade
   करें।

Terraform provider constraints current supported versions पर आधारित हों। Lock
file platform-aware dependencies pin करती है; उसे review करके commit करें।
`depends_on` केवल वास्तविक hidden dependency पर लगाएँ। सामान्य dependency graph को
module inputs/outputs से व्यक्त करें।

### LLD design artifacts

हर implementation के लिए कम-से-कम:

- Trust-boundary और data-flow diagram।
- CIDR/IPAM/subnet और route table plan।
- Ingress/egress एवं firewall rule matrix।
- Identity role matrix और workload federation flow।
- Key/secret ownership, rotation और recovery plan।
- Log/alert destination और retention matrix।
- State/backend design, pipeline identity और approval stages।
- Backup/RPO/RTO, dependency और failure-mode analysis।
- Naming/tagging schema, quotas और cost estimate।

## 10. Cloud provider mapping

नाम और exact behavior provider/region के अनुसार बदलते हैं; implementation से
पहले वर्तमान service docs और organization guardrails verify करें।

| Capability | AWS | Azure | Google Cloud |
|---|---|---|---|
| Organization hierarchy | AWS Organizations, OUs, accounts | Tenant, Management Groups, subscriptions | Organization, folders, projects |
| Governance policies | SCP, AWS Config rules | Azure Policy, resource locks | Organization Policy, tags |
| Identity/RBAC | IAM Identity Center, IAM roles | Entra ID, RBAC, PIM | Cloud Identity, IAM |
| Network foundation | VPC, Transit Gateway, Network Firewall | VNet, Virtual WAN, Firewall | VPC, Network Connectivity Center, Cloud Firewall |
| Audit/operations | CloudTrail, Config, CloudWatch | Activity Log, Azure Monitor, Defender | Cloud Audit Logs, Cloud Logging/Monitoring, Security Command Center |
| Key/secret management | KMS, Secrets Manager | Key Vault, Managed HSM | Cloud KMS, Secret Manager |
| IaC state | S3 backend with locking support as configured | Azure Storage backend | GCS backend |
| Private connectivity | PrivateLink, Direct Connect, VPN | Private Link, ExpressRoute, VPN | Private Service Connect, Interconnect, VPN |

Control Tower, CAF landing-zone accelerators और अन्य managed blueprints संगठन
setup को तेज कर सकते हैं; उनकी versioning, constraints, drift ownership और
customization boundary समझे बिना उन्हें blindly अपनाएँ नहीं।

## 11. Environment और workload lifecycle

### Environment isolation

- Dev, QA/staging और production के identity, state, policy और data access अलग
  रखें।
- Production में test data या real user data की copy लाने से पहले privacy/legal
  review करें।
- CI identity को non-prod और prod के लिए अलग permissions दें।
- Production change में approval, maintenance window, rollback और incident contact
  स्पष्ट हों।

### Workload onboarding

1. Business owner, data classification, criticality और support team तय करें।
2. Account/project/subscription, billing owner, region और quotas approve करें।
3. Network/CIDR, DNS, private connectivity और traffic flow review करें।
4. Identity, encryption keys, secrets और service access role तय करें।
5. Required policies, logging, monitoring, vulnerability scan और backup लागू करें।
6. CI/CD, state, module versions, plan review और rollback test करें।
7. Operational runbook, on-call, SLO, support tier और decommission path प्रकाशित
   करें।

## 12. Reliability, backup और disaster recovery

- Service dependency graph और regional/zone failure impact बनाएं।
- प्रत्येक workload owner से RTO (कितने समय में service लौटे) और RPO (कितना data
  loss स्वीकार्य) approve कराएँ।
- Multi-AZ/zone availability और multi-region DR में लागत, consistency, data
  residency और operational complexity के trade-offs लिखें।
- Backup encryption key और recovery identity production resource से स्वतंत्र रूप
  से उपलब्ध हों।
- Restore test में data integrity, application startup, DNS, secrets, IAM और
  dependencies शामिल हों।
- Immutable/offline backup, ransomware protection, retention lock और deletion
  protection को threat model से जोड़ें।
- Failover runbook और failback प्रक्रिया को नियमित अभ्यास करें; परिणाम और समय
  रिकॉर्ड करें।
- SaaS/provider control-plane outage और quota exhaustion को भी DR assumptions में
  शामिल करें।

## 13. FinOps और resource governance

- Tags/labels और billing accounts से खर्च को team/application/environment से जोड़ें।
- Budget alerts और anomaly detection रखें; alert को action owner से जोड़ें।
- Region/SKU/service quota, reservation/commitment और autoscaling limits का review
  करें।
- Storage lifecycle, log retention, NAT/data egress और backup cost का forecast
  करें।
- Development के लिए schedule-based shutdown केवल non-critical संसाधनों पर और
  data retention की समीक्षा के बाद करें।
- Unused resources cleanup के लिए ownership, exception और recovery window रखें।
- Security को कमज़ोर करके cost घटाने से बचें; trade-off formal risk approval से हो।

## 14. Enterprise rollout चरण

1. **Discovery:** business units, regulatory needs, current cloud estate, network,
   identity और operational skills का inventory।
2. **Target design:** account hierarchy, region strategy, guardrails, connectivity,
   logging, identity और cost model।
3. **Foundation pilot:** non-production OU/project में baseline और recovery test।
4. **Platform services:** shared DNS/connectivity, secrets, audit, registry और
   observability।
5. **Workload onboarding:** low-risk application से pattern validate; owners से
   feedback लें।
6. **Production gate:** threat model, quota/cost review, least privilege, restore,
   failover और change workflow sign-off।
7. **Operate and evolve:** policy versioning, drift, findings, service health और
   quarterly access/recovery review।

हर चरण के exit criteria, accountable owner और evidence लिखित हों। केवल diagram
या Terraform code approval पर्याप्त नहीं है।

## 15. Production readiness checklist

### Organization and identity

- [ ] Account/subscription/project hierarchy और owner स्पष्ट हैं।
- [ ] SSO/MFA, workload federation, privileged access और break-glass tested हैं।
- [ ] Cross-boundary trust और permissions least privilege हैं।
- [ ] Access review, audit, onboarding/offboarding और revocation प्रक्रिया है।

### Network and security

- [ ] IPAM overlap review, DNS, routing, egress/ingress और private access documented हैं।
- [ ] Public exposure owner-approved, filtered और monitored है।
- [ ] Policy guardrails test और exception expiry process उपलब्ध है।
- [ ] Data classification, encryption, keys, secrets और certificate lifecycle तय हैं।
- [ ] Image/dependency scanning, patch SLA और vulnerability exception tracking है।

### Operations and resilience

- [ ] Central audit logs protected, retained और alert-connected हैं।
- [ ] Workload dashboards, SLO, alert owner, runbook और on-call उपलब्ध हैं।
- [ ] Backup restore तथा DR/failover exercise सफलतापूर्वक हुई है।
- [ ] Quotas, capacity, provider outages और dependency failures test हुए हैं।

### IaC and FinOps

- [ ] Remote state encrypted, locked, versioned और least-privilege protected है।
- [ ] CI identity, plan approval, apply authorization और drift process tested हैं।
- [ ] Modules/providers pinned, reviewed, scanned और supported हैं।
- [ ] Tags, budgets, cost owner, egress/log/backup forecasts मौजूद हैं।
- [ ] Production sign-off और evidence repository में traceable है।

## 16. Failure patterns और शब्दावली

### आम failure patterns

- सभी teams और environments को एक ही account/VNet/VPC/state में रखना।
- Internet management access, shared administrator keys या long-lived API keys।
- Network CIDR तय किए बिना teams को स्वतंत्र रूप से VPC/VNet बनवाना।
- Central log को workload identity से delete/alter कराया जा सकना।
- Terraform state/plan को public या broad-read storage में रखना।
- “Private endpoint” को बिना DNS/routing test के complete security मान लेना।
- Backup policy लागू करना पर restore कभी न चलाना।
- SCP/Policy/Organization Policy को बिना break-glass test लागू करना।
- Alerts बनाना लेकिन owner, escalation या runbook न देना।
- “Production-ready” कहना जबकि identity, operations, recovery या evidence गायब हो।

### शब्दावली

| शब्द | अर्थ |
|---|---|
| Landing Zone | workload तैनाती के लिए organization-approved cloud foundation |
| Guardrail | policy जो allowed/blocked configuration की सीमा लागू करती है |
| Blast radius | failure/compromise का अधिकतम संभावित प्रभाव |
| IPAM | IP address ranges की योजना, allocation और tracking |
| RTO / RPO | recovery का लक्ष्य समय / स्वीकार्य data loss |
| Drift | declared IaC और वास्तविक cloud state के बीच अंतर |
| Break-glass | अत्यावश्यक परिस्थिति के लिए नियंत्रित emergency access |
| Shared service | अनेक workloads द्वारा इस्तेमाल किया जाने वाला platform service |

## 17. संबंधित project और references

इस repository में multi-cloud workload examples के लिए
[15-Enterprise-Project-Infra-Code](../15-Enterprise-Project-Infra-Code/README.md)
देखें। वहाँ के Terraform examples को इस theory के operational controls, backend,
organization policies और वास्तविक business requirements के साथ review करना
आवश्यक है।

आधिकारिक संदर्भ:

- [AWS Cloud Adoption Framework](https://docs.aws.amazon.com/whitepapers/latest/overview-aws-cloud-adoption-framework/welcome.html)
- [AWS Control Tower](https://docs.aws.amazon.com/controltower/latest/userguide/what-is-control-tower.html)
- [Azure Cloud Adoption Framework — landing zones](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/landing-zone/)
- [Google Cloud landing zone design](https://cloud.google.com/architecture/landing-zones)
- [Terraform state](https://developer.hashicorp.com/terraform/language/state)
- [Terraform backend configuration](https://developer.hashicorp.com/terraform/language/backend)

> **Production सूचना:** यह theory किसी particular cloud deployment या compliance
> approval का दावा नहीं करती। लागू करने से पहले Cloud Center of Excellence,
> Security, Network, Privacy, SRE, Finance और application owners से design review
> कराएँ।
