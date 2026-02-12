output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.directus.id
}

output "instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.directus.public_ip
}

output "directus_url" {
  description = "URL to access Directus"
  value       = "http://${aws_instance.directus.public_ip}:8055"
}

output "ssh_private_key" {
  description = "Private SSH key to connect to the server"
  value       = tls_private_key.ssh_key.private_key_pem
  sensitive   = true
}

output "ssh_command" {
  description = "SSH command to connect to the server"
  value       = "ssh -i ssh_key.pem ubuntu@${aws_instance.directus.public_ip}"
}

