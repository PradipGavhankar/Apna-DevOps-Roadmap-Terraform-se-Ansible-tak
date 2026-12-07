# Terraform CI/CD, Security, FinOps aur Enterprise Operations

Yeh chapter Terraform ko team/production environment mein safely operate karne ke
liye hai. Examples GitHub Actions terminology use karte hain, lekin same controls
Azure DevOps, GitLab CI ya kisi aur pipeline mein implement kiye ja sakte hain.

## 1. Recommended Terraform delivery flow

Terraform configuration aur module code Git mein version control karo. Pull
request (PR) par pipeline ko deterministic checks aur reviewed plan chalana chahiye;
production apply protected branch, approval aur short-lived cloud identity ke baad
hi ho.

```text
PR: fmt -> init (locked providers) -> validate -> lint -> security/secret scans
    -> cost estimate -> plan -> review/approval
Merge: re-run checks -> protected environment approval -> apply saved plan
Schedule: refresh/plan -> drift or backend error notification
```

Suggested commands (working directory Terraform root/module ho):

```bash
terraform fmt -check -recursive
terraform init -input=false
terraform validate
tflint --init
tflint
terraform plan -input=false -out=tfplan
terraform show -no-color tfplan
```

Apply wahi reviewed plan file use karke karein: `terraform apply tfplan`. Plan
artifacts aur `terraform show -json` output mein sensitive values aa sakte hain;
access restrict karo, short retention rakho, logs/artifacts ko public mat karo.
Production pipelines mein local state, concurrent applies aur unreviewed plans
avoid karo. Backend locking enable rakho; pipeline cancellation/timeout ko bhi
carefully handle karo.

## 2. Provider versioning ko automate kaise karein?

`required_version` Terraform CLI constrain karta hai; `required_providers` provider
source aur acceptable version range set karta hai. `.terraform.lock.hcl` selected
provider versions/checksums lock karta hai—isko Git mein commit karo.

```hcl
terraform {
  required_version = ">= 1.6.0, < 2.0.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
```

Automation pattern:

1. Renovate ya Dependabot se provider constraint/lock-file update PR banao.
2. Update branch mein `terraform init -upgrade` chalao aur naya lock file commit
   karo. Normal CI mein `init -lockfile=readonly` se unexpected lock-file edits
   fail karao.
3. `fmt`, `validate`, TFLint, security tests aur per-environment plan run karo.
4. Changelog/breaking changes review aur approval ke baad merge/deploy karo.

Provider range ko har CI run par silently upgrade mat karo. Terraform CLI aur
provider version alag cheezein hain; dono ko test aur rollout policy ke through
update karo. Provider upgrade se state/API behavior badal sakta hai.

## 3. Drift, lock failures aur notifications

Drift ke liye scheduled job committed configuration aur correct remote backend ke
saath `terraform plan -detailed-exitcode` chalaye. Exit code `2` ko drift/change
notification, `1` ko pipeline error aur `0` ko no-change samjho. Notification mein
environment, run link, timestamp, change summary aur next action do. Email, Teams
ya Slack notification pipeline/integration bhej sakti hai; Terraform CLI khud
emailing service nahi hai.

Lock timeout/failure par pipeline failure notify kare, backend aur run ID de, aur
concurrent run ko roke. Lock ID error output se verify hota hai. **Automatic
`terraform force-unlock` mat chalao.** Operator ko pehle verify karna chahiye ki
lock-owning apply/plan ab active nahi hai; tabhi stale lock ka ID confirm karke
manual `terraform force-unlock <LOCK_ID>` use karein. Active lock unlock karne se
simultaneous state writes/corruption ho sakti hai. Backend-specific lease/permission
problem ko bhi pehle resolve karein. See [state management](../05-Terraform-State-Management-Remote-Backend-स्टेट-मैनेजमेंट/05-Terraform-State-Management-Remote-Backend-README.md).

## 4. Har naya resource bana to email details kaise bhejein?

Terraform resource create hote hi email nahi bhejta. Pipeline mein controlled
notification step add karo:

1. Approved plan ko JSON mein inspect karo aur `resource_changes` mein `actions`
   exactly `["create"]` wale addresses identify karo.
