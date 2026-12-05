variable "subscription_id" { type = string }
variable "project_name" {
  type    = string
  default = "data-platform"
}
variable "location" {
  type    = string
  default = "eastus"
}
variable "storage_account_name" { type = string }
variable "key_vault_name" { type = string }
variable "purview_name" { type = string }
variable "managed_resource_group_name" { type = string }
variable "replication_type" {
  type    = string
  default = "GZRS"
}
variable "vnet_cidr" {
  type    = string
  default = "10.42.0.0/16"
}
variable "subnet_cidr" {
  type    = string
  default = "10.42.1.0/24"
}
