variable "name" {
  type        = string
  description = "इस संसाधन के लिए name का मान।"
}
variable "project_id" {
  type        = string
  description = "इस संसाधन के लिए project id का मान।"
}
variable "region" {
  type        = string
  description = "इस संसाधन के लिए region का मान।"
}
variable "subnet_cidr" {
  type        = string
  description = "इस संसाधन के लिए subnet cidr का मान।"
}
variable "log_retention_days" {
  type        = number
  description = "इस संसाधन के लिए log retention days का मान।"
}
variable "labels" {
  type        = map(string)
  description = "इस संसाधन के लिए labels का मान।"
}
