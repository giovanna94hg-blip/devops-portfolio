# Terraform Lab — EC2 en AWS con estado remoto en S3

Infraestructura como código que crea una instancia EC2 (Amazon Linux 2023)
mediante un módulo reutilizable, con el **estado remoto en S3** (cifrado,
versionado y con lock nativo) y entornos `dev`/`prod` por `tfvars`.

## Arquitectura

```text
main.tf ──► módulos/network ──► VPC + subred pública + SG ──► EC2
   │            (SSH solo desde tu IP /32; HTTP/HTTPS públicos)
   │
   ├──► módulos/server ──► aws_instance (EC2)
   │              │
   │              └── data.aws_ami: última Amazon Linux 2023 x86_64
   │                    (solo si no se pasa ami_id)
   └── backend "s3" ──► bucket privado ──► estado + lock nativo
```

- El módulo `modules/network/` crea la VPC `10.0.0.0/16`, una subred
  pública `10.0.1.0/24` con IP pública automática, Internet Gateway, ruta
  por defecto y el security group de la EC2 (SSH solo desde tu IP `/32`,
  HTTP/HTTPS públicos, egreso libre). Aplicado y destruido el 2026-12-09
  (con la IP real tomada en la terminal, nunca impresa ni commiteada):
  el apply creó los 11 recursos, la CLI confirmó VPC/subnet/SG/EC2 con
  las reglas esperadas (SSH solo `/32`), el plan dio *No changes* y el
  destroy posterior los eliminó todos (0 instancias vivas).
- El módulo `modules/server/` recibe nombre, entorno, tipo de instancia, AMI
  opcional, key pair, subnet y security groups opcionales, y expone outputs
  útiles (ID, IPs pública/privada, AZ, tipo).
- `dev.tfvars` usa `t3.micro` con `server_name = "dev"`;
  `prod.tfvars` usa `t3.small` con `server_name = "prod"` (ver *Corrección
  dev/prod* abajo).
- El provider toma el perfil de AWS por variables al ejecutar
  (`TF_VAR_aws_profile` / `AWS_PROFILE`), nunca escrito en el código.
- **Web por `user_data`** (`enable_web_user_data = true` en `dev.tfvars`):
  el script `user_data/web-docker.sh` instala Docker en la EC2, baja los
  plugins oficiales pineados de Compose (v5.8.1) y Buildx (v0.39.1 —
  Compose v5 lo exige para `build` y AL2023 no lo trae), escribe en
  `/opt/devops-lab` los archivos de `docker-lab/` (`Dockerfile.secure`,
  `nginx.conf.secure`, `index.html`) y los levanta por Compose en
  `80:8080`. Publicación en GHCR activa desde 2026-12-10: el script
  intenta `docker compose pull` de
  `ghcr.io/giovanna94hg-blip/devops-portfolio-web:latest` (publicada por
  CI con tag `sha-<commit>`) y solo si el pull falla construye localmente
  con los archivos embebidos (fallback). Ciclo real con GHCR ejecutado:
  apply (12 recursos) → web HTTP 200 en ~80s → destroy total; la consola
  serial no entregó salida en esta ocasión, así que el camino exacto
  (pull vs fallback) no quedó distinguido sin SSH — el manifest sí se
  verificó accesible anónimamente con `docker manifest inspect`.
- **Ciclo real con web (2026-12-09):** el primer arranque falló en
  cloud-init (`compose build requires buildx`) — diagnosticado con
  `aws ec2 get-console-output`, sin SSH. Corregido el script, la instancia
  se reemplazó con `terraform apply -replace=module.dev_server.aws_instance.this`
  (cambiar `user_data` en el provider v6 es *in-place* y no re-ejecuta
  cloud-init en una instancia viva). La web respondió HTTP 200 con el
  contenido esperado en ~1 min de sondeo; después, destroy total
  (0 instancias vivas, state remoto vacío).

