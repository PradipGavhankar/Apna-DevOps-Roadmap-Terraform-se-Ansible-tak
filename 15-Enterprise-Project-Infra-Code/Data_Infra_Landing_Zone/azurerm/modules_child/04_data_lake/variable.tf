variable "name_prefix" { type = string }
variable "storage_account_name" {
  type        = string
  description = "वैश्विक रूप से अलग, 3 से 24 छोटे अक्षर और अंक वाला नाम।"
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage account नाम में केवल 3 से 24 छोटे अक्षर और अंक हों।"
  }
}
variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "replication_type" { type = string }
variable "vnet_id" { type = string }
variable "private_endpoint_subnet_id" { type = string }
variable "tags" { type = map(string) }
