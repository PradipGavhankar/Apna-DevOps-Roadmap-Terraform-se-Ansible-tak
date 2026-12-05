# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "google_compute_router" "this" {
  name    = "${var.name_prefix}-router"
  project = var.project_id
  region  = var.region
  network = var.network_name
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "google_compute_router_nat" "this" {
  name                               = "${var.name_prefix}-nat"
  project                            = var.project_id
  region                             = var.region
  router                             = google_compute_router.this.name
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
  log_config {
    enable = true
    filter = "ERRORS_ONLY"
  }
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "google_compute_firewall" "iap" {
  name          = "${var.name_prefix}-iap-ssh"
  project       = var.project_id
  network       = var.network_name
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = ["35.235.240.0/20"]
  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}
