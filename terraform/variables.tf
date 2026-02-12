variable "aws_region" {
  description = "AWS Region"
  default     = "us-east-1"
}

variable "instance_type" {
  description = "EC2 instance type"
  default     = "t2.micro"
}

variable "admin_email" {
  description = "Directus admin email"
  type        = string
}

variable "admin_password" {
  description = "Directus admin password"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "PostgreSQL password"
  type        = string
  sensitive   = true
}

variable "directus_secret" {
  description = "Directus secret"
  type        = string
  sensitive   = true
}

