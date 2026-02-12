# Generate the SSH Key
resource "tls_private_key" "ssh_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Register the Key with AWS
resource "aws_key_pair" "deployer" {
  key_name   = "directus-deployer-key"
  public_key = tls_private_key.ssh_key.public_key_openssh
}

# Create Security Group
resource "aws_security_group" "directus_sg" {
  name        = "directus-access"
  description = "Allow SSH and Directus ports"

  ingress {
    from_port   = 22
    to_port     = 22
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

# Create the VM
resource "aws_instance" "directus_server" {
  ami           = "ami-0c7217cdde317cfec" # Ubuntu 22.04 LTS (Update based on your region)
  instance_type = "t2.micro"
  key_name      = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.directus_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              apt-get update
              apt-get install -y docker.io docker-compose
              systemctl start docker
              usermm -aG docker ubuntu
              EOF

  tags = { Name = "Directus-Assessment" }
}

# OUTPUTS (The pipeline needs these!)
output "public_ip" {
  value = aws_instance.directus_server.public_ip
}

output "private_key" {
  value     = tls_private_key.ssh_key.private_key_pem
  sensitive = true
}
