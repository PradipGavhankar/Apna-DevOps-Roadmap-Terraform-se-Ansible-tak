variable "project_id" { type = string }
variable "project_name" {
  type    = string
  default = "data-platform"
}
variable "region" {
  type    = string
  default = "us-central1"
}
variable "subnet_cidr" {
  type    = string
  default = "10.52.0.0/20"
}
variable "bucket_name" { type = string }
variable "dataset_id" {
  type    = string
  default = "data_prod"
}
