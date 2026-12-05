# Advanced Ansible — एडवांस एन्सिबल

यह मार्गदर्शिका Ansible की configuration, playbook लेखन और enterprise संचालन को
शुरुआत से production-oriented स्तर तक समझाती है। उदाहरणों में placeholders का
उपयोग है; अपने संगठन के वास्तविक host, secret या cloud credential यहाँ न डालें।

## विषय-सूची

1. [Ansible क्या है](#1-ansible-क्या-है)
2. [HLD चित्र](#2-hld-चित्र)
3. [मुख्य building blocks](#3-मुख्य-building-blocks)
4. [स्थापना और संस्करण](#4-स्थापना-और-संस्करण)
5. [ansible.cfg और configuration](#5-ansiblecfg-और-configuration)
6. [Inventory](#6-inventory)
7. [YAML और playbook](#7-yaml-और-playbook)
8. [Modules, tasks और idempotency](#8-modules-tasks-और-idempotency)
9. [Variables, facts और templates](#9-variables-facts-और-templates)
10. [Roles और collections](#10-roles-और-collections)
11. [Secrets और privilege escalation](#11-secrets-और-privilege-escalation)
12. [Handlers, loops और conditions](#12-handlers-loops-और-conditions)
13. [Errors, retries और orchestration](#13-errors-retries-और-orchestration)
14. [जाँच, सुरक्षा और CI/CD](#14-जाँच-सुरक्षा-और-cicd)
15. [Enterprise repository ढाँचा](#15-enterprise-repository-ढाँचा)
16. [सामान्य commands और troubleshooting](#16-सामान्य-commands-और-troubleshooting)
17. [Production readiness checklist](#17-production-readiness-checklist)
18. [शब्दावली और आधिकारिक पढ़ाई](#18-शब्दावली-और-आधिकारिक-पढ़ाई)

---

## 1. Ansible क्या है

Ansible एक automation tool है। इससे server configuration, software installation,
application deployment, patching और कई hosts पर एक जैसे operations किए जा सकते
हैं। इसका सामान्य संचालन agentless है: control node से Linux hosts पर SSH और
Windows hosts पर WinRM जैसे connection plugins से संपर्क होता है। Target पर
अक्सर अलग Ansible agent install करने की जरूरत नहीं होती; फिर भी Python, PowerShell,
network access और उपयुक्त permissions जैसी शर्तें लागू होती हैं।

Terraform का मुख्य काम infrastructure बनाना और बदलना है। Ansible का मुख्य काम
बने हुए hosts और services को configure करना है। दोनों साथ इस्तेमाल हों तो
infrastructure lifecycle और configuration lifecycle स्पष्ट रूप से अलग रखें।

## 2. HLD चित्र

नीचे का चित्र एक सामान्य control-plane और execution flow दिखाता है। छोटी टीम में
control node सीधे चल सकता है; बड़े संगठन में Ansible Automation Platform (AAP),
AWX या सुरक्षित CI runner job scheduler और audit layer दे सकता है।

![Ansible enterprise HLD — controller से managed nodes तक सुरक्षित automation flow](./Snaps/Ansible_HLD.svg)

## 3. मुख्य building blocks

| भाग | आसान अर्थ | उदाहरण |
|---|---|---|
| Control node | जहाँ `ansible` या `ansible-playbook` चलता है | नियंत्रित Linux runner या AAP execution node |
| Managed node | जिसे configure किया जाता है | Linux VM, Windows Server, network device |
| Inventory | किस host/group पर काम करना है | `inventory/prod.yml` |
| Connection plugin | control node से target तक पहुँचने का तरीका | SSH, WinRM |
| Module | एक सुरक्षित, उद्देश्य-विशिष्ट काम | `ansible.builtin.package`, `service`, `copy` |
| Task | module को inputs देकर चलाने का एक कदम | Nginx package install करना |
| Play | hosts और tasks का समूह | `webservers` group configure करना |
| Playbook | एक या अधिक plays की YAML file | `site.yml` |
| Role | tasks, defaults, templates और handlers का reusable bundle | `roles/web_server` |
| Collection | roles, modules और plugins का versioned package | `ansible.posix` |
| Fact | managed host से मिली जानकारी | OS family, memory, hostname |

## 4. स्थापना और संस्करण

### सुरक्षित स्थापना पद्धति

- Control node या CI runner में समर्थित Python environment का उपयोग करें।
- संगठन की स्वीकृत Ansible Core version को pin करें; production में अनियंत्रित
  `latest` पर निर्भर न रहें।
- Python dependencies को `requirements.txt` या approved execution-environment
  image में pin और scan करें।
- Collections को `requirements.yml` में version/range के साथ घोषित करें; CI में
  बिना review के नई collection install न करें।
- Managed hosts में SSH/WinRM, Python/PowerShell और network reachability की
  जाँच पहले करें।
- Collection install का उदाहरण:

  ```sh
  ansible-galaxy collection install -r requirements.yml
  ansible-galaxy role install -r requirements.yml
  ```

- Python package install करने के लिए virtual environment और tested lock file
  रखें। System Python को अनजाने में बदलने से बचें।

### संस्करण की जाँच

```sh
ansible --version
ansible-playbook --version
ansible-galaxy collection list
ansible-config dump --only-changed
```

`ansible --version` यह भी बताता है कि कौन-सी configuration file पढ़ी जा रही है।

## 5. ansible.cfg और configuration

Ansible config file खोजने का सामान्य क्रम:

1. `ANSIBLE_CONFIG` environment variable से बताई गई file।
2. वर्तमान working directory की `ansible.cfg`।
3. उपयोगकर्ता की `~/.ansible.cfg`।
4. system की `/etc/ansible/ansible.cfg`।

पहली मिलने वाली config file चुनी जाती है। Project-local file से गलत directory में
चलने पर अलग settings लागू हो सकती हैं; इसलिए command चलाने से पहले directory और
`ansible --version` output जाँचें।

सुरक्षित project config का छोटा उदाहरण:

```ini
[defaults]
inventory = ./inventory/dev.yml
roles_path = ./roles
collections_path = ./collections
host_key_checking = True
retry_files_enabled = False
interpreter_python = auto_silent
timeout = 30

[privilege_escalation]
become = False
```

`host_key_checking` को बंद न करें। SSH host keys का सुरक्षित verification रखें।
Runner-specific paths या secrets config में hard-code न करें।

Configuration precedence और variable precedence अलग बातें हैं। Configuration
settings के लिए `ANSIBLE_CONFIG`, command-line flags और environment variables
की प्राथमिकता संबंधित setting के नियमों पर निर्भर करती है। देखने के लिए:

```sh
ansible-config list
ansible-config dump --only-changed
```

Environment variables में credential डालना भी हर platform पर सुरक्षित secret
management का विकल्प नहीं है; approved secret store और ephemeral runner अपनाएँ।

## 6. Inventory

Inventory बताता है कि कौन से hosts मौजूद हैं, वे किस group में हैं और उनसे कैसे
जुड़ना है। Host/group variables को inventory में रखें, लेकिन password/private
key जैसे secrets नहीं।

### YAML inventory

```yaml
all:
  children:
    webservers:
      hosts:
        web-01:
          ansible_host: 192.0.2.21
        web-02:
          ansible_host: 192.0.2.22
    databases:
      hosts:
        db-01:
          ansible_host: 192.0.2.31
```

ये documentation-only IP ranges हैं। इन्हें वास्तविक production addresses न
समझें।

### INI inventory

```ini
[webservers]
web-01 ansible_host=192.0.2.21
web-02 ansible_host=192.0.2.22

[databases]
db-01 ansible_host=192.0.2.31
```

### Inventory में variables

- `ansible_host`: connection के लिए वास्तविक address।
- `ansible_user`: non-secret login account।
- `ansible_port`: custom port, यदि स्वीकृत architecture में हो।
- `ansible_connection`: connection plugin, उदाहरण `ssh` या `winrm`।
- `ansible_become`: privilege escalation की policy; इसे अनावश्यक रूप से global
  enable न करें।

`group_vars/` और `host_vars/` में अलग YAML files रखकर inventory साफ़ रखें।
Dynamic inventory के लिए cloud provider का maintained inventory plugin और
short-lived identity इस्तेमाल करें। Inventory cache का TTL और stale host behavior
समझें।

```sh
ansible-inventory -i inventory/prod.yml --graph
ansible-inventory -i inventory/prod.yml --list
ansible all -i inventory/prod.yml -m ansible.builtin.ping
```

`ping` module network ICMP ping नहीं है; यह Ansible connection और remote Python
module execution की जाँच करता है।

## 7. YAML और playbook

YAML में indentation अर्थ बदल देती है। Spaces इस्तेमाल करें, tabs नहीं। List में
`-`, key/value में `:` और nested blocks में consistent indentation रखें। Strings
जो `:` या `#` जैसे चिन्ह रखती हों उन्हें quotes में लिखें।

```yaml
---
- name: Web servers को सुरक्षित और समान रूप से configure करें
  hosts: webservers
  become: true
  gather_facts: true

  tasks:
    - name: Web package स्थापित करें
      ansible.builtin.package:
        name: nginx
        state: present

    - name: Web service चालू रखें
      ansible.builtin.service:
        name: nginx
        state: started
        enabled: true
```

उदाहरण OS package/service name पर निर्भर है; सभी distributions पर package का
नाम और service व्यवहार समान नहीं होता। पहले target OS पर test करें और organization
के standard role का उपयोग करें।

### Playbook चलाना

```sh
ansible-playbook -i inventory/dev.yml playbooks/site.yml --syntax-check
ansible-playbook -i inventory/dev.yml playbooks/site.yml --check --diff
ansible-playbook -i inventory/dev.yml playbooks/site.yml --limit webservers
```

पहले सीमित non-production host पर परिणाम देखें। `--check` पूर्ण simulator नहीं है;
कुछ modules check mode का समर्थन नहीं करते या अलग व्यवहार करते हैं। `--diff` में
secret values दिख सकती हैं, इसलिए secret-bearing tasks और logs का ध्यान रखें।

## 8. Modules, tasks और idempotency

Modules वास्तविक बदलाव करते हैं। जहाँ संभव हो `ansible.builtin.*` जैसे fully
qualified collection names लिखें। Shell command को हर काम के लिए इस्तेमाल न करें।

**Idempotency** का अर्थ है कि वही playbook दोबारा चलाने पर, desired state पहले से
हासिल हो तो अनावश्यक बदलाव न हों। `state: present`, `state: started` और
configuration-aware modules आम तौर पर इस उद्देश्य में मदद करते हैं। `command` और
`shell` tasks को idempotent मानकर न चलें; आवश्यक हो तो स्पष्ट `creates`, `removes`
या `changed_when`/`failed_when` conditions लगाएँ और व्यवहार test करें।

हर task का नाम ऐसा रखें कि log पढ़कर उसका उद्देश्य समझ आए। अनिश्चित input पर
`assert`/`fail` से जल्दी और साफ़ error देना, silent success से बेहतर है।

## 9. Variables, facts और templates

### Variables

Variables environment-specific values को code से अलग रखते हैं। Variable names
meaningful रखें, type/allowed values validate करें और safe default दें। Secrets को
plain YAML, inventory, `vars` या command line में न रखें।

Ansible में `--extra-vars` (`-e`) की priority बहुत ऊँची है। Role defaults सबसे
नीचे की defaults layer हैं; inventory, play/role/task स्तर, registered/set facts
और extra vars जैसी कई अन्य layers भी असर डालती हैं। सटीक precedence Ansible
version/documentation से verify करें; समान नाम को कई जगह define न करें।

```sh
ansible-playbook -i inventory/dev.yml playbooks/site.yml \
  --extra-vars '{"deployment_tier":"dev"}'
```

Command line history में secret आ सकता है; `--extra-vars` का उपयोग non-secret
override के लिए ही करें।

### Facts

`gather_facts` या `ansible.builtin.setup` target host से facts लेता है। Facts
inventory targeting, OS-specific branching और templates में काम आते हैं। केवल
जरूरत होने पर facts gather करें; fact cache enable करने से पहले access, retention
और stale data policy तय करें।

### Templates

Jinja2 templates configuration file बनाने में उपयोगी हैं। Input को validate और
quote करें; untrusted value को shell command में concatenate न करें। Password,
token या private key template output, diff या debug logs में न डालें। Secret वाले
tasks में आवश्यकता अनुसार `no_log: true` लगाएँ, लेकिन इससे audit trail पूरी तरह
हटाने के बजाय safe metadata log करें।

## 10. Roles और collections

Role reusable configuration unit है। एक सामान्य ढाँचा:

```text
roles/
└── web_server/
    ├── defaults/main.yml
    ├── handlers/main.yml
    ├── tasks/main.yml
    ├── templates/
    ├── files/
    ├── vars/main.yml
    ├── meta/main.yml
    └── README.md
```

- `defaults/`: consumer द्वारा override किए जा सकने वाले कम-priority defaults।
- `tasks/`: कामों का क्रम।
- `handlers/`: notify होने पर ही चलने वाली सेवाएँ/reload जैसी क्रिया।
- `templates/`, `files/`: target पर भेजी जाने वाली सामग्री।
- `vars/`: role की अधिक स्थिर, उच्च-priority values; environment input यहाँ
  hard-code न करें।
- `meta/`: metadata और dependencies।

Role को `roles:` से या `ansible.builtin.import_role`/`include_role` से बुलाया जा
सकता है। Static import और dynamic include में parse/execution behavior अलग है;
loops, conditions और tags की जरूरत के अनुसार चुनें।

Collections modules, plugins और roles को package करती हैं। `requirements.yml`
में source/version pin करें, trusted publisher चुनें, signature/checksum और
license policy जाँचें, और update को pull request review के बाद ही लें।

## 11. Secrets और privilege escalation

- Linux access के लिए managed SSH key/short-lived certificate और host-key
  verification रखें।
- Windows के लिए approved WinRM HTTPS/Kerberos configuration और certificate
  validation अपनाएँ; Basic authentication को खुला network पर न चलाएँ।
- `become: true` केवल उन plays/tasks पर रखें जिन्हें elevated permission चाहिए।
  `become_user` और `sudoers` को least privilege के साथ configure करें।
- Ansible Vault encrypted files/strings का उपयोग कर सकता है:

  ```sh
  ansible-vault encrypt_string 'REPLACE_WITH_LOCAL_SECRET' --name 'service_token'
  ansible-vault encrypt group_vars/prod/vault.yml
  ansible-vault view group_vars/prod/vault.yml
  ```

  ऊपर का `REPLACE_WITH_LOCAL_SECRET` केवल placeholder है; वास्तविक secret को
  shell history या chat में न लिखें।
- Vault password को repository में न रखें। Enterprise में AAP credential store,
  cloud secret manager, HSM-backed secrets या approved external plugin का उपयोग
  करें। Rotation, access audit और break-glass process परिभाषित करें।
- `no_log: true` secret-bearing task के output को छुपाने में मदद करता है, पर
  secret को सही से store करने का विकल्प नहीं है। Debug, diff, callback plugin और
  CI artifact में values leak न हों यह जाँचें।

## 12. Handlers, loops और conditions

### Handler

Configuration file बदले तभी service reload हो, इसके लिए task से handler notify
करें। Handler सामान्यतः play के अंत में एक बार चलता है; `meta: flush_handlers`
जैसे explicit control की जरूरत सावधानी से तय करें।

### Loops

`loop:` को स्पष्ट list दें। `loop_control.label` से बड़े/संवेदनशील item को logs
में दिखने से रोकें। `register` result के shape को समझें; nested loops और
`with_*` legacy patterns को अनावश्यक रूप से न बढ़ाएँ।

### Conditions

`when:` में Boolean/Jinja expression को सही प्रकार दें। Undefined variable पर
साफ़ failure रखें; production config की कमी को silent default से न छुपाएँ। OS
selection के लिए facts के बजाय जहाँ उपयुक्त हो inventory groups और platform
specific roles का उपयोग करें।

## 13. Errors, retries और orchestration

- `block`/`rescue`/`always` controlled recovery और cleanup देते हैं। Rescue के बाद
  failure को छुपाएँ नहीं; जरूरत हो तो स्पष्ट fail करें।
- `failed_when` और `changed_when` का अर्थ test करें। `ignore_errors: true` को
  सामान्य error handling न बनाएं।
- `retries`, `delay`, `until` transient readiness के लिए रखें, permanent failure
  छुपाने के लिए नहीं।
- `async`/`poll` लंबा काम चलाने में मदद कर सकते हैं; orphan job और timeout का
  संचालन तय करें।
- `serial` और `max_fail_percentage` rolling rollout में उपयोगी हैं। पहले canary
  group पर चलाएँ और rollback/readiness checks जोड़ें।
- `delegate_to` और `run_once` से control host पर काम चल सकता है; concurrent
  execution के साथ registered values/shared state का behavior समझें।
- Default `linear` strategy task synchronization देती है; `free` strategy अलग
  गति से hosts चलाती है। केवल आवश्यकता और test के बाद strategy बदलें।

## 14. जाँच, सुरक्षा और CI/CD

### Local और CI checks

```sh
ansible-playbook -i inventory/dev.yml playbooks/site.yml --syntax-check
ansible-lint
yamllint .
ansible-inventory -i inventory/dev.yml --graph
```

Role/test suite में Molecule, testinfra या संगठन के approved harness का उपयोग
करें। Test matrix में supported OS versions, idempotency, check-mode limitations,
failure cases और rollback शामिल हों।

### CI/CD promotion

1. Pull request में YAML/lint/syntax/unit tests चलें।
2. Non-production inventory पर check/diff और integration tests चलें।
3. Production apply/deploy के लिए protected environment और human approval हो।
4. Runner ephemeral और patched हो; production credentials job के बाहर उपलब्ध न
   हों।
5. AAP/AWX में RBAC, credential isolation, project sync, job template restrictions,
   execution environment pinning और audit logging configure करें।
6. Job artifact/log में secrets न हों; run identity, commit, inventory target,
   approval और result audit के लिए उपलब्ध हों।
7. Shared roles/collections का release/version pin हो; dependency update review
   और software supply chain scan से गुजरे।

### सुरक्षा controls

- Inventory targeting और `--limit` को production में दोबारा जाँचें।
- `--check`/`--diff` को सुरक्षित preview समझें, पूर्ण dry-run नहीं।
- Dynamic inventory API permissions read-only/least-privilege रखें।
- SSH host-key checking चालू रखें; known-hosts lifecycle automate करें।
- Vault password, private key और cloud token को source control/log में न लिखें।
- `shell`, `command`, `raw`, `unsafe` lookups और custom plugins की review करें।
- Approved FQCN, pinned dependencies और code review अपनाएँ।
- Automation account को केवल अनुमोदित hosts/actions पर permission दें।
- Audit, retention, incident response और credential revocation प्रक्रिया तय करें।

## 15. Enterprise repository ढाँचा

```text
ansible-project/
├── ansible.cfg
├── requirements.yml
├── inventory/
│   ├── dev.yml
│   ├── qa.yml
│   ├── prod.yml
│   ├── group_vars/
│   └── host_vars/
├── playbooks/
│   ├── site.yml
│   ├── patch.yml
│   └── users.yml
├── roles/
├── collections/
├── tests/
├── execution-environment.yml
└── README.md
```

Production inventory को access-controlled dynamic source से resolve करें। ऊपर
का tree एक उदाहरण है; secrets के लिए `vault.yml` नामक plaintext file न जोड़ें।
Code, inventory, credentials और execution environment का ownership अलग-अलग teams
के साथ तय करें।

## 16. सामान्य commands और troubleshooting

```sh
# उपयोग की जा रही config और runtime देखें
ansible --version
ansible-config dump --only-changed

# Inventory की grouping जाँचें
ansible-inventory -i inventory/qa.yml --graph

# केवल सीमित host पर connection test
ansible web-01 -i inventory/dev.yml -m ansible.builtin.ping

# Syntax validation और सुरक्षित preview
ansible-playbook -i inventory/dev.yml playbooks/site.yml --syntax-check
ansible-playbook -i inventory/dev.yml playbooks/site.yml --check --diff

# चुने हुए group पर verbosity के साथ काम चलाएँ
ansible-playbook -i inventory/qa.yml playbooks/site.yml \
  --limit webservers -vv
```

### Troubleshooting क्रम

1. `ansible --version` से सही config file और Python interpreter देखें।
2. `ansible-inventory --graph` से host/group नाम और dynamic inventory जाँचें।
3. DNS/route/firewall/SSH या WinRM port और host key/certificate जाँचें।
4. `ansible_user`, connection plugin और remote Python/PowerShell availability
   जाँचें।
5. `become` permission और target OS support जाँचें; password/secret log में न
   लिखें।
6. Module का FQCN, collection version और supported parameters verify करें।
7. पहले dev पर कम verbosity से reproduce करें; logs साझा करने से पहले secrets
   redact करें।

## 17. Production readiness checklist

- [ ] Ansible Core, Python, collections और roles की versions pin और review हैं।
- [ ] अलग-अलग dev/QA/prod inventory तथा अनुमोदित production targeting है।
- [ ] SSH host key/WinRM certificate validation और encrypted transport चालू है।
- [ ] Credentials short-lived, least-privilege, audited और rotatable हैं।
- [ ] Secrets Vault/secret manager में हैं; logs और diff leak के लिए test हुए हैं।
- [ ] Playbooks idempotent हैं और destructive steps में explicit guardrails हैं।
- [ ] Canary/serial rollout, health check, failure handling और rollback plan है।
- [ ] Lint, syntax, integration, idempotency और supported OS tests CI में चलते हैं।
- [ ] Production run पर approval, ownership, change ticket और audit records हैं।
- [ ] Execution environment patched, reproducible और supply-chain scanned है।
- [ ] Restore/DR, incident response और emergency credential revocation का अभ्यास है।

## 18. शब्दावली और आधिकारिक पढ़ाई

| शब्द | अर्थ |
|---|---|
| Agentless | Target पर लगातार चलने वाला Ansible agent सामान्यतः आवश्यक नहीं |
| Idempotent | समान desired state को बार-बार लागू करने पर अनावश्यक बदलाव न होना |
| FQCN | पूरी collection सहित module नाम, जैसे `ansible.builtin.copy` |
| Become | Task को दूसरे/elevated user के रूप में चलाना |
| Execution Environment | Ansible और dependencies वाला reproducible container image |

- [Ansible documentation](https://docs.ansible.com/)
- [Ansible configuration settings](https://docs.ansible.com/ansible/latest/reference_appendices/config.html)
- [Inventory guide](https://docs.ansible.com/ansible/latest/inventory_guide/)
- [Playbook guide](https://docs.ansible.com/ansible/latest/playbook_guide/)
- [Variable precedence](https://docs.ansible.com/ansible/latest/reference_appendices/general_precedence.html)
- [Ansible Vault](https://docs.ansible.com/ansible/latest/vault_guide/)
- [Ansible Lint](https://ansible.readthedocs.io/projects/lint/)

> **सुरक्षा सूचना:** उदाहरण सीखने के लिए हैं। इन्हें production में चलाने से पहले
> अपने संगठन की access, change-management, compliance, platform support और
> recovery आवश्यकताओं के अनुसार review तथा test करें।
