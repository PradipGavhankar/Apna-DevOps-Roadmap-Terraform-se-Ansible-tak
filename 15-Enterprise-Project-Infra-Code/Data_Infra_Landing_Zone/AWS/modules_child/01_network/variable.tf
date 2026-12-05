variable "name_prefix" { type = string }
variable "aws_region" { type = string }
variable "vpc_cidr" { type = string }
variable "private_subnet_cidrs" { type = map(string) }
variable "availability_zones" { type = map(string) }
variable "common_tags" { type = map(string) }
