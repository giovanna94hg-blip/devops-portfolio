output "server_information" {
  description = "Nombre y entorno del servidor"
  value       = module.server.server_information
}

output "instance_id" {
  description = "ID de la instancia EC2 creada"
  value       = module.server.instance_id
}

output "instance_type" {
  description = "Tipo de la instancia EC2 creada"
  value       = module.server.instance_type
}

output "public_ip" {
  description = "Dirección IP pública de la instancia"
  value       = module.server.public_ip
}

output "private_ip" {
  description = "Dirección IP privada de la instancia"
  value       = module.server.private_ip
}

output "availability_zone" {
  description = "Zona de disponibilidad de la instancia"
  value       = module.server.availability_zone
}
