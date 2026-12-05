# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "eks_cluster_name" {
  value = module.landing_zone.eks_cluster_name
}
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "ecr_repository_urls" {
  value = module.landing_zone.ecr_repository_urls
}
