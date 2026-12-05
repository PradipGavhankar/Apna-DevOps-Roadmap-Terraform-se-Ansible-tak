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
resource "google_logging_project_bucket_config" "operations" {
  project        = var.project_id
  location       = var.region
  bucket_id      = "${var.name_prefix}-operations"
  retention_days = var.log_retention_days
  description    = "Regional operations log destination for the private application tier."
}

# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_logging_project_sink" "vm_logs" {
  name                   = "${var.name_prefix}-vm-log-sink"
  project                = var.project_id
  destination            = "logging.googleapis.com/${google_logging_project_bucket_config.operations.id}"
  filter                 = "resource.type=\"gce_instance\" OR resource.type=\"gce_subnetwork\""
  unique_writer_identity = true
}

# विवरण: यह संसाधन इस हिस्से की वास्तविक क्लाउड व्यवस्था बनाता है।
resource "google_project_iam_member" "log_sink_bucket_writer" {
  project = var.project_id
  role    = "roles/logging.bucketWriter"
  member  = google_logging_project_sink.vm_logs.writer_identity
}
