output "cluster_name" {
  description = "Dedicated Mumbai observability EKS cluster name."
  value       = module.eks.name
}

output "cluster_endpoint" {
  description = "Dedicated Mumbai observability EKS API endpoint."
  value       = module.eks.endpoint
}

output "vpc_id" {
  description = "Dedicated observability VPC ID."
  value       = module.vpc.vpc_id
}

output "vpc_cidr" {
  description = "Dedicated observability VPC CIDR."
  value       = local.vpc_cidr
}

output "snapshot_bucket" {
  description = "Private S3 bucket for Elasticsearch snapshot repository data."
  value       = module.snapshots.bucket
}
