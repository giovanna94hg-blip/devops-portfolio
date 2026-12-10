output "web_url" {
  description = "URL publica de la web del capstone (puerto 80)"
  value       = "http://${module.server.public_ip}/"
}

output "instance_id" {
  description = "ID de la EC2 del capstone"
  value       = module.server.instance_id
}

output "public_ip" {
  description = "IP publica de la EC2"
  value       = module.server.public_ip
}

output "ssh_command" {
  description = "Comando SSH listo para copiar"
  value       = "ssh -i ${var.ssh_private_key_path} ec2-user@${module.server.public_ip}"
}
