variable "name" {
  type        = string
  description = "इस संसाधन के लिए name का मान।"
}
variable "kms_key_arn" {
  type        = string
  description = "इस संसाधन के लिए kms key arn का मान।"
}
variable "keep_images" {
  type        = number
  description = "इस संसाधन के लिए keep images का मान।"
}
variable "tags" {
  type        = map(string)
  description = "इस संसाधन के लिए tags का मान।"
}
