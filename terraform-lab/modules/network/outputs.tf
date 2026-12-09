output "vpc_id" {
  description = "ID de la VPC creada"
  value       = aws_vpc.this.id
}

output "public_subnet_id" {
  description = "ID de la subred pública"
  value       = aws_subnet.public.id
}

output "security_group_id" {
  description = "ID del security group de la EC2"
  value       = aws_security_group.ec2.id
}

output "availability_zone" {
  description = "AZ elegida para la subred pública"
  value       = local.az
}
