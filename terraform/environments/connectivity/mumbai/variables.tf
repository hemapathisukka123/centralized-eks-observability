variable "application_cluster_name" {
  description = "Name of the Mumbai application EKS cluster."
  type        = string
  default     = "obs-dev-mumbai-app"
}

variable "observability_cluster_name" {
  description = "Name of the Mumbai observability EKS cluster."
  type        = string
  default     = "obs-dev-mumbai-observability"
}

variable "application_vpc_name" {
  description = "Name tag of the application VPC."
  type        = string
  default     = "obs-dev-mumbai-app"
}

variable "observability_vpc_name" {
  description = "Name tag of the observability VPC."
  type        = string
  default     = "obs-dev-mumbai-observability"
}
