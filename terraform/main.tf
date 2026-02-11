# Configure Provider
provider "aws" {
  region = var.aws_region
}

# Generating SSH Key 
resource "tls_private_key" "directus_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Register the Public Key in AWS
resource "aws_key_pair" "directus_keypair" {
  key_name   = "directus-key"
  public_key = tls_private_key.directus_key.public_key_openssh
}

# Getting the Latest Ubuntu version ami
data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

# Creating Security Group
resource "aws_security_group" "directus_sg" {
  name = "directus-sg"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Directus"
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


# User Data Script (Installing docker Automatically)
locals {
  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y docker.io docker-compose
              systemctl enable docker
              systemctl start docker
              usermod -aG docker ubuntu
              EOF
}


# Creating EC2 Instance
resource "aws_instance" "directus_vm" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t2.micro"

  key_name               = aws_key_pair.directus_keypair.key_name
  vpc_security_group_ids = [aws_security_group.directus_sg.id]

  user_data = local.user_data

  tags = {
    Name = "Directus-Server"
  }
}



