# Capstone — proyecto integrador DevOps

El proyecto que une todo el portafolio en un ciclo completo:

```text
CI pública la imagen web en GHCR (docker-lab)
        │
        ▼
Terraform crea red + EC2 ── user_data clona el repo ── docker compose pull
        │                                                  (fallback build)
        ▼
Web segura sirviendo en :80 público (verificado por HTTP real)
        │
Prometheus + blackbox ──► Alertmanager ──► webhook receptor
   (probe HTTP 200+contenido)        FIRING / RESOLVED verificados
```

## Qué demuestra (con evidencia ejecutada)

1. **Cadena CI → registro → despliegue:** la imagen
   `ghcr.io/giovanna94hg-blip/devops-portfolio-web:latest` la publica
   GitHub Actions (job `publish-ghcr`) y la EC2 la descarga con
   `docker compose pull` (fallback documentado a build local).
2. **Infraestructura como código reutilizada:** el capstone consume los
   módulos `terraform-lab/modules/network` y `modules/server` sin
   duplicar código, con backend S3 propio
   (`capstone/terraform.tfstate` en el mismo bucket privado, lock
   nativo, versionado).
3. **Observabilidad con alerta real:** Prometheus sondea la web con
   blackbox-exporter; al pararla, la regla `CapstoneWebDown` pasó a
   `firing` y el receptor webhook registró `FIRING`/`RESOLVED`
   (severity `critical`) en local.
4. **Ciclo completo en la nube:** `apply` (12 recursos) → web HTTP 200
   en el :80 público en ~90 s de sondeo → `destroy` total (0 instancias
   vivas). Coste del ciclo: minutos de EC2.

## Incidentes reales (documentados a propósito)

- **404 en `/metrics`:** la v1 vigilaba `up==0` con un scrape a nginx,
  que no expone `/metrics` → target `down` permanente aunque la web
  servía bien. Corrección: **blackbox-exporter** (`http_2xx` exigiendo
  200 + el `<title>` esperado) y regla sobre `probe_success`.
- **Puerto equivocado en la EC2:** el compose de `app/` publica
  `127.0.0.1:18080` (loopback, para coexistir con `monitoring-lab` en
  local) — en la instancia eso dejó la web invisible desde fuera
  aunque cloud-init terminó limpio (consola EC2: contenedor `Up`).
  Corrección: `app/docker-compose.ec2.yml` fusionado con `-f` en el
  `user_data` para abrir además el **80 público** (el SG ya lo permitía).

## Arquitectura

| Pieza | Dónde | Rol |
|---|---|---|
| `app/docker-compose.yml` | EC2 y local | Sirve la web de GHCR (fallback build) |
| `app/docker-compose.ec2.yml` | Solo EC2 | Override: puerto 80 público |
| `observability/` | Local (perfil) | Prometheus + blackbox + Alertmanager + receptor |
| `terraform/` | AWS | Red (módulo lab) + EC2 (módulo lab) + key pair + `user_data` que clona el repo |

Variables sensibles (tu IP `/32`, tu clave pública) solo por terminal
(`TF_VAR_…`), jamás en este repo. El state del capstone vive en S3 y
está en `.gitignore` vía `terraform-lab/.gitignore` (raíz del lab);
para el capstone aplica el mismo patrón (ver `terraform/.terraform/`).

## Uso diario

```bash
# Local (observabilidad + web, puertos loopback propios)
docker compose -f observability/docker-compose.yml up -d --build
curl http://127.0.0.1:18080/
curl 'http://127.0.0.1:19090/api/v1/query?query=probe_success'
docker compose -f observability/docker-compose.yml logs alert-receiver

# Nube (con tu perfil y variables en la terminal)
cd terraform
export TF_VAR_ssh_allowed_cidr="$(curl -s https://checkip.amazonaws.com)/32"
export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_ed25519.pub)"
terraform init && terraform apply
curl http://$(terraform output -raw public_ip)/
terraform destroy   # SIEMPRE al terminar (coste)
```

## Costes (orientativos)

- Bucket del state: céntimos/mes (compartido con `terraform-lab`).
- EC2 `t3.micro` mientras exista el capstone: ~$7–8/mes on-demand; el
  ciclo probado duró minutos. Destruir al terminar, siempre.

## Archivos

| Archivo | Qué es |
|---|---|
| `app/docker-compose.yml` · `app/docker-compose.ec2.yml` | Web por GHCR (local loopback / EC2 :80) |
| `observability/docker-compose.yml` | Web + Prometheus + blackbox + Alertmanager + receptor |
| `observability/blackbox.yml` · `prometheus.yml` · `alert-rules.yml` · `alertmanager.yml` | Probe HTTP, scrape y alerta `CapstoneWebDown` |
| `observability/alert-receiver/` | Webhook local (Python stdlib) |
| `terraform/` (`main.tf`, `variables.tf`, `outputs.tf`, `user_data.sh`) | Infra del capstone reutilizando módulos del lab |