2. Apply successful hone ke baad approved resource metadata/outputs (resource
   address, type, non-sensitive ID/name, environment, apply run link) collect karo.
3. Approved email integration se recipients ko summary bhejo; retry/failure ko
   pipeline observability mein log karo.

Plan JSON aur state se secret fields, credentials, private IPs ya unnecessary
resource attributes email nahi karne chahiye. Terraform `output` block par
`sensitive = true` terminal display ko mask karta hai, lekin value ko state se
remove nahi karta. Email provider credentials ko Terraform code/state mein rakhne
ke bajay CI secret store/managed identity use karo. Duplicate emails se bachne ke
liye notification ko successful apply aur unique run ID se tie karo.

## 5. Secret detection: Gitleaks aur TruffleHog

- **Gitleaks**: pre-commit/local checks aur PR CI mein secret patterns scan karo.
- **TruffleHog**: repository/history scan karke exposed credentials aur verified
  secrets detect karne ke liye use karo.
- Scanner ko PR aur default branch dono par run karo; finding aaye to secret revoke
  / rotate karo. Sirf Git history se line delete karna credential revoke nahi hai.
- `.tfstate`, plan files, `*.tfvars` with real secrets, `.terraform/` aur credentials
  ko Git ignore karo. State backend encrypt, version aur tightly permission karo.
- Terraform `sensitive` marking output masking hai, secret storage/encryption ka
  replacement nahi. Secrets cloud secret manager se runtime par lo, jahan possible.

## 6. Vulnerability scanning aur linting

- **tfsec** Terraform misconfiguration scanner tha; iska development Trivy mein
  merge hua hai. Existing tfsec commands/knowledge samajhna useful hai; naye setup
  ke liye `trivy config .` consider karo. Repository policy ke hisaab se severity
  threshold, ignore expiry aur reviewed exceptions rakho.
- **TFLint** Terraform syntax/provider-specific lint rules check karta hai. CI
  mein `tflint --init` ke baad `tflint` chalao; plugin versions/config ko bhi pin
  aur review karo.
- Scan results ko PR annotations/report se link karo. Scanner green hone ka matlab
  complete security guarantee nahi; policy, IAM, secrets, network aur cloud runtime
  controls bhi review karne hote hain.

## 7. FinOps: Infracost

Infracost PR ke Terraform plan/config changes se estimated monthly cost dikhata hai.
Pipeline flow:

1. Plan JSON securely generate karo.
2. `infracost breakdown`/`infracost diff` se baseline ke against cost change nikalo.
3. PR comment/status mein cost delta, assumptions aur expensive resources dikhayo.
4. Budget/threshold exceed ho to approval ya policy review maango.

Cost estimate actual invoice nahi hota: discounts, usage, region, licensing aur
traffic assumptions differ kar sakte hain. Infracost API key ko CI secret store mein
rakho; cost report mein sensitive plan/state data expose na ho.

## 8. Platform Engineering aur IDP

Internal Developer Platform (IDP) mein Terraform modules/templates ko approved
service catalog ke roop mein publish karo. Developer form/API se environment, size,
region aur owner inputs deta hai; template versioned module call aur PR banata hai.
Platform pipeline policy, cost, security aur plan checks chalakar authorized
approval ke baad apply karti hai.

Golden paths mein reusable modules, naming/tagging defaults, least-privilege
identity, remote state, budgets, logs aur ownership metadata shamil hon. Module
versions pin/review karo, module consumers ko upgrade path do, aur arbitrary code
par unrestricted production credentials se apply allow mat karo. IDP catalog/API
Terraform ko orchestrate karta hai; Terraform khud complete developer portal nahi.

## 9. Cloud subscription/account onboarding aur offboarding

### Onboarding

1. Approved request se cloud account/subscription create ya select karo (billing
   API, organization permission aur cloud-specific support verify karo).
2. Dedicated backend/state boundary aur deployment identity bootstrap karo.
3. Management group/folder, policy/guardrails, audit logs, network baseline, IAM,
   quota, budgets/alerts, tags aur backup requirements Terraform modules se configure karo.
