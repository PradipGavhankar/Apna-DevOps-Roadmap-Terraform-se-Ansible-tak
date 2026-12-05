# विवरण: यह सेटअप इंफ्रास्ट्रक्चर साधन के संस्करण, क्लाउड क्लाउड सेवा और राज्य भंडारण की संगतता तय करता है।
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0, < 8.0"
    }
  }
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_compute_firewall" "backend_ingress" {
  name          = "${var.name_prefix}-allow-lb-backend"
  project       = var.project_id
  network       = var.network_id
  direction     = "INGRESS"
  priority      = 1000
  source_ranges = ["35.191.0.0/16", "130.211.0.0/22"]
  target_tags   = [var.backend_tag]

  allow {
    protocol = "tcp"
    ports    = [tostring(var.backend_port)]
  }
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_compute_firewall" "backend_iap_ssh" {
  name          = "${var.name_prefix}-allow-iap-ssh"
  project       = var.project_id
  network       = var.network_id
  direction     = "INGRESS"
  priority      = 900
  source_ranges = ["35.235.240.0/20"]
  target_tags   = [var.backend_tag]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_compute_firewall" "backend_egress_dns" {
  name               = "${var.name_prefix}-allow-backend-dns"
  project            = var.project_id
  network            = var.network_id
  direction          = "EGRESS"
  priority           = 900
  destination_ranges = ["0.0.0.0/0"]
  target_tags        = [var.backend_tag]

  allow {
    protocol = "udp"
    ports    = ["53"]
  }
  allow {
    protocol = "tcp"
    ports    = ["53"]
  }
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_compute_firewall" "backend_egress_web" {
  name               = "${var.name_prefix}-allow-backend-web"
  project            = var.project_id
  network            = var.network_id
  direction          = "EGRESS"
  priority           = 1000
  destination_ranges = ["0.0.0.0/0"]
  target_tags        = [var.backend_tag]

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }
}
# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_compute_firewall" "backend_egress_deny_other" {
  name               = "${var.name_prefix}-deny-other-backend-egress"
  project            = var.project_id
  network            = var.network_id
  direction          = "EGRESS"
  priority           = 65534
  destination_ranges = ["0.0.0.0/0"]
  target_tags        = [var.backend_tag]

  deny {
    protocol = "all"
  }
}
