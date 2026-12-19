locals {
  cluster_name = "obs-dev-mumbai-observability"
  vpc_cidr     = "10.40.0.0/16"
  availability_zones = [
    "ap-south-1a",
    "ap-south-1b",
    "ap-south-1c"
  ]
}

# Dedicated observability VPC. It does not reuse the AWS default VPC.
module "vpc" {
  source = "../../../modules/vpc"

  name = local.cluster_name
  cidr = local.vpc_cidr
  azs  = local.availability_zones
}

# EKS control-plane and worker IAM roles.
module "iam" {
  source = "../../../modules/iam"

  name = local.cluster_name
}

# Dedicated Mumbai observability EKS cluster.
module "eks" {
  source = "../../../modules/eks"

  name               = local.cluster_name
  subnet_ids         = module.vpc.private_subnet_ids
  cluster_role_arn   = module.iam.cluster_role_arn
  endpoint_cidrs     = [var.admin_public_cidr]
  kubernetes_version = var.kubernetes_version

  depends_on = [module.iam]
}

# Observability worker node group spans the three private subnets.
module "observability_nodes" {
  source = "../../../modules/nodegroup"

  cluster_name  = module.eks.name
  name          = "observability"
  node_role_arn = module.iam.node_role_arn
  subnet_ids    = module.vpc.private_subnet_ids
  instance_type = var.observability_instance_type
  desired       = var.observability_desired_nodes
  labels = {
    workload = "observability"
    region   = "mumbai"
  }

  depends_on = [module.eks]
}

# EBS CSI driver for Elasticsearch and other persistent volume claims.
module "ebs_csi" {
  source = "../../../modules/ebs-csi"

  cluster_name = module.eks.name
  oidc_issuer  = module.eks.oidc_issuer
}

# Private, versioned S3 bucket for Elasticsearch snapshots.
module "snapshots" {
  source = "../../../modules/s3-snapshots"

  name = "obs-dev-es-snapshots"
}

# Optional monthly AWS Budget alert. Set budget_email to enable it.
module "budget" {
  count  = var.budget_email != "" ? 1 : 0
  source = "../../../modules/budget"

  name      = "obs-dev-observability-monthly"
  limit_usd = var.budget_usd
  email     = var.budget_email
}

# AWS Load Balancer Controller policy. The policy is attached to the node role
# as a starter configuration; IRSA is preferable for a hardened production setup.

# AWS Load Balancer Controller IAM policy.
resource "aws_iam_policy" "aws_load_balancer_controller" {
  name        = "${local.cluster_name}-aws-load-balancer-controller"
  description = "IAM permissions for AWS Load Balancer Controller."
  policy      = file("${path.module}/aws-lbc-iam-policy.json")
}

# Reuse the existing EKS OIDC provider managed by the EBS CSI module.

locals {
  oidc_url = replace(module.eks.oidc_issuer, "https://", "")
}

# Dedicated IAM role for AWS Load Balancer Controller.
resource "aws_iam_role" "aws_load_balancer_controller" {
  name = "${local.cluster_name}-aws-load-balancer-controller"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = module.ebs_csi.oidc_provider_arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${local.oidc_url}:aud" = "sts.amazonaws.com"
          "${local.oidc_url}:sub" = "system:serviceaccount:kube-system:aws-load-balancer-controller"
        }
      }
    }]
  })
}

# Attach controller permissions to its dedicated role.
resource "aws_iam_role_policy_attachment" "aws_load_balancer_controller" {
  role       = aws_iam_role.aws_load_balancer_controller.name
  policy_arn = aws_iam_policy.aws_load_balancer_controller.arn
}
