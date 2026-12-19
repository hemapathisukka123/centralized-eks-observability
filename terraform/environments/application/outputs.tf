output "cluster_name" {
  description = "Mumbai application EKS cluster name."
  value       = module.eks.name
}

output "cluster_endpoint" {
  description = "Mumbai application EKS API endpoint."
  value       = module.eks.endpoint
}

output "vpc_id" {
  description = "Mumbai application VPC ID."
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "Mumbai application VPC CIDR."
  value       = local.vpc_cidr
}

output "ecr_repository_url" {
  description = "Mumbai ECR repository URL for application images."
  value       = module.ecr.repository_url
}
