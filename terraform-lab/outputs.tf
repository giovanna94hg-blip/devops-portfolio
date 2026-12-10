output "mensaje" {
  description = "Confirmación de que Terraform funciona"
  value       = "Mi primer proyecto Terraform funciona"
}

output "environment_name" {
  description = "Entorno seleccionado"
  value       = var.environment
}

output "selected_instance_type" {
  description = "Tipo de instancia seleccionado"
  value       = var.instance_type
}

output "dev_server_info" {
  description = "Nombre y entorno del servidor de desarrollo"
  value       = module.dev_server.server_information
}

output "dev_instance_id" {
  description = "ID de la instancia EC2 'dev'"
  value       = module.dev_server.instance_id
}

output "dev_instance_type" {
  description = "Tipo de la instancia EC2 'dev'"
  value       = module.dev_server.instance_type
}

output "dev_public_ip" {
  description = "IP pública de la instancia 'dev'"
  value       = module.dev_server.public_ip
}

output "dev_private_ip" {
  description = "IP privada de la instancia 'dev'"
  value       = module.dev_server.private_ip
}

output "dev_availability_zone" {
  description = "Zona de disponibilidad de la instancia 'dev'"
  value       = module.dev_server.availability_zone
}

output "network_vpc_id" {
  description = "ID de la VPC propia"
  value       = module.network.vpc_id
}

output "network_public_subnet_id" {
  description = "ID de la subred pública propia"
  value       = module.network.public_subnet_id
}

output "network_security_group_id" {
  description = "ID del security group de la EC2"
  value       = module.network.security_group_id
}

output "ssh_command" {
  description = "Comando SSH listo para copiar (requiere tu clave privada local en ssh_private_key_path; el SG solo permite tu IP /32)"
  value       = "ssh -i ${var.ssh_private_key_path} ec2-user@${module.dev_server.public_ip}"
}
