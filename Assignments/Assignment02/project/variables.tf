terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  type        = string
  description = "AWS region for deployment"
}

variable "availability_zone" {
  type        = string
  description = "Availability Zone for the public subnet"
}

variable "ami_id" {
  type        = string
  description = "Amazon Linux 2023 x86-64 AMI ID"
}

variable "vpc_cidr_block" {
  type        = string
  description = "CIDR block for the VPC"
  validation {
    condition     = can(cidrhost(var.vpc_cidr_block, 0))
    error_message = "vpc_cidr_block must be a valid IPv4 CIDR."
  }
}

variable "subnet_cidr_block" {
  type        = string
  description = "CIDR block for the public subnet inside the VPC"
  validation {
    condition     = can(cidrhost(var.subnet_cidr_block, 0)) && cidrsubnet(var.vpc_cidr_block, 8, 10) != ""
    error_message = "subnet_cidr_block must be a valid IPv4 CIDR within vpc_cidr_block."
  }
}

variable "env_prefix" {
  type        = string
  description = "Environment and naming prefix"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
}

variable "public_key" {
  type        = string
  description = "Path to the SSH public key file"
}

variable "backend_servers" {
  type = list(object({
    name        = string
    suffix      = string
    script_path = string
  }))
  description = "List of Apache backend servers (web-1, web-2, web-3)"
  validation {
    condition = (
      length(var.backend_servers) == 3 &&
      contains([for s in var.backend_servers : s.name], "web-1") &&
      contains([for s in var.backend_servers : s.name], "web-2") &&
      contains([for s in var.backend_servers : s.name], "web-3") &&
      length(distinct([for s in var.backend_servers : s.name])) == 3
    )
    error_message = "backend_servers must contain distinct web-1, web-2, and web-3 entries."
  }
}
