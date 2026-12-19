# No outputs are required for this module.

output "oidc_provider_arn" {
  description = "IAM OIDC provider ARN for the EKS cluster."
  value       = aws_iam_openid_connect_provider.eks.arn
}