## Tags comunes y acceso SSH

- **`default_tags` del provider:** `Project` (var `project_name`), `Owner`
  (var `owner`) y `ManagedBy = "terraform"` se aplican a *todos* los
  recursos y se fusionan en `tags_all` con los tags propios de cada uno
  (`Name`, `Environment`). Verificado en el plan: `Owner` aparece en los
  `tags_all` de los recursos del stack.
- **Key pair gestionado por Terraform** (`aws_key_pair.lab`): se crea desde
  `var.ssh_public_key`, que se pasa al ejecutar con
  `TF_VAR_ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)"` — la clave
  *privada* nunca sale de tu Mac ni entra a Git (en el state solo queda la
  pública, dentro del bucket privado). La variable valida el formato
  OpenSSH (una clave inventada hace fallar el plan).
- **Output `ssh_command`:** tras un apply, `terraform output ssh_command`
  imprime el comando listo para copiar
  (`ssh -i ~/.ssh/id_ed25519 ec2-user@<ip>`), y el SG solo permite ese
  puerto desde tu IP `/32`.
- **Ciclo SSH (2026-12-09) — qué se probó y qué no:** se aplicaron los 12
  recursos y se verificó por API que la consola de la instancia instala
  la clave en `authorized_keys` (`devops-lab`) y que los tags completos
  llegan a la EC2. Dos hallazgos reales: (1) el disco raíz de 8 GB se
  llenó en el build de Docker (`no space left on device` al registrar la
  capa de `nginx:1.27`) — corregido con `root_volume_size = 16` (gp3) en
  el módulo server, tras lo cual la web respondió HTTP 200; (2) el
  login SSH desde el entorno del asistente dio timeout porque esa red
  tiene **dos egresos públicos** (proxy vs conexión directa) y el socket
  SSH sale por una IP distinta a la del `/32` capturado. **Pendiente:**
  verificar el login desde una terminal normal (`ssh $(terraform output
  -raw ssh_command)` tras un apply), donde el egreso es único. Todo se
  destruyó en la misma sesión (0 vivas; key pair eliminado).

## Backend remoto (S3 + lock nativo)

| Ajuste | Valor |
|---|---|
| Bucket | `devops-portfolio-tfstate-782788223481` |
| Región | `us-east-1` (fija: los bloques `backend` no aceptan variables) |
| Clave | `terraform-lab/terraform.tfstate` |
| Cifrado | `encrypt = true` (SSE-S3 en el bucket) |
| Lock | `use_lockfile = true` (lock nativo S3, sin DynamoDB) |
| Versionado | Activado (recuperación del state + requisito del lock) |
| Acceso público | Bloqueado a nivel de bucket (4 ajustes en `true`) |
| Tags | `Project=devops-portfolio`, `Owner=Giovanna`, `ManagedBy=aws-cli-bootstrap` |

El bucket es infraestructura de *bootstrap*: se creó una vez con AWS CLI
(no con Terraform, porque el state no puede alojarse en un bucket que aún
no existe) y quedó endurecido con bloqueo público, versionado y cifrado:

```bash
aws s3api create-bucket --bucket <bucket> --region us-east-1
aws s3api put-public-access-block --bucket <bucket> \
  --public-access-block-configuration '{"BlockPublicAcls":true,"IgnorePublicAcls":true,"BlockPublicPolicy":true,"RestrictPublicBuckets":true}'
aws s3api put-bucket-versioning --bucket <bucket> \
  --versioning-configuration Status=Enabled
aws s3api put-bucket-encryption --bucket <bucket> \
  --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
```

### Migración desde el estado local (ejecutada el 2026-12-09)

1. Respaldo de los state locales **fuera del repo** (con SHA-256).
2. `terraform init -migrate-state` → copia todos los workspaces a S3.
3. Hallazgo al verificar: el state migrado contenía una EC2 creada contra
   un entorno *mock* local; la API real la rechazó al refrescar
   (`InvalidInstanceID.Malformed`) y la cuenta no tiene EC2 en
   `us-east-1`. Se retiró esa instancia ficticia del state remoto con
   `terraform state rm` (sin tocar AWS).
