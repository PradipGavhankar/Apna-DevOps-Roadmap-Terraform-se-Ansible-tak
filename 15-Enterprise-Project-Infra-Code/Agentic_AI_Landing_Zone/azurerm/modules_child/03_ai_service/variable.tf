variable "name" {
  type        = string
  description = "इस संसाधन के लिए name का मान।"
}
variable "location" {
  type        = string
  description = "इस संसाधन के लिए location का मान।"
}
variable "resource_group_name" {
  type        = string
  description = "इस संसाधन के लिए resource group name का मान।"
}
variable "runtime_principal_id" {
  type        = string
  description = "इस संसाधन के लिए runtime principal id का मान।"
}
variable "vnet_id" {
  type        = string
  description = "इस संसाधन के लिए vnet id का मान।"
}
variable "private_endpoint_subnet_id" {
  type        = string
  description = "इस संसाधन के लिए private endpoint subnet id का मान।"
}
variable "log_analytics_workspace_id" {
  type        = string
  description = "इस संसाधन के लिए log analytics workspace id का मान।"
}
variable "tags" {
  type        = map(string)
  description = "इस संसाधन के लिए tags का मान।"
}
