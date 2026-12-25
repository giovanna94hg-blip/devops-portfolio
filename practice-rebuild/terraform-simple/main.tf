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

module "server" {
  source = "./modules/server"

  server_name      = coalesce(var.server_name, var.environment)
  environment      = var.environment
  instance_type    = var.instance_type
  ami_id           = var.ami_id
  key_name         = var.key_name
  root_volume_size = var.root_volume_size
}
