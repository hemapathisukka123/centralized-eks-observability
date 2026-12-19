output "name" {
  value = aws_eks_cluster.elk.name
}

output "endpoint" {
  value = aws_eks_cluster.elk.endpoint
}

output "oidc_issuer" {
  value = aws_eks_cluster.elk.identity[0].oidc[0].issuer
}
