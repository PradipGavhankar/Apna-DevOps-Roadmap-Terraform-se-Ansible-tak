# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "cluster_role_arn" {
  value = aws_iam_role.cluster.arn
}
# विवरण: यह बनाया गया संसाधन या उपयोगी पहचान बाहर देता है।
output "node_role_arn" {
  value = aws_iam_role.node.arn
}