4. Apply ke baad outputs, ownership, access path, state location aur support
   metadata catalog/IDP mein publish karo.

### Offboarding

1. Owner/retention approval lo; workloads, dependencies, state aur retention
   requirements inventory karo.
2. Required data/config backup aur recovery validation complete karo.
3. Workloads ko approved sequence mein decommission karo; shared services ko
   destroy na karo. `terraform plan` review karo, phir approved destroy/remove.
4. Identity/access revoke, billing/policy/log retention confirm karo; state ko
   archive/restrict karo aur audit trail preserve karo.

Terraform subscription lifecycle ko har provider mein same tarah support nahi
karta. Resource support, permissions aur data retention verify karo. `terraform
destroy` account closure/onboarding ka substitute nahi hai; production offboarding
ke liye explicit approval/guardrails chahiye.

## 10. Backup setup

Terraform infrastructure ko describe/provision karta hai; application data ka backup
khud execute ya validate nahi karta.

- Terraform se cloud backup vault/policy, protected-resource assignment, retention,
  encryption, immutability/soft delete, monitoring aur alerting configure karo.
- Recovery Point Objective (RPO) aur Recovery Time Objective (RTO) ke hisab se
  schedule/retention define karo; restore drills aur backup-job alerts automate karo.
- Terraform state backend ke liye versioning/soft delete/replication (provider
  capabilities ke mutabik) enable karo; access control aur recovery test karo.
- State snapshots mein secrets ho sakte hain: encryption, restricted access aur
  retention policy mandatory hai. State backup workload/data backup nahi hota.

## 11. Data sources aur custom script automation

Terraform `data` source existing resource/API se information **read** karta hai;
yeh arbitrary script chalane ka mechanism nahi hai. VM bootstrap ke liye cloud-init
(`user_data`/`custom_data`) ya provider ka Custom Script/VM extension use ho sakta
hai. Configuration management ke liye Ansible ya image-baking approach prefer karo.

Scripts ko idempotent, version-controlled, reviewed aur retry-safe rakho. Credentials
script/user-data mein embed mat karo—user-data logs/state/metadata mein expose ho
sakta hai. Long-running operation, repeated apply aur replacement behavior samjho.
`local-exec`/`remote-exec` provisioners ko last resort rakho: Terraform unke effects
ko normal resource ki tarah reliably track/manage nahi karta. Provider resource,
cloud-init, extension ya configuration-management tool ko preference do.

## 12. Extra Terraform production topics

- **Import/adoption**: existing infrastructure ko config ke saath state mein laane
  ke liye `import` block/`terraform import` use karo; pehle matching config likho,
  import ke baad plan ko no-unintended-change tak reconcile karo.
- **Refactoring**: address/module rename par `moved` block se state address migrate
  karo; resource recreate hone ka risk kam hota hai.
- **Testing**: `terraform validate`, module tests (`terraform test`), policy checks,
  plan review aur cloud integration tests ko alag layers samjho.
- **Policy as code**: Sentinel/OPA/Cloud provider policy se disallowed regions,
  public exposure, missing tags aur expensive SKUs ko plan/apply se pehle block karo.
- **Access and state boundaries**: per-environment/workload state, short-lived
  federated identity, least privilege, audit logs aur backend locking use karo.
- **Safe change management**: destructive plan flags/replace actions identify karo,
  migration notes aur rollback/recovery path review karo; Terraform state ko manually
  edit karne ke bajay supported state commands/blocks use karo.

## 13. Quick operational checklist

- [ ] Terraform CLI/provider/module versions constrained, lock file committed
- [ ] Remote backend encrypted, access-restricted, versioned and locked
- [ ] PR plan reviewed; production apply protected by approval
- [ ] Drift, failed plans, lock errors, backup failures and cost changes notify
- [ ] Gitleaks/TruffleHog, TFLint and Terraform security scans run in CI
- [ ] State, plan JSON, credentials and sensitive outputs protected
- [ ] Subscription lifecycle, data backup/restore and offboarding have owners

Interview practice is in [Interview questions and answers](../Interview/README.md).
