variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "directus-project"
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to SSH (use 0.0.0.0/0 for assessment)"
  type        = string
  default     = "0.0.0.0/0"
}