4. Resultado: `terraform plan` en verde proponiendo **crear** la EC2 de la
   configuración (1 to add).
5. **Ciclo apply→destroy real (2026-12-09):** `apply` creó la `t3.micro`
   (`running` en `us-east-1c`, tags `Name=dev`/`Environment=dev` e IP
   pública verificados por AWS CLI); el `plan` posterior dio
   *No changes* (state ≡ realidad) y el `destroy` de la misma sesión la
   eliminó: 0 instancias vivas (`terminated` residual de la API, sin
   coste) y state remoto sin recursos gestionados. Coste del ciclo:
   minutos de EC2.

Los archivos `terraform.tfstate*` que puedan quedar en local están en
`.gitignore`: el state contiene IDs e IPs reales y no debe entrar a Git
(sí se commitea `.terraform.lock.hcl`, que fija la versión del provider).

## Uso diario

```bash
cd terraform-lab
export AWS_PROFILE=personal          # tu perfil; el backend no lee variables
export TF_VAR_ssh_allowed_cidr="$(curl -s https://checkip.amazonaws.com)/32"
export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)"
# Ojo: captura la IP por la MISMA ruta por la que saldra tu SSH. Si tienes
# proxy/VPN con doble egreso, captura sin el (curl sin *_proxy) o saldra
# por otra IP y el SG descartara el SYN (timeout, no refused).
terraform init
terraform plan  -var-file=dev.tfvars   # o prod.tfvars
terraform apply -var-file=dev.tfvars   # crea la EC2 (genera coste: ver abajo)
terraform destroy -var-file=dev.tfvars # SIEMPRE al terminar de practicar
```

Outputs tras un `apply`: `dev_public_ip`, `dev_instance_id`,
`dev_availability_zone`, etc. (ver `outputs.tf`).

## Costes estimados (sustancialmente orientativos)

- Bucket de state: céntimos al mes (state de KBs; versionar es casi gratis).
- EC2 si se aplica: `t3.micro` ≈ $7–8/mes y `t3.small` ≈ $15/mes a precio
  on-demand en `us-east-1` (pueden aplicar free tier según la cuenta).
  Confirmar siempre con `terraform plan` + la calculadora de AWS, y
  **destruir al terminar**.

## Corrección dev/prod (2026-12-09)

Antes, `main.tf` pasaba `server_name = "dev"` fijo: con `prod.tfvars`
cambiaban el tipo y el entorno, pero el tag `Name` seguía siendo `dev`.
Ahora el nombre es una variable con fallback:

```hcl
# variables.tf
variable "server_name" {
  type    = string
  default = null # si es null se usa environment
}

# main.tf
server_name = coalesce(var.server_name, var.environment)
```

Verificado con tres planes (sin apply): `dev.tfvars` → `Name = "dev"`,
`t3.micro`; `prod.tfvars` → `Name = "prod"`, `Environment = "production"`,
`t3.small`; solo `-var=environment=production` → `Name = "production"`
(fallback). El bloque del módulo se sigue llamando `dev_server` a propósito:
es un nombre interno de Terraform (renombrarlo exigiría un bloque `moved`
en el state) y no es visible en AWS.

## CI con GitHub Actions (solo lectura)

Workflow raíz `.github/workflows/terraform-ci.yml`, disparado por cambios
en `terraform-lab/**` (push/PR a `main`) o manualmente:

- **`fmt-and-validate`** (sin credenciales): `terraform fmt -check`,
  `init -backend=false`, `validate`.
- **`plan`** (con credenciales): `init` contra el backend S3 real y
  `terraform plan … -detailed-exitcode`. **Nunca hay `apply` en CI.**
  Las variables de validación estricta (IP `/32`, clave pública) se
  satisfacen con valores dummy con forma válida: suficientes para un
  plan de lectura con el state vacío, sin filtrar datos reales.

