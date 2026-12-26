variable "env_prefix" {
  type        = string
  description = "Environment prefix for naming and tags"
}

variable "instance_name" {
  type        = string
  description = "Instance name (e.g., nginx-proxy, web-1, web-2, web-3)"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
}

variable "ami_id" {
  type        = string
  description = "Amazon Linux 2023 x86-64 AMI ID"
}

variable "availability_zone" {
  type        = string
  description = "Availability Zone for the EC2 instance"
}

variable "subnet_id" {
  type        = string
  description = "Subnet ID where the instance will launch"
}

variable "security_group_id" {
  type        = string
  description = "Security group ID attached to the instance"
}

variable "public_key" {
  type        = string
  description = "Path to the SSH public key file"
}

variable "script_path" {
  type        = string
  description = "Relative path to the User Data template script"
}

variable "instance_suffix" {
  type        = string
  description = "Unique suffix for key pair and naming"
}

variable "common_tags" {
  type        = map(string)
  description = "Common tags merged with resource Name tag"
}
