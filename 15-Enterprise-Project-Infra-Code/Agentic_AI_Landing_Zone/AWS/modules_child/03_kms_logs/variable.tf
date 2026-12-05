variable "name" {
  type        = string
  description = "इस संसाधन के लिए name का मान।"
}
variable "region" {
  type        = string
  description = "इस संसाधन के लिए region का मान।"
}
variable "log_retention_days" {
  type        = number
  description = "इस संसाधन के लिए log retention days का मान।"
}
variable "tags" {
  type        = map(string)
  description = "इस संसाधन के लिए tags का मान।"
}
