# यह बिना सार्वजनिक पते वाला Vertex AI कार्यस्थल बनाता है।
resource "google_workbench_instance" "this" {
  project  = var.project_id
  name     = var.name
  location = var.zone
  labels   = var.labels
  gce_setup {
    machine_type      = var.machine_type
    disable_public_ip = true
    boot_disk {
      disk_size_gb = 100
      disk_type    = "PD_SSD"
    }
    network_interfaces {
      network = var.network_id
      subnet  = var.subnet_id
    }
    service_accounts {
      email  = var.service_account_email
      scopes = ["https://www.googleapis.com/auth/cloud-platform"]
    }
    shielded_instance_config {
      enable_secure_boot          = true
      enable_vtpm                 = true
      enable_integrity_monitoring = true
    }
  }
}
