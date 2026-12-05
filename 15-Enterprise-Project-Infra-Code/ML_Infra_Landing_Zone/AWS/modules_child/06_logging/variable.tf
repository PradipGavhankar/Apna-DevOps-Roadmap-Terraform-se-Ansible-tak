variable "name_prefix" {
  type = string
}
variable "retention_days" {
  type = number
}
variable "key_arn" {
  type = string
}
variable "tags" {
  type = map(string)
}
