locals {
  cluster_name = "obs-dev-mumbai-app"
  vpc_cidr     = "10.20.0.0/16"
  availability_zones = [
    "ap-south-1a",
    "ap-south-1b",
    "ap-south-1c"
  ]
}

# Application VPC: a dedicated VPC in Mumbai, separate from the AWS default VPC.
module "vpc" {
  source = "../../modules/vpc"

  name = local.cluster_name
  cidr = local.vpc_cidr
  azs  = local.availability_zones
}

# IAM roles for the EKS control plane and managed worker nodes.
module "iam" {
  source = "../../modules/iam"

  name = local.cluster_name
}

# Mumbai application EKS control plane.
module "eks" {
  source = "../../modules/eks"

  name               = local.cluster_name
  subnet_ids         = module.vpc.private_subnet_ids
  cluster_role_arn   = module.iam.cluster_role_arn
  endpoint_cidrs     = [var.admin_public_cidr]
  kubernetes_version = var.kubernetes_version

  depends_on = [module.iam]
}

# Application worker node group spans the three private subnets.
module "application_nodes" {
  source = "../../modules/nodegroup"

  cluster_name  = module.eks.name
  name          = "application"
  node_role_arn = module.iam.node_role_arn
  subnet_ids    = module.vpc.private_subnet_ids
  instance_type = var.instance_type
  desired       = var.desired_nodes
  labels = {
    workload = "application"
    region   = "mumbai"
  }

  depends_on = [module.eks]
}

# Keep the application image repository in Mumbai.
module "ecr" {
  source = "../../modules/ecr"

  name = "obs-dev-app"
}
# EBS CSI driver with dedicated IRSA permissions.
module "ebs_csi" {
  source = "../../modules/ebs-csi"

  cluster_name = module.eks.name
  oidc_issuer  = module.eks.oidc_issuer
}
