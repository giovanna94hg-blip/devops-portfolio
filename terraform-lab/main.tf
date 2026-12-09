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
}

# Instancia de desarrollo: t3.micro llamada "dev" (con dev.tfvars o con los defaults).
module "dev_server" {
  source = "./modules/server"

  server_name            = "dev"
  environment            = var.environment
  instance_type          = var.instance_type
  ami_id                 = var.ami_id
  key_name               = var.key_name
  subnet_id              = var.subnet_id
  vpc_security_group_ids = var.vpc_security_group_ids
  enable_monitoring      = var.enable_monitoring
}
