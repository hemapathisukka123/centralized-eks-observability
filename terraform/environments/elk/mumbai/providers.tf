provider "aws" {
  region              = "ap-south-1"
  allowed_account_ids = ["739313556325"]

  default_tags {
    tags = {
      Project     = "centralized-eks-observability"
      Environment = "dev"
      Region      = "Mumbai"
      ManagedBy   = "Terraform"
    }
  }
}
