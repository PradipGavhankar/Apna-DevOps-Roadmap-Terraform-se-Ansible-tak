variable "project_name" {
  type    = string
  default = "mlplatform"
}
variable "owner" {
  type    = string
  default = "ml-platform-team"
}
variable "location" {
  type    = string
  default = "eastus"
}
variable "tenant_id" {
  type    = string
  default = "00000000-0000-0000-0000-000000000000"
}
variable "subscription_id" {
  type    = string
  default = "00000000-0000-0000-0000-000000000000"
}
variable "vnet_cidr" {
  type    = string
  default = "10.71.0.0/16"
}
variable "private_subnet_cidr" {
  type    = string
  default = "10.71.1.0/24"
}
variable "retention_days" {
  type    = number
  default = 30
}
variable "replication_type" {
  type    = string
  default = "LRS"
}