La identidad de CI es el usuario IAM dedicado `github-terraform-ci` con la
política mínima versionada en `ci/tf-ci-policy.json` (adjunta antes de
crear su access key): lectura `Describe/Get/List`, acceso S3 acotado al
bucket del state y a su clave (incl. `.tflock` para el lock nativo), y
denegación explícita de `iam:*`, `TerminateInstances`, `RunInstances`,
etc. Las credenciales viven solo en los *secrets* del repo de GitHub
(`AWS_ACCESS_KEY_ID`/`AWS_SECRET_ACCESS_KEY`), cargadas por la operadora
desde su terminal; jamás en el código ni en el historial.

> **Nota de seguridad (2026-12-09):** al crear la primera access key del
> usuario CI, su ID se imprimió por pantalla durante la sesión de trabajo.
> Se rotó en el acto (borrada en AWS y recreada sin imprimir valores; el
> secreto viajó por archivo temporal `600` de disco a `gh secret set`, sin
> pasar por el chat). El ID solo no sirve sin el secreto, pero es buena
> práctica no exponerlo: **nunca imprimas material de credenciales**.

Primer run verde verificado (2026-12-10): ambos jobs en éxito
(`fmt-and-validate` 21s, `plan` 16s) tras cargar los secretos; el run
previo sin credenciales falló correctamente en `init`
(*No valid credential sources found*) sin aplicar nada.

## Tests nativos (`terraform test`)

Suites con `mock_provider "aws"` (sin tocar AWS ni necesitar
credenciales), ejecutables en local y en CI:

```bash
terraform -chdir=modules/server test
terraform -chdir=modules/network test
```

- **`modules/server/tests/server.tftest.hcl`** (3 runs): tipo de instancia
  por variable, AMI explícita respetada, tags `Name`/`Environment`,
  volumen raíz gp3/16, y lookup de AMI mockeado.
- **`modules/network/tests/network.tftest.hcl`** (3 runs): CIDRs de
  VPC/subred, IP pública automática, reglas del SG (SSH solo `/32`, HTTP
  público), asociación route↔subnet (con `override_resource` +
  `override_during = plan` para fijar IDs conocidos), y un
  `expect_failures` que prueba que `0.0.0.0/0` es rechazado.

La CI (`.github/workflows/terraform-ci.yml`) ejecuta ambos suites en el
job `tests` (matriz por módulo) **sin credenciales**, junto a
`fmt`/`validate` y el `plan` solo-lectura.

> Nota de depuración: el primer fallo real al escribir estos tests
> destapó que `coalesce(var.az, data...names[0])` evalúa ambos lados y
> revienta si el data source devuelve lista vacía. Se corrigió a un
> condicional perezoso con `try(...)` en `modules/network/main.tf`.

## Archivos

| Archivo | Qué es |
|---|---|
| `main.tf` | Provider AWS + backend S3 + módulo `dev_server` |
| `variables.tf` / `outputs.tf` | Variables tipadas y salidas de conexión |
| `dev.tfvars` / `prod.tfvars` | Valores por entorno (sin secretos) |
| `modules/server/` | Módulo reutilizable de EC2 (data AMI + instancia) |
| `modules/network/` | Módulo de red: VPC, subred pública, IGW, rutas y SG con SSH /32 |
| `user_data/web-docker.sh` | cloud-init: Docker + Compose/Buildx pineados + web segura en `/opt/devops-lab` |
| `.terraform.lock.hcl` | Versiones fijadas del provider AWS (sí va a Git) |
| `ci/tf-ci-policy.json` | Política IAM mínima del usuario de CI (`github-terraform-ci`) |
| `modules/server/tests/` · `modules/network/tests/` | Suites `terraform test` con `mock_provider` (sin AWS real) |
