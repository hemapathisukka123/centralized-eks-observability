variable "name" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "cluster_role_arn" {
  type = string
}

variable "endpoint_cidrs" {
  type = list(string)
}

variable "kubernetes_version" {
  type = string
}
