# Provider
provider "aws" {
  region = var.aws_region
}

# Generate TLS key pair
resource "tls_private_key" "directus_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "directus_key_pair" {
  key_name   = "directus_key"
  public_key = tls_private_key.directus_key.public_key_openssh
}

# Security Group - Allow SSH(22), HTTP(80), Directus(8055)
resource "aws_security_group" "directus_sg" {
  name        = "directus_sg"
  description = "Allow SSH, HTTP, Directus"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # For assessment, allow all. For production, restrict to your IP
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 8055
    to_port     = 8055
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Ubuntu EC2 Instance with Docker
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_instance" "directus_server" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  key_name      = aws_key_pair.directus_key_pair.key_name
  security_groups = [aws_security_group.directus_sg.name]

  user_data = <<-EOF
              #!/bin/bash
              apt-get update -y
              apt-get install -y docker.io docker-compose
              systemctl enable docker
              systemctl start docker
              EOF

  tags = {
    Name = "directus-server"
  }
}

# Outputs
output "instance_ip" {
  value = aws_instance.directus_server.public_ip
}

output "instance_id" {
  value = aws_instance.directus_server.id
}

output "private_key" {
  value     = tls_private_key.directus_key.private_key_pem
  sensitive = true
}

output "directus_url" {
  value = "http://${aws_instance.directus_server.public_ip}:8055"
}

