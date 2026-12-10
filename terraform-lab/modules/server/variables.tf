variable "server_name" {
  description = "Nombre del servidor (tag Name)"
  type        = string
}

variable "environment" {
  description = "Entorno del servidor (tag Environment)"
  type        = string
}

variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t3.micro"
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

variable "user_data" {
  description = "Script cloud-init para la EC2 (user_data). Si es null, la instancia arranca sin script"
  type        = string
  default     = null
}

variable "root_volume_size" {
  description = "Tamaño en GB del volumen raíz EBS (8 GB de serie se llena con Docker + imagenes)"
  type        = number
  default     = 8
}

variable "subnet_id" {
  description = "Subnet ID (si es null se usa la de la VPC por defecto)"
  type        = string
  default     = null
}

variable "vpc_security_group_ids" {
  description = "Security groups a asociar (si está vacío se usa el de la VPC por defecto)"
  type        = list(string)
  default     = []
}

variable "enable_monitoring" {
  description = "Activar monitoreo detallado de EC2"
  type        = bool
  default     = false
}
