output "server_information" {
  description = "Nombre y entorno del servidor"
  value       = "${var.server_name} - ${var.environment}"
}

output "instance_id" {
  description = "ID de la instancia EC2 creada"
  value       = aws_instance.this.id
}

output "instance_type" {
  description = "Tipo de la instancia EC2 creada"
  value       = aws_instance.this.instance_type
}

output "public_ip" {
  description = "Dirección IP pública de la instancia"
  value       = aws_instance.this.public_ip
}

output "private_ip" {
  description = "Dirección IP privada de la instancia"
  value       = aws_instance.this.private_ip
}

output "availability_zone" {
  description = "Zona de disponibilidad de la instancia"
  value       = aws_instance.this.availability_zone
}
