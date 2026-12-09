variable "environment" {
  description = "Entorno (tag Environment y prefijo de nombres)"
  type        = string
}

variable "project_name" {
  description = "Proyecto (tag Project y prefijo de nombres)"
  type        = string
  default     = "devops-portfolio"
}

variable "vpc_cidr_block" {
  description = "CIDR de la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr_block" {
  description = "CIDR de la única subred pública (debe estar dentro de la VPC)"
  type        = string
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  description = "AZ de la subred pública. Si es null se toma la primera AZ disponible de la región"
  type        = string
  default     = null
}

variable "ssh_allowed_cidr" {
  description = "Único origen permitido para SSH: CIDR de host /32 con tu IP pública (sin default a propósito)"
  type        = string

  validation {
    condition     = can(cidrnetmask(var.ssh_allowed_cidr)) && endswith(var.ssh_allowed_cidr, "/32")
    error_message = "ssh_allowed_cidr debe ser un CIDR /32 valido, por ejemplo \"203.0.113.10/32\" (una sola IP, la tuya)."
  }
}

variable "public_web_cidr" {
  description = "Origen permitido para HTTP/HTTPS (la web es pública)"
  type        = string
  default     = "0.0.0.0/0"
}
