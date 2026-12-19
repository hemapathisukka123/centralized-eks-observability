output "vpc_peering_connection_id" {
  description = "Mumbai application-to-observability VPC peering connection."
  value       = aws_vpc_peering_connection.application_to_observability.id
}

output "application_vpc_id" {
  value = data.aws_vpc.application.id
}

output "observability_vpc_id" {
  value = data.aws_vpc.observability.id
}
