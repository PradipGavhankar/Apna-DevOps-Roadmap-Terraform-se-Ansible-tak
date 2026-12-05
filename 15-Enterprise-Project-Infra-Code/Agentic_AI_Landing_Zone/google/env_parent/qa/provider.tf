# पहले से मंजूर पहचान विधि का उपयोग करें; निजी कुंजी फाइल न बनाएँ।
provider "google" {
  project = var.project_id
  region  = var.region
}
