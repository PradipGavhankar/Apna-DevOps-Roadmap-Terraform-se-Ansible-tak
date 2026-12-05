variable "name" {
  type        = string
  description = "इस संसाधन के लिए name का मान।"
}
variable "location" {
  type        = string
  description = "इस संसाधन के लिए location का मान।"
}
variable "vnet_cidr" {
  type        = string
  description = "इस संसाधन के लिए vnet cidr का मान।"
}
variable "runtime_subnet_cidr" {
  type        = string
  description = "इस संसाधन के लिए runtime subnet cidr का मान।"
}
variable "private_endpoint_subnet_cidr" {
  type        = string
  description = "इस संसाधन के लिए private endpoint subnet cidr का मान।"
}
variable "tags" {
  type        = map(string)
  description = "इस संसाधन के लिए tags का मान।"
}
