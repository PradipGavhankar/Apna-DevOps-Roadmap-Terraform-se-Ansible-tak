variable "name_prefix" { type = string }
variable "catalog_name" { type = string }
variable "bucket_name" { type = string }
variable "glue_role_arn" { type = string }
variable "kms_key_arn" { type = string }
variable "common_tags" { type = map(string) }
