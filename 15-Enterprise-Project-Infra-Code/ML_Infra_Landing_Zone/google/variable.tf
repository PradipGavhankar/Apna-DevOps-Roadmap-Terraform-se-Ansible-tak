variable "project_name" {
  type        = string
  description = "छोटा परियोजना नाम"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,14}$", var.project_name))
    error_message = "नाम छोटे अक्षर से शुरू हो और 2 से 15 अक्षर हो।"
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
variable "project_id" {
  type        = string
  description = "Google Cloud project ID"
}
variable "region" {
  type        = string
  description = "क्षेत्र"
}
variable "zone" {
  type        = string
  description = "Workbench zone"
}
variable "subnet_cidr" {
  type        = string
  description = "निजी subnet CIDR"
}
variable "machine_type" {
  type        = string
  description = "Workbench VM आकार"
}
variable "retention_days" {
  type    = number
  default = 90
}
variable "storage_class" {
  type    = string
  default = "STANDARD"
}
