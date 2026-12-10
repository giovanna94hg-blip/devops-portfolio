terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }

  # Estado remoto en S3 con lock nativo (sin DynamoDB).
  # Los bloques backend no aceptan variables: region fija us-east-1.
  # El perfil de AWS se elige al ejecutar (AWS_PROFILE), no en el codigo.
  # Bucket creado por bootstrap con AWS CLI (ver README.md del lab).
  backend "s3" {
    bucket       = "devops-portfolio-tfstate-782788223481"
    key          = "terraform-lab/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region  = var.region
  profile = var.aws_profile

  # Tags comunes a TODOS los recursos (se fusionan en etiquetado tags_all
  # con los tags propios de cada recurso, que ganan en caso de duplicado).
  default_tags {
    tags = {
      Project   = var.project_name
      Owner     = var.owner
      ManagedBy = "terraform"
    }
  }
}

# Key pair SSH gestionado por Terraform: solo sube la clave publica.
resource "aws_key_pair" "lab" {
  key_name   = var.key_pair_name
  public_key = var.ssh_public_key

  tags = {
    Name = var.key_pair_name
  }
}

locals {
  # user_data opcional: script que instala Docker y levanta la web segura.
  web_user_data = var.enable_web_user_data ? file("${path.module}/user_data/web-docker.sh") : null
}

# Red propia: VPC + subred publica + SG (SSH solo desde tu IP /32).
module "network" {
  source = "./modules/network"

  project_name     = var.project_name
  environment      = var.environment
  ssh_allowed_cidr = var.ssh_allowed_cidr
}

# Instancia EC2: el tag Name sale de server_name (tfvars) o, si es null,
# del entorno. El nombre del bloque (dev_server) es interno y no se ve en AWS.
module "dev_server" {
  source = "./modules/server"

  server_name            = coalesce(var.server_name, var.environment)
  environment            = var.environment
  instance_type          = var.instance_type
  ami_id                 = var.ami_id
  key_name               = aws_key_pair.lab.key_name
  subnet_id              = module.network.public_subnet_id
  vpc_security_group_ids = [module.network.security_group_id]
  enable_monitoring      = var.enable_monitoring
  user_data              = local.web_user_data
  root_volume_size       = var.root_volume_size
}
