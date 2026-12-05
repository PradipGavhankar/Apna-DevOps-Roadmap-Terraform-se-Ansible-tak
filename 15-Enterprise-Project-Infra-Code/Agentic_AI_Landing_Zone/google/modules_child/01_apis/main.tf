# यह खंड इस परियोजना में केवल जरूरी क्लाउड सेवाएँ चालू करता है।
resource "google_project_service" "required" {
  for_each           = toset(["aiplatform.googleapis.com", "artifactregistry.googleapis.com", "cloudkms.googleapis.com", "logging.googleapis.com", "compute.googleapis.com", "iam.googleapis.com", "serviceusage.googleapis.com", "cloudresourcemanager.googleapis.com"])
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}
output "services" { value = [for service in google_project_service.required : service.service] }
