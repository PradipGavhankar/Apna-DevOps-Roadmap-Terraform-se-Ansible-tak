# यह prod Google Cloud प्रवेश-बिंदु से मूल आधार चलाता है।
module "data_landing_zone" {
  source       = "../.."
  project_id   = var.project_id
  project_name = var.project_name
  environment  = "prod"
  region       = var.region
  subnet_cidr  = var.subnet_cidr
  bucket_name  = var.bucket_name
  dataset_id   = var.dataset_id
}
