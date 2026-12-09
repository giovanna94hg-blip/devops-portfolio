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
