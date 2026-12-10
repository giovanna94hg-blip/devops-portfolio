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

variable "project_name" {
  description = "Proyecto (tag Project por defecto en todos los recursos)"
  type        = string
  default     = "devops-portfolio"
}

variable "owner" {
  description = "Propietario (tag Owner por defecto en todos los recursos)"
  type        = string
  default     = "Giovanna"
}

variable "key_pair_name" {
  description = "Nombre del key pair de AWS para SSH (gestionado por aws_key_pair)"
  type        = string
  default     = "devops-lab"
}

variable "ssh_public_key" {
  description = "Tu clave SSH publica (contenido .pub). Se pasa al ejecutar con TF_VAR_ssh_public_key; la privada nunca sale de tu Mac"
  type        = string

  validation {
    condition     = startswith(var.ssh_public_key, "ssh-ed25519") || startswith(var.ssh_public_key, "ssh-rsa") || startswith(var.ssh_public_key, "ecdsa-sha2-nistp256")
    error_message = "ssh_public_key debe ser una clave publica OpenSSH valida (ssh-ed25519 / ssh-rsa / ecdsa-…), por ejemplo el contenido de ~/.ssh/id_ed25519.pub."
  }
}

variable "ssh_private_key_path" {
  description = "Ruta local de tu clave privada SSH (solo para construir el output ssh_command)"
  type        = string
  default     = "~/.ssh/id_ed25519"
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

variable "root_volume_size" {
  description = "GB del volumen raíz EBS de la EC2 (Docker + imagenes necesitan >8 GB)"
  type        = number
  default     = 8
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

# El key pair ya no es una variable suelta (key_name): lo proporciona
# el recurso aws_key_pair.lab (main.tf) desde ssh_public_key.

# La subred y el security group ya no son variables: los aporta
# modules/network (subnet_id / vpc_security_group_ids del modulo server).
