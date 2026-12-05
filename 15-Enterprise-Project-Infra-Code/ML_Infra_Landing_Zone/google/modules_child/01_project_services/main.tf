# यह मशीन अधिगम मंच के लिए जरूरी Google सेवाएँ चालू करता है।
resource "google_project_service" "this" {
  for_each           = toset(var.services)
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}
