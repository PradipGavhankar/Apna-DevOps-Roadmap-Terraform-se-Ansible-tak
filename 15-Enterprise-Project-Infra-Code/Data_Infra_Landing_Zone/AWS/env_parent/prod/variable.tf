variable "aws_region" {
  type    = string
  default = "us-east-1"
}
variable "project_name" {
  type    = string
  default = "data-platform"
}
variable "vpc_cidr" {
  type    = string
  default = "10.32.0.0/16"
}
variable "availability_zones" {
  type    = map(string)
  default = { a = "us-east-1a", b = "us-east-1b" }
}
variable "private_subnet_cidrs" {
  type    = map(string)
  default = { "a" = "10.32.1.0/24", "b" = "10.32.2.0/24" }
}
variable "bucket_name" { type = string }
variable "catalog_name" {
  type    = string
  default = "data_prod"
}
