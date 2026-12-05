variable "project_name" {
  type        = string
  description = "छोटा परियोजना नाम"
  validation {
    condition     = can(regex("^[a-z0-9-]{2,12}$", var.project_name))
    error_message = "नाम में 2 से 12 छोटे अक्षर, अंक या डैश रखें।"
  }
}
variable "environment" {
  type        = string
  description = "पर्यावरण"
  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "पर्यावरण dev, qa या prod होना चाहिए।"
  }
}
variable "owner" {
  type        = string
  description = "जिम्मेदार टीम"
}
variable "location" {
  type        = string
  description = "Azure क्षेत्र"
}
variable "tenant_id" {
  type        = string
  description = "Microsoft Entra tenant"
}
variable "subscription_id" {
  type        = string
  description = "Azure subscription"
}
variable "vnet_cidr" {
  type        = string
  description = "VNet CIDR"
}
variable "private_subnet_cidr" {
  type        = string
  description = "निजी endpoint subnet CIDR"
}
variable "retention_days" {
  type    = number
  default = 90
}
variable "replication_type" {
  type    = string
  default = "ZRS"
  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS"], var.replication_type)
    error_message = "मान्य Azure storage replication चुनें।"
  }
}
