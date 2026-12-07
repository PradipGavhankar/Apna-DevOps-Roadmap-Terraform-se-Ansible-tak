# Terraform Interview Questions & Answers

Basic se advanced tak Terraform interview preparation, easy Hindi-English
(Hinglish) explanations ke saath. Answers ko apne project examples se support karein;
interview mein commands batane ke saath safety trade-offs bhi explain karein.

## 1. Basics

### Q1. Terraform kya hai?

**Answer:** Terraform HashiCorp ka Infrastructure as Code (IaC) tool hai. Hum
declarative configuration likhte hain; Terraform providers ke through cloud/API
resources ko desired state tak create ya update karta hai.

### Q2. Terraform declarative hai ya imperative?

**Answer:** Terraform declarative hai. Main desired end state define karta hoon;
Terraform dependency graph/plan se required actions decide karta hai. Exact
step-by-step shell script nahi likhta.

### Q3. Terraform workflow kya hota hai?

**Answer:** `init` backend/providers/modules initialize karta hai; `fmt` formatting
check karta hai; `validate` configuration validate karta hai; `plan` proposed
changes dikhata hai; reviewed plan ke baad `apply` changes karta hai. `destroy`
resources delete kar sakta hai, isliye approval zaroori hai.

### Q4. Provider, resource aur data source mein difference?

**Answer:** Provider Terraform ko cloud/API se connect karata hai. `resource`
infrastructure manage/create/update karta hai. `data` source existing information
read karta hai, jaise existing VNet lookup; generally us resource ko create/manage
nahi karta.

### Q5. Variable, local aur output ka use?

**Answer:** Input variable caller se configurable value leta hai; `local` derived
value ko ek config mein reuse karta hai; `output` useful result/ID ko expose karta
hai. `sensitive = true` output ko display mein mask karta hai, par state se secret
remove nahi karta.

### Q6. `terraform.tfvars` kya hai?

**Answer:** Variable values dene ki file hai. Non-secret defaults/version-control
ki ja sakti hain, par real secrets wali `.tfvars` file commit nahi karni. CI secret
store ya cloud secret manager use karna chahiye.

## 2. State, backend aur drift

### Q7. Terraform state kya store karta hai aur kyun important hai?

**Answer:** State Terraform resource addresses ko real resource IDs/attributes se
map karta hai. Ye sensitive bhi ho sakta hai. Isliye production mein remote,
encrypted, access-controlled backend aur backup/versioning use karte hain.

### Q8. Remote backend aur state locking ka fayda?

**Answer:** Team shared state use kar sakti hai, locking concurrent state writes
ko rokta hai, aur backend access control/backup deta hai. Har environment/workload
ke state ko appropriate boundary mein rakhna chahiye.

### Q9. Terraform drift kya hai? Kaise detect/notify karoge?

**Answer:** Cloud ka actual resource configuration se alag ho to drift. Scheduled
pipeline mein remote state ke against `terraform plan -detailed-exitcode` run
karunga. Exit `2` par drift/change report, `1` par pipeline error alert, `0` par
no-change. Notification mein environment, run link, affected addresses/summary
dunga; secret data ya full plan email nahi karunga. Pehle investigate karunga,
blindly auto-apply nahi.

### Q10. State lock stuck ho to kya karoge?

**Answer:** Pehle CI jobs/team se confirm karunga ki plan/apply active nahi; lock ID
aur backend error verify karunga. Stale lock confirm hone ke baad hi operator
`terraform force-unlock <LOCK_ID>` chalayega. Isko blindly automate nahi karna,
kyunki active run ke dauran unlock se state corruption/race ho sakti hai.

### Q11. `terraform state rm` aur `terraform destroy` ka difference?

**Answer:** `state rm` tracking entry hataata hai, cloud resource ko delete nahi
karta. `destroy` Terraform-managed resources ko delete karta hai. State commands
carefully plan/review ke saath use karne chahiye.

### Q12. Existing resource ko Terraform mein kaise laoge?

**Answer:** Matching Terraform config likhunga, phir `import` block ya
`terraform import` se resource ko state mein map karunga. Import ke baad plan check
karunga aur config ko actual settings se reconcile karunga; import khud config
generate/guarantee nahi karta.

## 3. Providers, modules aur resource behavior

### Q13. Provider version kaise pin aur automate karoge?

**Answer:** `required_providers` mein source/version constraint, Terraform CLI ke
liye `required_version`, aur selected version/checksum ke liye
`.terraform.lock.hcl` commit karunga. Renovate/Dependabot update PR banaye; CI
`init -upgrade`, validate/lint/security checks aur plan run kare. Normal CI mein
lock file read-only rahe; reviewed PR ke baad hi upgrade deploy hoga.

### Q14. Module kya hai? Module version kaise manage karoge?

**Answer:** Module reusable Terraform configuration ka package hai. Root module
environments/resources compose karta hai; child modules repeatable pattern dete
hain. Registry/Git module version pin karunga, inputs/outputs/documentation maintain
karunga aur breaking upgrade ko PR/plan se test karunga.

### Q15. `count` vs `for_each`?

**Answer:** `count` numeric index se repeated instances banata hai; list order badalne
par address shift ho sakta hai. `for_each` stable map/set keys use karta hai, isliye
named resources ke liye aksar safer hai. Keys plan time par known honi chahiye.

### Q16. `depends_on` kab use karte hain?

**Answer:** Terraform expression reference se implicit dependency samajh leta hai.
`depends_on` tab use karunga jab dependency expression se infer nahi hoti, jaise
behavioral/service readiness dependency. Har jagah add karna graph ko unnecessarily
restrict karta hai.

### Q17. `lifecycle` ka role?

