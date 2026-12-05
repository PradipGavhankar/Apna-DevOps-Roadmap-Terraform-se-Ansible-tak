# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "kms_key_id" {
  value = google_kms_crypto_key.gke.id
}
