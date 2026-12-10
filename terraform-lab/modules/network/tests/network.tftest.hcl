# Tests del modulo network (sin AWS real: mock_provider).
# Ejecutar: terraform test  (desde terraform-lab/modules/network)

mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = {
      names = ["us-east-1a", "us-east-1b", "us-east-1c"]
    }
  }
}

variables {
  environment       = "dev"
  project_name      = "devops-portfolio"
  ssh_allowed_cidr  = "203.0.113.10/32"
  availability_zone = "us-east-1a"
}

run "vpc_and_public_subnet" {
  command = plan

  assert {
    condition     = aws_vpc.this.cidr_block == "10.0.0.0/16"
    error_message = "la VPC debe usar 10.0.0.0/16 por defecto"
  }

  assert {
    condition     = aws_subnet.public.map_public_ip_on_launch == true
    error_message = "la subred publica debe asignar IP publica al lanzar instancias"
  }

  assert {
    condition     = aws_subnet.public.cidr_block == "10.0.1.0/24" && aws_subnet.public.availability_zone == "us-east-1a"
    error_message = "la subred debe ser 10.0.1.0/24 en la AZ indicada"
  }

  assert {
    condition     = aws_vpc.this.enable_dns_hostnames == true
    error_message = "la VPC debe tener DNS hostnames activado"
  }
}

run "security_group_rules" {
  command = plan

  # Fija IDs conocidos en plan para poder asertar el cableado interno.
  override_resource {
    override_during = plan
    target          = aws_subnet.public
    values = {
      id = "subnet-0123456789abcdef0"
    }
  }

  override_resource {
    override_during = plan
    target          = aws_route_table.public
    values = {
      id = "rtb-0123456789abcdef0"
    }
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.ssh.cidr_ipv4 == "203.0.113.10/32" && aws_vpc_security_group_ingress_rule.ssh.from_port == 22
    error_message = "SSH debe quedar limitado al /32 del operador en el puerto 22"
  }

  assert {
    condition     = aws_vpc_security_group_ingress_rule.http.from_port == 80 && aws_vpc_security_group_ingress_rule.http.cidr_ipv4 == "0.0.0.0/0"
    error_message = "HTTP debe ser publico (0.0.0.0/0) en el puerto 80"
  }

  assert {
    condition     = aws_route_table_association.public.subnet_id == "subnet-0123456789abcdef0" && aws_route_table_association.public.route_table_id == "rtb-0123456789abcdef0"
    error_message = "la route table publica debe asociarse a la subred publica (IDs fijados por override_resource)"
  }
}

run "ssh_open_to_world_is_rejected" {
  command = plan

  variables {
    ssh_allowed_cidr = "0.0.0.0/0"
  }

  expect_failures = [
    var.ssh_allowed_cidr,
  ]
}