**Answer:** `prevent_destroy`, `create_before_destroy`, `ignore_changes` jaise
controls resource update/destroy behavior change karte hain. Inhe carefully use
karna hai: `prevent_destroy` emergency backup nahi, aur `ignore_changes` drift ko
hide kar sakta hai.

### Q18. Resource rename/refactor ko recreate se kaise bachayenge?

**Answer:** Terraform address move ko `moved` block se declare karunga. Plan
verify karunga ki address migration ho aur unintended destroy/create na ho. Purane
address ko supported upgrade window ke baad hi remove karunga.

## 4. Security, linting aur FinOps

### Q19. Terraform secrets kaise protect karte ho?

**Answer:** Secrets hardcode/commit nahi karta; managed identity/OIDC, CI secret
store aur secret manager prefer karta hoon. State/plan bhi sensitive ho sakte hain,
isliye encrypt, restrict, short-retention and audit. `sensitive = true` sirf output
display mask karta hai.

### Q20. Gitleaks aur TruffleHog kahan use karoge?

**Answer:** Gitleaks ko pre-commit aur PR CI mein secret pattern scan ke liye, aur
TruffleHog ko repository/history mein exposed ya verified secrets detect karne ke
liye lagaunga. Finding par key revoke/rotate karunga; sirf file/history edit
karna kaafi nahi.

### Q21. tfsec aur TFLint kya karte hain?

**Answer:** tfsec Terraform misconfiguration scanner hai jiska development Trivy
mein merge hua; naye setup mein Trivy config scan consider karunga. TFLint
Terraform/provider lint rules pakadta hai. Dono ke versions/rules pin karke CI
mein chalata hoon; scanner pass security guarantee nahi hoti.

### Q22. Infracost kya karta hai?

**Answer:** Infracost plan/config ke basis par estimated cost breakdown aur PR
cost diff dikhata hai. Threshold par review/approval gate kar sakte hain. Estimate
usage, region, discount assumptions ke karan actual invoice se differ kar sakta hai.

### Q23. Policy as Code kya hai?

**Answer:** Sentinel, OPA ya cloud policies se plan/apply par guardrails enforce
karna—jaise allowed regions/SKUs, mandatory tags, public exposure block. Exceptions
documented, time-bound aur approved hone chahiye.

## 5. CI/CD, notifications aur enterprise operations

### Q24. Production Terraform pipeline kaise design karoge?

**Answer:** PR par fmt, init, validate, lint, secret/security scan, cost estimate
aur plan; reviewers plan approve karein. Protected environment mein short-lived
identity, remote state lock aur approval ke baad reviewed plan apply. State/plan
artifacts ko securely restrict karunga.

### Q25. Naya resource create ho to email details kaise bhejoge?

**Answer:** Terraform khud email nahi bhejta. Pipeline plan JSON mein create
actions identify kare, successful apply ke baad resource address/type/ID, env aur
run URL jaisi non-sensitive details collect karke approved email integration se
send kare. Secrets ya full state/plan attach nahi karunga; notifications
idempotent/run-scoped hongi.

### Q26. Provider lock failure aur drift alert mein difference?

**Answer:** Drift plan mein changes (exit `2`) hai. Lock failure ek operational
error hai—pipeline ko failure + backend/lock metadata notify karna chahiye, drift
alert nahi. Exit `1` generic Terraform error hai aur logs/run link se triage karna
chahiye.

### Q27. IDP/platform engineering mein Terraform ka role?

**Answer:** Versioned Terraform modules aur templates ko service catalog/golden
path ke roop mein expose karunga. Developer self-service request deta hai; platform
PR, policy/security/cost checks, approvals aur apply orchestrate karta hai.
Production credentials par arbitrary unreviewed code ko access nahi dunga.

### Q28. Subscription onboarding/offboarding kaise automate karoge?

**Answer:** Onboarding workflow approved account/subscription request, backend/state,
deployment identity, guardrails, logging, budget, network/IAM baseline aur catalog
metadata set kare. Offboarding se pehle owner/retention approval, dependency
inventory, backup/restore validation; phir controlled decommission, access revoke,
logs/state retention and audit. Shared resources blind destroy nahi karunga.

### Q29. Terraform se backup setup kaise karoge?

**Answer:** Terraform se cloud backup vault/policy, schedule, retention, encryption,
protected-resource assignment, alerts provision karunga. RPO/RTO ke hisab se
restore drills validate karunga. Terraform state backup aur application-data backup
alag cheezein hain.

### Q30. Terraform data source se custom script chala sakte hain?

**Answer:** Nahi, data source existing information read karta hai; arbitrary script
run karne ke liye nahi. VM bootstrap ke liye cloud-init/custom data ya provider
custom-script extension, configuration ke liye Ansible/image baking prefer karunga.
Provisioners last resort hain; scripts idempotent hon aur secrets embed na hon.

### Q31. Terraform workspaces kab use karoge?

**Answer:** Same configuration ke multiple state instances ke liye simple
workspaces useful hain. Strongly different access, lifecycle, architecture ya
production isolation chahiye to separate roots/backends/accounts/subscriptions
better ho sakte hain. Workspace alone security boundary nahi.

### Q32. Terraform tests kaise karoge?

**Answer:** Static checks mein fmt/validate/TFLint/security/policy; module behavior
ke liye Terraform tests; PR plan review; ephemeral test environment mein cloud
integration checks. Test credentials least-privilege/short-lived aur cleanup
controlled hon.

## Interview mein answer dene ka pattern

1. Concept ko ek line mein define karo.
2. Real project example ya CLI/pipeline flow batao.
3. Security, state, failure handling ya cost trade-off explain karo.
4. Production safety action (approval, rollback/restore, audit) mention karo.
