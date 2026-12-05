# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "cluster_name" {
  value = azurerm_kubernetes_cluster.this.name
}
