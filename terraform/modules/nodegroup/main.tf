resource "aws_eks_node_group" "elk" {
  cluster_name    = var.cluster_name
  node_group_name = var.name
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.subnet_ids
  instance_types  = [var.instance_type]
  capacity_type   = "ON_DEMAND"

  scaling_config {
    desired_size = var.desired
    min_size     = var.desired
    max_size     = var.desired + 2
  }

  labels = var.labels

  update_config {
    max_unavailable = 1
  }
}
