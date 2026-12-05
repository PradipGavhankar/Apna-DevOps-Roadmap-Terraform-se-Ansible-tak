# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "google_kms_key_ring" "this" {
  name     = "${var.name_prefix}-ring"
  project  = var.project_id
  location = var.region
}

# विवरण: यह वास्तविक क्लाउड संसाधन माइक्रोसर्विस मंच में बनाता है।
resource "google_kms_crypto_key" "gke" {
  name            = "${var.name_prefix}-gke-key"
  key_ring        = google_kms_key_ring.this.id
  rotation_period = "7776000s"
  purpose         = "ENCRYPT_DECRYPT"
}
