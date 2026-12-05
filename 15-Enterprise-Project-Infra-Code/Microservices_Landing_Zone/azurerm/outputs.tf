# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "resource_group_name" {
  value = module.resource_group.resource_group_name
}
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "aks_cluster_name" {
  value = module.aks.cluster_name
}
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "acr_login_server" {
  value = module.container_registry.login_server
}
