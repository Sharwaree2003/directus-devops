output "instance_ip" {
  value = aws_instance.directus_vm.public_ip
}

output "instance_id" {
  value = aws_instance.directus_vm.id
}

output "directus_url" {
  value = "http://${aws_instance.directus_vm.public_ip}:8055"
}

output "private_key" {
  value     = tls_private_key.directus_key.private_key_pem
  sensitive = true
}

