variable "vpc_id" {
  type        = string
  description = "VPC ID from root module"
}

variable "default_route_table_id" {
  type        = string
  description = "Default route table ID of the VPC"
}

variable "subnet_cidr_block" {
  type        = string
  description = "CIDR block for the public subnet"
}

variable "availability_zone" {
  type        = string
  description = "Availability Zone for the public subnet"
}

variable "env_prefix" {
  type        = string
  description = "Environment prefix for tags"
}
