variable "vpc_id" {
  type = string
}

variable "name" {
  type = string
}

variable "allowed_cidrs" {
  type = list(string)
}
