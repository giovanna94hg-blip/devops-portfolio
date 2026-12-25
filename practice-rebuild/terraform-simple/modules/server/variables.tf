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

variable "root_volume_size" {
  description = "Tamaño en GB del volumen raíz EBS"
  type        = number
  default     = 16
}
