variable "bucket_name" {
  type = string
}
variable "project_id" {
  type = string
}
variable "region" {
  type = string
}
variable "storage_class" {
  type = string
}
variable "kms_key_id" {
  type = string
}
variable "workbench_service_account_email" {
  type = string
}
variable "labels" {
  type = map(string)
}
