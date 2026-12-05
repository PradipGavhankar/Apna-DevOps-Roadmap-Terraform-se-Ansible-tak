variable "domain_name" {
  type = string
}
variable "user_name" {
  type = string
}
variable "execution_role_arn" {
  type = string
}
variable "vpc_id" {
  type = string
}
variable "subnet_ids" {
  type = list(string)
}
variable "security_group_id" {
  type = string
}
variable "tags" {
  type = map(string)
}
