variable "region" {
  description = "Región de AWS"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "Perfil de AWS CLI a usar (null = cadena por defecto: env vars, perfil default / login session)"
  type        = string
  default     = null
}

variable "ssh_allowed_cidr" {
  description = "Tu IP publica como /32 para SSH. Sin default: pasala al ejecutar (TF_VAR_ssh_allowed_cidr), nunca la escribas en un tfvars del repo."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr)) && endswith(var.ssh_allowed_cidr, "/32")
    error_message = "ssh_allowed_cidr debe ser un CIDR /32 valido (una sola IP, la tuya)."
  }
}

variable "server_name" {
  description = "Nombre del servidor (tag Name). Si es null se usa el entorno (environment)."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t3.micro"
}

variable "environment" {
  description = "Entorno de despliegue"
  type        = string
  default     = "dev"
}

variable "enable_web_user_data" {
  description = "Si es true, la EC2 instala Docker por user_data y levanta la web segura de docker-lab en el puerto 80"
  type        = bool
  default     = false
}

variable "enable_monitoring" {
  description = "Activar monitoreo detallado"
  type        = bool
  default     = false
}

variable "ami_id" {
  description = "AMI a utilizar. Si es null se busca la última Amazon Linux 2023 x86_64"
  type        = string
  default     = null
}

variable "key_name" {
  description = "Nombre del key pair para SSH (opcional)"
  type        = string
  default     = null
}

# La subred y el security group ya no son variables: los aporta
# modules/network (subnet_id / vpc_security_group_ids del modulo server).
