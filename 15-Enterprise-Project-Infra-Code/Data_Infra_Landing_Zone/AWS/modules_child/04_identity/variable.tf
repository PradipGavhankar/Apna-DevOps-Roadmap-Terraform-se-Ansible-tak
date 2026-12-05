variable "name_prefix" { type = string }
variable "aws_region" { type = string }
variable "catalog_name" { type = string }
variable "bucket_arn" { type = string }
variable "kms_key_arn" { type = string }
variable "common_tags" { type = map(string) }
