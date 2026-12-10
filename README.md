# Portafolio DevOps — Giovanna

**Junior DevOps / Cloud Engineer** en formación práctica: contenedores,
orquestación, infraestructura como código en AWS y observabilidad.
Este repositorio reúne mis laboratorios y proyectos con evidencia real
(comandos, configuraciones y salidas), no solo teoría.

![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge)
![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?style=for-the-badge)
![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge)
![AWS](https://img.shields.io/badge/AWS-FF9900?style=for-the-badge)
![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?style=for-the-badge)
![Grafana](https://img.shields.io/badge/Grafana-F46800?style=for-the-badge)
![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-2088FF?style=for-the-badge)
![Linux](https://img.shields.io/badge/Linux-FCC624?style=for-the-badge)
![Docker CI](https://github.com/giovanna94hg-blip/devops-portfolio/actions/workflows/docker-ci.yml/badge.svg?style=flat-square)
![Terraform CI](https://github.com/giovanna94hg-blip/devops-portfolio/actions/workflows/terraform-ci.yml/badge.svg?style=flat-square)
![Kubernetes CI](https://github.com/giovanna94hg-blip/devops-portfolio/actions/workflows/k8s-ci.yml/badge.svg?style=flat-square)

---

## Proyectos

| Proyecto | Qué demuestra | Estado |
|---|---|---|
| [`kubernetes-project/`](./kubernetes-project/) | Kustomize `base/`+`overlays/dev|prod`, Deployment con probes/securityContext, ConfigMap/Secret, PVC, Service, Ingress Traefik, HPA probado con carga (2→5→2), NetworkPolicy (solo entra Traefik), rollout/rollback y CI de validación de manifiestos | ✅ Completo y documentado |
| [`docker-lab/`](./docker-lab/) | Imagen Nginx básica y versión segura (pineada `1.27.5`, no-root, `HEALTHCHECK`), compose local con volumen vs bind-mount, ejemplo multi-stage Go→scratch (~7 MB), escaneo Trivy versionado y publicación de la web segura a GHCR desde CI | ✅ Funcional |
| [`terraform-lab/`](./terraform-lab/) | Módulo reutilizable que crea una instancia EC2 en AWS (AMI Amazon Linux 2023 buscada por data source), variables tipadas, tfvars por entorno, outputs de conexión/SSH, tags comunes, red propia (VPC/subred pública/SG con SSH solo desde tu IP), EC2 que sirve la web segura de docker-lab por `user_data`, **estado remoto en S3** (versionado, cifrado y lock nativo) y ciclos apply→destroy reales verificados | ✅ Backend remoto activo |
| [`monitoring-lab/`](./monitoring-lab/) | Stack completo con Docker Compose: Prometheus + node-exporter, alerta de CPU probada en directo vía Alertmanager→webhook (con evidencia FIRING/RESOLVED en Loki), logs de contenedores con Grafana Alloy y datasources/dashboards de Grafana aprovisionados por código | ✅ Funcional |
| [`networking-lab/`](./networking-lab/) | Fundamentos de redes para DevOps: DNS, IP/subnetting, TCP/UDP, NAT, firewalls y troubleshooting | ✅ P0/P1 completos |
| [`linux-lab/`](./linux-lab/) · [`ansible-lab/`](./ansible-lab/) | Sistemas e idempotencia: usuarios/sudo/permisos/servicios (macOS↔Linux), scripts de backup/auditoría probados, playbook Ansible idempotente (2 pasadas) | ✅ Verificados |
| [`capstone-project/`](./capstone-project/) ⭐ | Proyecto integrador: CI→GHCR→Terraform/EC2 sirviendo la web en :80, Prometheus+blackbox vigilándola y alerta real disparada/resuelta | ✅ Ciclo completo probado |

📋 **Roadmap completo con metas y objetivos por carpeta:**
[`METAS_Y_OBJETIVOS_DEVOPS.md`](./METAS_Y_OBJETIVOS_DEVOPS.md)

---

## Inicio rápido por proyecto

### Docker — imagen web segura

```bash
cd docker-lab
docker build -t mi-web .
docker build -f Dockerfile.secure -t mi-web-secure .
docker run --rm -p 8080:8080 mi-web-secure
```

### Kubernetes — aplicación web con Ingress

```bash
cd kubernetes-project
cp secret.example.yaml secret.yaml   # edita los valores SOLO en local
./scripts/deploy.sh
./scripts/verify.sh
kubectl port-forward -n traefik service/traefik 8081:80
curl -H "Host: app.local" http://localhost:8081
./scripts/cleanup.sh                  # pide confirmación antes de borrar
```

### Terraform — instancia EC2 en AWS

```bash
cd terraform-lab
export AWS_PROFILE=<tu-perfil>       # el backend/provider no leen tfvars
terraform init
terraform plan  -var-file=dev.tfvars   # o prod.tfvars
terraform apply -var-file=dev.tfvars
terraform destroy -var-file=dev.tfvars # siempre destruir al terminar
```

### Monitoring — stack de observabilidad

```bash
cd monitoring-lab
docker compose up -d
docker compose ps
# Grafana:    http://localhost:3000  (admin/admin en laboratorio)
# Prometheus: http://localhost:9090  (Status → Targets: ambos UP)
# Alertmanager: http://localhost:9093
docker compose down   # conserva los datos; `down -v` los borra
```

Detalle, arquitectura y troubleshooting en
[`monitoring-lab/`](./monitoring-lab/).

### Networking

En construcción activa: ver el estado y los objetivos concretos en
[`networking-lab/`](./networking-lab/) y el detalle en el
[roadmap](./METAS_Y_OBJETIVOS_DEVOPS.md).

---

## Habilidades y evidencias

| Área | Tecnologías | Evidencia en este repo |
|---|---|---|
| Contenedores | Docker, Dockerfile, bind-mounts, CI de imagen | `docker-lab/` |
| Orquestación | Kubernetes, Traefik Ingress, YAML, Bash | `kubernetes-project/` |
| IaC / Cloud | Terraform, AWS EC2, variables/outputs, módulos | `terraform-lab/` |
| Observabilidad | Prometheus, node-exporter, Loki, Grafana Alloy, alertas | `monitoring-lab/` |
| Redes | DNS, TCP/UDP, subnetting, firewalls/SGs | `networking-lab/` |
| Automatización | Bash (`set -euo pipefail`, validación de contexto), GitHub Actions | `kubernetes-project/scripts/`, `docker-lab/.github/` |

## Seguridad e higiene del repositorio

- **Ningún secreto va a Git:** `secret.yaml`, `.env`, kubeconfigs y claves
  están en `.gitignore`; se publica `secret.example.yaml` como plantilla.
- **El state de Terraform nunca va a Git:** `*.tfstate*` y `.terraform/`
  están ignorados a propósito (sí se commitea `.terraform.lock.hcl`).
- Los scripts destructivos verifican el contexto de Kubernetes y piden
  confirmación escrita antes de borrar.
- La app de Kubernetes corre con ServiceAccount dedicado **sin** token
  montado automáticamente y sin permisos de API innecesarios.

## Estructura

```text
devops-portfolio/
├── docker-lab/            # Imágenes Docker + CI
├── kubernetes-project/    # App Nginx en Kubernetes (Ingress, PVC, probes)
├── terraform-lab/         # IaC AWS con módulo EC2 reutilizable
├── monitoring-lab/        # Prometheus, alertas, Loki/Alloy
├── networking-lab/        # Fundamentos y troubleshooting de redes
├── METAS_Y_OBJETIVOS_DEVOPS.md
└── README.md
```

## Contacto

- GitHub: https://github.com/giovanna94hg-blip
