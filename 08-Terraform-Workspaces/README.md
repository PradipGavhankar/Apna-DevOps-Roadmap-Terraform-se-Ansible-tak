# Terraform Workspaces

## 1. Introduction

Workspaces एक Terraform state instance को अलग values और state keys से run करने
की capability देते हैं।

## 2. When to use them

Workspaces quick environment separation के लिए useful हैं, लेकिन production
environment isolation और permissions के लिए सबसे strong default नहीं होते।

## 3. Guide

- [Workspaces guide](./08-Terraform-Workspaces-README.md)

## 4. Validation

```bash
terraform workspace list
terraform workspace show
terraform init -backend=false
terraform validate
terraform fmt -check
```
