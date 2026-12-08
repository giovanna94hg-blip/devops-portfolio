terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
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
