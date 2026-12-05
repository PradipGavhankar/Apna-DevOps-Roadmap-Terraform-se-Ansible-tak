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
variable "labels" {
  type        = map(string)
  description = "इस संसाधन के लिए labels का मान।"
}
