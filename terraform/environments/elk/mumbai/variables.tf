variable "admin_public_cidr" {
  description = "Public IPv4 CIDR allowed to reach the EKS Kubernetes API, normally the Terraform/admin server public IP with /32."
  type        = string
  validation {
    condition     = can(cidrnetmask(var.admin_public_cidr))
    error_message = "admin_public_cidr must be a valid IPv4 CIDR, for example 198.51.100.10/32."
  }
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version. Confirm regional support before deployment."
  type        = string
  default     = "1.33"
}

variable "observability_instance_type" {
  description = "EC2 instance type for observability worker nodes."
  type        = string
  default     = "m6i.large"
}

variable "observability_desired_nodes" {
  description = "Desired total number of observability worker nodes across the three private subnets."
  type        = number
  default     = 3
  validation {
    condition     = var.observability_desired_nodes >= 1
    error_message = "observability_desired_nodes must be at least 1."
  }
}

variable "budget_email" {
  description = "Email address for AWS Budget alerts. Empty disables budget creation."
  type        = string
  default     = ""
}

variable "budget_usd" {
  description = "Monthly AWS cost budget threshold in USD."
  type        = string
  default     = "250"
}
