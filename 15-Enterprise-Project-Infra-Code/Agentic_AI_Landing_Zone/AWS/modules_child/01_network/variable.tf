variable "name" {
  type        = string
  description = "इस संसाधन के लिए name का मान।"
}
variable "region" {
  type        = string
  description = "इस संसाधन के लिए region का मान।"
}
variable "vpc_cidr" {
  type        = string
  description = "इस संसाधन के लिए vpc cidr का मान।"
}
variable "subnet_cidrs" {
  type        = list(string)
  description = "इस संसाधन के लिए subnet cidrs का मान।"
}
variable "availability_zones" {
  type        = list(string)
  description = "इस संसाधन के लिए availability zones का मान।"
}
variable "tags" {
  type        = map(string)
  description = "इस संसाधन के लिए tags का मान।"
}
