# Look up the VPCs and EKS clusters created by the two independent environment roots.
data "aws_vpc" "application" {
  filter {
    name   = "tag:Name"
    values = [var.application_vpc_name]
  }
}

data "aws_vpc" "observability" {
  filter {
    name   = "tag:Name"
    values = [var.observability_vpc_name]
  }
}

data "aws_eks_cluster" "application" {
  name = var.application_cluster_name
}

data "aws_eks_cluster" "observability" {
  name = var.observability_cluster_name
}

data "aws_route_tables" "application_private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.application.id]
  }

  filter {
    name   = "tag:Name"
    values = ["${var.application_vpc_name}-private-rt"]
  }
}

data "aws_route_tables" "observability_private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.observability.id]
  }

  filter {
    name   = "tag:Name"
    values = ["${var.observability_vpc_name}-private-rt"]
  }
}

# Both VPCs are in the same AWS account and Mumbai region, so the peering
# connection can be auto-accepted.
resource "aws_vpc_peering_connection" "application_to_observability" {
  vpc_id      = data.aws_vpc.application.id
  peer_vpc_id = data.aws_vpc.observability.id
  auto_accept = true

  tags = {
    Name = "mumbai-application-to-observability"
  }
}

# Add a route in every private route table on both sides of the peering connection.
resource "aws_route" "application_to_observability" {
  for_each = toset(data.aws_route_tables.application_private.ids)

  route_table_id            = each.value
  destination_cidr_block    = data.aws_vpc.observability.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.application_to_observability.id
}

resource "aws_route" "observability_to_application" {
  for_each = toset(data.aws_route_tables.observability_private.ids)

  route_table_id            = each.value
  destination_cidr_block    = data.aws_vpc.application.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.application_to_observability.id
}

# The OTel gateway services in the existing Kubernetes manifests use NodePorts
# 30417 (OTLP gRPC) and 30418 (OTLP HTTP). Permit those ports from the app VPC.
resource "aws_vpc_security_group_ingress_rule" "otel_grpc_from_application" {
  security_group_id = data.aws_eks_cluster.observability.vpc_config[0].cluster_security_group_id
  cidr_ipv4         = data.aws_vpc.application.cidr_block
  from_port         = 30417
  to_port           = 30417
  ip_protocol       = "tcp"
  description       = "OTLP gRPC from Mumbai application VPC"
}

resource "aws_vpc_security_group_ingress_rule" "otel_http_from_application" {
  security_group_id = data.aws_eks_cluster.observability.vpc_config[0].cluster_security_group_id
  cidr_ipv4         = data.aws_vpc.application.cidr_block
  from_port         = 30418
  to_port           = 30418
  ip_protocol       = "tcp"
  description       = "OTLP HTTP from Mumbai application VPC"
}
