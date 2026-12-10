terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }

  # Mismo bucket privado que terraform-lab, clave propia del capstone.
  # Los bloques backend no aceptan variables: region y bucket fijos.
  backend "s3" {
    bucket       = "devops-portfolio-tfstate-782788223481"
    key          = "capstone/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region  = var.region
  profile = var.aws_profile

  default_tags {
    tags = {
      Project   = var.project_name
      Owner     = var.owner
      ManagedBy = "terraform"
    }
  }
}

locals {
  web_user_data = file("${path.module}/user_data.sh")
}

module "network" {
  source = "../../terraform-lab/modules/network"

  project_name     = var.project_name
  environment      = var.environment
  ssh_allowed_cidr = var.ssh_allowed_cidr
}

resource "aws_key_pair" "lab" {
  key_name   = var.key_pair_name
  public_key = var.ssh_public_key

  tags = {
    Name = var.key_pair_name
  }
}

module "server" {
  source = "../../terraform-lab/modules/server"

  server_name            = "capstone"
  environment            = var.environment
  instance_type          = var.instance_type
  key_name               = aws_key_pair.lab.key_name
  subnet_id              = module.network.public_subnet_id
  vpc_security_group_ids = [module.network.security_group_id]
  user_data              = local.web_user_data
  root_volume_size       = var.root_volume_size
}
