# Tests del modulo server (sin AWS real: mock_provider).
# Ejecutar: terraform test  (desde terraform-lab/modules/server)

mock_provider "aws" {}

variables {
  server_name      = "dev"
  environment      = "dev"
  instance_type    = "t3.micro"
  root_volume_size = 16
  ami_id           = "ami-0123456789abcdef0"
}

run "defaults_and_tags" {
  command = plan

  assert {
    condition     = aws_instance.this.instance_type == "t3.micro"
    error_message = "instance_type debe ser t3.micro segun las variables del test"
  }

  assert {
    condition     = aws_instance.this.ami == "ami-0123456789abcdef0"
    error_message = "con ami_id explicito se debe usar tal cual, sin consultar el data source"
  }

  assert {
    condition     = aws_instance.this.tags["Name"] == "dev" && aws_instance.this.tags["Environment"] == "dev"
    error_message = "los tags Name/Environment deben reflejar server_name/environment"
  }

  assert {
    condition     = aws_instance.this.root_block_device[0].volume_size == 16 && aws_instance.this.root_block_device[0].volume_type == "gp3"
    error_message = "el volumen raiz debe ser gp3 de 16 GB (Docker no cabe en 8 GB)"
  }
}

run "instance_type_from_variable" {
  command = plan

  variables {
    instance_type = "t3.small"
  }

  assert {
    condition     = aws_instance.this.instance_type == "t3.small"
    error_message = "instance_type debe seguir a la variable (t3.small en este run)"
  }
}

run "ami_lookup_with_mock" {
  command = plan

  variables {
    ami_id = null # fuerza el data.aws_ami (mockeado en este entorno)
  }

  assert {
    condition     = aws_instance.this.ami != ""
    error_message = "sin ami_id, la AMI debe venir del data source (aunque sea mockeada)"
  }
}
