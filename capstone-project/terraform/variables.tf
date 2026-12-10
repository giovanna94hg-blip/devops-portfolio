variable "region" {
  description = "Region de AWS"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "Perfil de AWS CLI (null = cadena por defecto)"
  type        = string
  default     = null
}

variable "project_name" {
  description = "Proyecto (tag Project)"
  type        = string
  default     = "devops-portfolio-capstone"
}

variable "owner" {
  description = "Propietario (tag Owner)"
  type        = string
  default     = "Giovanna"
}

variable "environment" {
  description = "Entorno"
  type        = string
  default     = "dev"
}

variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t3.micro"
}

variable "root_volume_size" {
  description = "GB del volumen raiz (Docker + imagenes)"
  type        = number
  default     = 16
}

variable "key_pair_name" {
  description = "Nombre del key pair SSH"
  type        = string
  default     = "devops-lab"
}

variable "ssh_public_key" {
  description = "Clave publica SSH (contenido .pub; la privada nunca sale de tu Mac)"
  type        = string

  validation {
    condition     = startswith(var.ssh_public_key, "ssh-ed25519") || startswith(var.ssh_public_key, "ssh-rsa") || startswith(var.ssh_public_key, "ecdsa-sha2-nistp256")
    error_message = "ssh_public_key debe ser una clave publica OpenSSH valida."
  }
}

variable "ssh_private_key_path" {
  description = "Ruta local de la clave privada (solo para el output ssh_command)"
  type        = string
  default     = "~/.ssh/id_ed25519"
}

variable "ssh_allowed_cidr" {
  description = "Tu IP publica /32 para SSH (sin default en el repo)"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr)) && endswith(var.ssh_allowed_cidr, "/32")
    error_message = "ssh_allowed_cidr debe ser un CIDR /32 valido (una sola IP, la tuya)."
  }
}
