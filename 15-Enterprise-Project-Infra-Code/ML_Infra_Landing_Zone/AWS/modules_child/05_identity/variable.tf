variable "name_prefix" {
  type = string
}
variable "region" {
  type = string
}
variable "account_id" {
  type = string
}
variable "bucket_arn" {
  type = string
}
variable "repository_arn" {
  type = string
}
variable "key_arn" {
  type = string
}
variable "tags" {
  type = map(string)
}
