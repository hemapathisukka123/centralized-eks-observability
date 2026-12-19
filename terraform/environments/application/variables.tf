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

variable "instance_type" {
  description = "EC2 instance type for application worker nodes."
  type        = string
  default     = "t3.large"
}

variable "desired_nodes" {
  description = "Desired total number of application worker nodes across the three private subnets."
  type        = number
  default     = 3
  validation {
    condition     = var.desired_nodes >= 1
    error_message = "desired_nodes must be at least 1."
  }
}
