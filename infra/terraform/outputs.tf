output "public_ip" {
  description = "Public IPv4 address for Snip and the Ansible target."
  value       = aws_instance.snipops.public_ip
}

output "frontend_url" {
  description = "HTTP URL for the Snip frontend."
  value       = "http://${aws_instance.snipops.public_ip}"
}

output "ssh_command" {
  description = "SSH command template for the Ubuntu instance."
  value       = "ssh -i <private-key-path> ubuntu@${aws_instance.snipops.public_ip}"
}
