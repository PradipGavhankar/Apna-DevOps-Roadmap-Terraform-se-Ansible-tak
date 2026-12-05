# यह वातावरण अपनी चुनी हुई जगह के मान साझा मूल ढाँचे को देता है।
locals { labels = { project = "agentic-ai", environment = basename(path.module), owner = lower(replace(var.owner, "_", "-")), managed_by = "terraform" } }
module "landing_zone" {
  source             = "../.."
  name               = var.name
  project_id         = var.project_id
  region             = var.region
  subnet_cidr        = var.subnet_cidr
  log_retention_days = var.log_retention_days
  labels             = local.labels
}
