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
variable "retention_days" {
  type        = number
  description = "इस संसाधन के लिए retention days का मान।"
}
variable "tags" {
  type        = map(string)
  description = "इस संसाधन के लिए tags का मान।"
}
