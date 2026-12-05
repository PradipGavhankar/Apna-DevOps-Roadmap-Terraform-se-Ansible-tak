# यह निजी उप-जाल क्लाउड सेवाओं तक निजी पहुँच देता है; बाहर से आने का नियम नहीं खुलता।
resource "google_compute_network" "this" {
  name                    = var.name
  project                 = var.project_id
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}
resource "google_compute_subnetwork" "private" {
  name                     = "${var.name}-private"
  project                  = var.project_id
  region                   = var.region
  network                  = google_compute_network.this.id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}
output "network_id" { value = google_compute_network.this.id }
output "subnet_id" { value = google_compute_subnetwork.private.id }
