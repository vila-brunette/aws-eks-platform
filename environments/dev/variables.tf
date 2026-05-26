variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "environment" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "cluster_version" {
  type    = string
  default = "1.29"
}

variable "vpc_cidr" {
  type = string
}

variable "node_instance_types" {
  type = list(string)
}

variable "node_disk_size" {
  type    = number
  default = 20
}

variable "desired_size" {
  type = number
}

variable "min_size" {
  type = number
}

variable "max_size" {
  type = number
}

variable "developer_cidrs" {
  description = "CIDR ranges allowed to hit the public EKS endpoint in dev"
  type        = list(string)
  default     = []
}
