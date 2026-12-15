# Apna DevOps Roadmap – Terraform se Ansible tak
## शून्य से विशेषज्ञ बनने तक का पूरा मार्गदर्शन

यह repository complete beginner से enterprise-ready Terraform engineer तक practical
learning path provide करती है। हर section में README, working examples, commands,
और security/cost considerations हैं।

## Beginner से Architect तक Roadmap

| स्तर | Focus | मुख्य section |
|---|---|---|
| Level 1 | Terraform और cloud foundations | Introduction, Cloud, Prerequisites |
| Level 2 | Core Terraform engineer | Workflow, Functions, State, Modules |
| Level 3 | Advanced DevOps engineer | Workspaces, CI/CD, Enterprise Operations |
| Level 4 | DevSecOps engineer | Security, policy-as-code, supply chain |
| Level 5 | Cloud architect | Azure, AWS और GCP landing zones |
| Level 6 | Enterprise architect | Governance, DR, troubleshooting और FinOps |

## Learning sequence

| क्रम | विषय | मार्गदर्शिका |
|---|---|---|
| 00 | Repository introduction | [Introduction](./00-Introduction-परिचय/README.md) |
| 01 | Cloud fundamentals | [Cloud guide](./01-Cloud-Fundamentals-क्लाउड-मूल-तत्व/README.md) |
| 02 | Terraform prerequisites और basic syntax | [Terraform basics](./02-Terraform-PreRequisites-Basics-टेरेफॉर्म-बेसिक्स/README.md) |
| 03 | Workflow, variables, conditions और outputs | [Terraform flow](./03-Terraform-Flow-Variables-Condition-Outputs-टेरेफॉर्म-वेरिएबल्स/README.md) |
| 04 | Terraform functions | [Functions guide](./04-Terraform-Functions-टेरेफॉर्म-फंक्शन्स/README.md) |
| 05 | State, remote backend, locking और recovery | [State management](./05-Terraform-State-Management-Remote-Backend-स्टेट-मैनेजमेंट/README.md) |
| 06 | Modules और data sources | [Modules guide](./06-Terraform-Modules-Data-Sources-मॉड्यूल्स/README.md) |
| 07 | Advanced meta-arguments और lifecycle | [Advanced Terraform](./07-Advanced-Terraform-Meta-Arguments-एडवांस-टेरेफॉर्म/README.md) |
| 08 | Workspaces और environment state | [Workspaces](./08-Terraform-Workspaces/README.md) |
| 09 | CI/CD और automation | [CI/CD guide](./09-CI-CD-with-GitHub-Actions/README.md) |
| 10 | Enterprise operations | [Terraform operations](./10-Terraform-Enterprise-Operations/README.md) |
| 11 | Terraform beginner project | [Project 1](./11-Terraform_Code_Projects/README-Terraform-First-Project.md) |
| 12 | Progressive Terraform projects | [Project collection](./12-Terraform_Code_Projects/README.md) |
| 13 | Advanced Ansible | [Ansible guide](./13-Advanced-Ansible-एडवांस-एन्सिबल/README.md) |
| 14 | Enterprise Landing Zone | [Landing Zone guide](./14-Enterprise-Landing-Zone/README.md) |
| 15 | Multi-cloud workload projects | [Project index](./15-Enterprise-Project-Infra-Code/README.md) |
| — | Interview preparation | [Interview questions](./Interview/README.md) |

## Prerequisites और tools

- Terraform CLI
- Git और GitHub account
- कम से कम एक cloud CLI: Azure CLI, AWS CLI या Google Cloud CLI
- VS Code या कोई HCL-capable editor
- Optional: TFLint, Checkov, terraform-docs और tfsec

## Azure, AWS और GCP

`14-Enterprise-Landing-Zone/` और `15-Enterprise-Project-Infra-Code/` में Azure,
AWS और GCP के practical module और environment structures हैं। इन्हें पहले read-only
review के तौर पर देखें और credentials configure करने से पहले examples पढ़ें।

## Repository maintenance

Folder structure maintain करने के लिए repository scripts चलाएं:

```bash
python3 scripts/repository_structure.py create-folder 16-New-Learning-Topic
python3 scripts/repository_structure.py rename-folder 16-New-Learning-Topic 16-Renamed-Topic
python3 scripts/repository_structure.py reorder 08-Terraform-Workspaces 8 --dry-run
python3 scripts/validate_markdown_links.py
python3 scripts/validate_repository_structure.py
terraform fmt -check -recursive
```

Rename/reorder operations existing relative Markdown links को automatically rewrite करते हैं।
Infrastructure resources create करने के लिए `terraform apply` repository validation
workflow में नहीं चलाया जाता।
