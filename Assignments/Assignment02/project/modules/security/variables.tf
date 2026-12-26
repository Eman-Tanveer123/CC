variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "env_prefix" {
  type        = string
  description = "Environment prefix"
}

variable "my_ip" {
  type        = string
  description = "Codespace/client public IPv4 in /32 CIDR"
}
