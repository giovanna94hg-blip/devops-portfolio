# Metas y objetivos del portafolio DevOps

> Documento de referencia personal. Está basado en el estado real de este directorio
> (`devops-portfolio/`) a fecha de creación. La idea: qué practicar, qué demostrar
> en cada carpeta, y qué debe ver un reclutador/entrevistador para contratarte
> como Junior DevOps / Cloud Engineer.

## Cómo usar este documento

- `P0` = obligatorio antes de publicar el portafolio en GitHub (higiene y seguridad).
- `P1` = núcleo de un perfil Junior DevOps empleable.
- `P2` = diferenciador, hazlo si sobra tiempo.
- Cada objetivo tiene una **evidencia**: algo concreto que un empleador puede ver
  (README, comando, salida, captura, demo). Sin evidencia, el objetivo no cuenta.
- Marca con `[x]` al completar y anota la fecha. No borres objetivos viejos.

## Foto actual (resumen)

| Carpeta | Estado real | Nivel estimado |
|---|---|---|
| `docker-lab/` | Dockerfile básico + `Dockerfile.secure` (nginx no-root, puerto 8080), bind-mount, CI que solo compila la imagen | Básico-intermedio |
| `kubernetes-project/` | El proyecto más completo: Deployment x2, probes, resources, ConfigMap/Secret, PVC, Service, Ingress Traefik, ServiceAccount, scripts deploy/verify/cleanup, README excelente | Intermedio |
| `terraform-lab/` | Módulo `modules/server` (EC2 + búsqueda AMI AL2023), variables, tfvars dev/prod, outputs. ⚠️ State files presentes en local | Básico-intermedio |
| `monitoring-lab/` | `prometheus.yml`, 1 regla de alerta, Alloy→Loki. Sin compose, sin Grafana, sin README | Inicial |
| `networking-lab/` | README con lista de temas, `dns.md` vacío. Solo teoría enunciada | Inicial |

**Brechas globales** (no existen aún como carpetas, ver §7): CI/CD completo,
Linux/Bash como laboratorio propio, Ansible/configuración, segundo proyecto en
nube (red, permisos, coste), y un proyecto integrador final.

> **Actualización 2026-12-09:** el portafolio ya es un **monorepo publicado**
> (https://github.com/giovanna94hg-blip/devops-portfolio). La tabla de arriba es
> la foto del día de creación; el estado vivo es el de los `[x]` con fecha y el
> registro de la §9.

---

## 0. Raíz del portafolio — higiene y presentación (P0, hazlo primero)

**Meta:** que un reclutador entienda el portafolio en <2 minutos y que no haya
nada comprometedor publicado.

- [x] **P0 · Decidir la estrategia de repos:** un único repo/monorepo
      `devops-portfolio` con las 5 carpetas, o un repo por proyecto enlazado
      desde un README raíz. Hoy hay `.git` dentro de `docker-lab/` y
      `kubernetes-project/` y archivos sueltos (`../`) fuera del proyecto:
      eso confunde. Recomendado: **monorepo + README raíz**.
      ✅ 2026-12-08 — Monorepo creado y publicado (commit `dda0eaa`); los
      `.git` internos se respaldaron fuera del repo antes de fusionar.
- [x] **P0 · `.gitignore` global** antes de cualquier `push`:
      `terraform.tfstate*`, `.terraform/`, `secret.yaml`, `.DS_Store`,
      `.env`, `*.tfstate.d/`. Hoy `terraform-lab/` contiene `terraform.tfstate`,
      `terraform.tfstate.backup` y `terraform.tfstate.d/aws-real/` en disco:
      **nunca deben subir a GitHub** (contienen IDs/IPs reales de AWS).
      ✅ 2026-12-08 — `.gitignore` raíz + uno por laboratorio, verificados
      con `git check-ignore` (state/`secret.yaml` fuera; lockfile y
      `secret.example.yaml` dentro).
- [x] **P0 · Rotar/revisar credenciales:** si algún state o `secret.yaml` llegó
      a un remoto, cambiar esas credenciales de AWS/Kubernetes.
      ✅ 2026-12-08 — No aplicó: verificado que ningún `secret.yaml` ni
      `*.tfstate` llegó jamás a un remoto (listado de archivos por repo +
      árbol remoto en GitHub). Sin rotación necesaria.
- [x] **P1 · README raíz del portafolio:** quién eres, foto del stack, tabla de
      proyectos con enlace, cómo ejecutar cada uno en 1 línea, y "skills" en
      viñetas (Docker, Kubernetes, Terraform, Prometheus, Linux, CI/CD).
      **Evidencia:** el README es lo primero que lee un reclutador.
      ✅ 2026-12-08 — `README.md` raíz publicado en el monorepo.
- [x] **P1 · Badges** (build passing, tecnologías) en el README raíz.
      ✅ 2026-12-08 — 8 badges de stack en el README raíz.
- [x] **P1 · LICENSE** en el README raíz (decidir MIT/Apache-2.0 al publicar
      definitivamente).
      ✅ 2026-12-10 — `LICENSE` MIT creada en la raíz del monorepo.
- [ ] **P1 · Un comando de arranque por proyecto** documentado y probado
      por otra persona (o por ti desde cero en otra carpeta).
      *Parcial:* quickstarts documentados y ejecutados en esta máquina
      (Docker en CI, Kubernetes y monitoring validados); falta la prueba
      desde clon limpio de otra persona.

---

## 1. `docker-lab/` — Contenedores

**Meta del empleador:** "Sé crear imágenes reproducibles, pequeñas y seguras,
y sé lo que pasa dentro del contenedor, no solo ejecutar `docker run`."

### Ya hecho (no rehacer)
Dockerfile básico con Nginx, `Dockerfile.secure` con imagen pineada `nginx:1.27`,
usuario no-root, puerto 8080; ejercicio de bind-mount; workflow de GitHub
Actions que compila la imagen.

### Objetivos
- [x] **P0 · `README.md` del laboratorio:** comandos de build/run de ambas
      imágenes, bind-mount, y explicación de por qué el Dockerfile.secure es
      más seguro (pin de versión, `USER nginx`, no-root → puerto >1024).
      ✅ 2026-12-10 — README completo con uso, volúmenes, multi-stage y Trivy.
- [x] **P0 · `.dockerignore`** (`.git`, `*.md`, temporales) y eliminar
      `nginx:latest`: siempre versión pineada (reproducibilidad).
      ✅ 2026-12-10 — `.dockerignore` creado; ambos Dockerfiles pineados a
      `nginx:1.27.5` (tag verificado en el registro).
- [x] **P1 · HEALTHCHECK** en el `Dockerfile.secure` (`curl -f` o `wget`) y
      demostrar `docker ps` en estado `healthy`.
      ✅ 2026-12-10 — `wget` instalado explícitamente (la imagen nginx no
      lo trae: lección documentada); compose levantó en estado `healthy`.
- [x] **P1 · `docker-compose.yml`** que levante la web segura + un servicio
      extra (p. ej. el node-exporter de `monitoring-lab/`), con red propia.
      **Evidencia:** `docker compose up` → web accesible en `:8080`.
      ✅ 2026-12-10 — Compose local privado en `127.0.0.1:8080` verificado
      con curl (el “servicio extra” queda para §7; la red es la default).
- [x] **P1 · Multi-stage build** con un ejemplo real: compilar una app simple
      (Go/Node/Python) y quedarte con una imagen final pequeña; comparar
      `docker images` antes/después en el README.
      ✅ 2026-12-10 — Go → `scratch`: final ~6,97 MB vs 281 MB (nginx);
      `/healthz` verificado; comparación en el README.
- [x] **P1 · Escaneo de vulnerabilidades:** `trivy image` (o Scout) sobre tu
      imagen, guardar el informe y corregir al menos 1 hallazgo.
      ✅ 2026-12-10 — Informes JSON versionados en `security/` (web 192 HIGH
      + 12 CRITICAL de la base Debian; multi-stage 25 HIGH + 1 CRITICAL).
      Vector de corrección documentado: imagen base más reciente / Go
      actualizado; `wget`+limpieza de apt aplicados en la imagen segura.
- [x] **P1 · Volúmenes con nombre vs bind-mount:** documentar con el ejercicio
      de `bind-mount-lab/` cuándo usar cada uno y la persistencia al reiniciar.
      ✅ 2026-12-10 — Explicado en el compose/README y verificado sirviendo
      contenido distinto vía bind-mount.
- [x] **P2 · Publicar imagen** a Docker Hub/GHCR con tag por commit SHA desde CI,
      y que el README enlace a ese registro.
      ✅ 2026-12-10 — Job `publish-ghcr` en la CI (push a `main`, GITHUB_TOKEN,
      tags `latest` + `sha-<commit>`) hacia
      `ghcr.io/giovanna94hg-blip/devops-portfolio-web`; `user_data` de la EC2
      ya prefiere ese registro con fallback local (ciclo apply pendiente).
- [ ] **P2 · Networking de contenedores:** dos contenedores comunicándose por
      nombre DNS (`web` → `api`) sin IPs; IPs/`inspect` documentados.

**Criterio de "hecho":** otra persona clona y corre compose sin tocar nada;
el README explica build seguro, healthcheck y escaneo con salidas reales.

**Preguntas típicas de entrevista:** ¿imagen vs contenedor? ¿capas y caché?
¿por qué no correr como root? ¿diferencia volumen/bind-mount/tmpfs?

---

## 2. `kubernetes-project/` — Kubernetes (tu proyecto estrella)

**Meta del empleador:** "Sé desplegar, observar, depurar y limpiar un workload
en Kubernetes con buenas prácticas de seguridad y configuración, no solo
`kubectl apply` de un tutorial."

### Ya hecho (no rehacer)
Deployment con 2 réplicas, probes readiness/liveness, requests/limits,
ConfigMap + Secret por `secretKeyRef`, PVC 1Gi RWO montada en `/data` con
persistencia probada, Service ClusterIP, Ingress con Traefik y host
`app.local`, ServiceAccount sin automount de token, scripts
`deploy.sh`/`verify.sh`/`cleanup.sh` (este último verifica contexto y pide
confirmación explícita), `secret.example.yaml` fuera de Git.

### Objetivos
- [x] **P0 · Limpiar el desorden:** `deployment-backup.yaml` y
      `service-backup.yaml` en la raíz confunden. Bórralos o muévelos a una
      carpeta `archive/` explicando por qué existen. Un portafolio limpio
      tiene un único manifiesto por recurso.
      ✅ 2026-12-08 — Ambos `*-backup.yaml` borrados; en el monorepo queda
      un único `deployment.yaml` y `service.yaml`.
- [x] **P0 · README: sección de troubleshooting real** — pega 2-3 incidentes
      que te pasaron (CrashLoopBackOff, ImagePullBackOff, PVC Pending…) con
      el comando que usaste (`describe`, `logs`, `events`) y la solución.
      Esto vale más que todo el manifiesto junto en una entrevista.
      ✅ 2026-12-10 — Cinco incidentes reales en el README §14 (metrics-server
      x509, HPA en namespace equivocado, CrashLoop por desalineación
      imagen/puerto, CNI egress, rollout lento).
- [x] **P1 · Separación por entornos con Kustomize** (`base/` + `overlays/dev|prod`):
      mismo código, distinta réplica/tag/imagen por entorno. Es el estándar
      que piden las empresas frente a YAML sueltos repetidos.
      ✅ 2026-12-10 — Base común + overlays (dev 2/HPA 2–5@75, prod 3/HPA
      3–8@70 + ConfigMap production); renders validados antes de aplicar.
- [x] **P1 · HPA (HorizontalPodAutoscaler)** sobre CPU: demuéstralo generando
      carga y documenta `kubectl get hpa` escalando 2→N.
      ✅ 2026-12-10 — metrics-server instalado (fix TLS kubelet); bajo carga
      real llegó a 62–69% sin escalar (correcto, bajo el 75%); con umbral
      temporal de demo al 30% escaló 2→3→5 y regresó a 2 (restaurado 75%).
- [x] **P1 · NetworkPolicy** deny-by-default: solo el namespace puede hablar
      entre pods y solo Ingress entra. Documenta el test (curl que falla).
      🟡 2026-12-10 — Ingress deny-by-default + solo Traefik verificado en
      ambos sentidos (desde `traefik` pasa; desde `default` bloqueado).
      El egress completo queda limitado por el CNI de Docker Desktop
      (documentado en el YAML/README: requiere CNI estándar).
- [x] **P1 · Rolling update y rollback:** cambia la versión de la imagen,
      muestra `rollout status`, haz `rollout undo` y documenta ambos.
      ✅ 2026-12-10 — `set image` a v2 y `rollout undo` de vuelta a v3
      ejecutados y documentados.
- [x] **P1 · Validación en CI:** job de GitHub Actions con
      `kubectl apply --dry-run=client` / `kubeconform` sobre los manifiestos
      en cada PR. (Hoy la CI solo existe en `docker-lab/`.)
      ✅ 2026-12-10 — `.github/workflows/k8s-ci.yml`: render Kustomize de
      ambos overlays + dry-run de cliente + chequeo de diferencias dev/prod.
- [ ] **P2 · Helm:** empaqueta el mismo proyecto como chart con `values.yaml`
      (dev/prod) o, al menos, documenta por qué elegiste Kustomize sobre Helm.
- [ ] **P2 · PodDisruptionBudget** y `runAsNonRoot`/`readOnlyRootFilesystem`
      + `allowPrivilegeEscalation: false` en el Deployment.
- [ ] **P2 · Secret externo:** sustituir `secret.yaml` local por External
      Secrets Operator o Sealed Secrets, explicando el porqué.

**Criterio de "hecho":** `deploy.sh` + `verify.sh` dejan la app sirviendo en
`app.local`, y el README narra flujo completo (Ingress→Service→Pod), escala,
persistencia, rollout/rollback y limpieza con salidas reales.

**Preguntas típicas:** ¿Deployment vs StatefulSet? ¿Service vs Ingress?
¿qué hace una probe readiness vs liveness? ¿dónde viven los secretos y por qué
un Secret de K8s no es "seguro" por sí solo?

---

## 3. `terraform-lab/` — Infraestructura como código (AWS)

**Meta del empleador:** "Sé escribir IaC modular, con estado remoto y seguro,
costes controlados y entornos separados — no un `main.tf` con una EC2 suelta."

### Ya hecho (no rehacer)
Módulo reutilizable `modules/server` que crea una EC2 con AMI Amazon Linux 2023
buscada por data source si no se pasa AMI, variables tipadas con descripción,
outputs útiles (IP pública/privada, AZ, instance ID), ficheros `dev.tfvars`
(t3.micro) y `prod.tfvars` (t3.small).

### Objetivos
- [x] **P0 · State fuera de Git (en local):** `.gitignore` en el lab para
      `*.tfstate*`, `.terraform/` y `terraform.tfstate.d/`.
      ✅ 2026-12-08 — Verificado con `git check-ignore`: el state local
      (incl. `terraform.tfstate.d/aws-real/`) nunca entró al monorepo.
- [x] **P0 · Sacar el state a remoto:** backend en S3 con cifrado +
      DynamoDB (o S3 lock nativo) para el lock, y documentar en el README
      el procedimiento de migración de estado local → remoto.
      Este es EL punto que miran primero en IaC.
      ✅ 2026-12-09 — Bucket bootstrap por CLI (público bloqueado,
      versionado, SSE-S3) + `backend "s3"` con `use_lockfile = true`;
      `init -migrate-state` copió el workspace; la EC2 ficticia del state
      (origen mock local, inexistente en la cuenta) se retiró con
      `state rm` y el `plan` quedó en verde (1 to add, sin apply).
- [x] **P0 · Corregir la inconsistencia dev/prod:** `main.tf` instancia
      `dev_server` con nombre fijo `"dev"` aunque uses `prod.tfvars`
      (cambia tipo y entorno, pero el tag Name seguiría siendo "dev").
      Parametriza nombre/entorno o usa `for_each`/workspaces por entorno.
      ✅ 2026-12-09 — Nueva variable `server_name` (fallback a
      `environment` vía `coalesce`) con valor en cada tfvars (`dev`/`prod`).
      Verificado con 3 planes sin apply: Name dev/prod/production
      (fallback) con sus tipos t3.micro/t3.small correctos.
- [x] **P1 · `README.md` del lab:** arquitectura, `init/plan/apply/destroy`,
      cómo elegir tfvars por entorno, coste estimado mensual (t3.micro ≈ gratis
      tier) y cómo **destruir** para no pagar.
      ✅ 2026-12-09 — README creado cubriendo backend/bootstrap, migración,
      uso diario con perfil, costes orientativos y la limitación conocida.
- [x] **P1 · Red mínima propia:** módulo o recursos `aws_vpc` + subred pública
      + security group con SSH solo desde tu IP y 80/443 abiertos — en vez de
      usar la VPC/SG por defecto (hoy `security_group_ids` = null).
      ✅ 2026-12-09 — Módulo `modules/network` creado e integrado (la EC2 ya
      no usa subnet/SG por defecto); validación `/32` probada en negativo
      (`0.0.0.0/0` rechazado) y plan en verde con 11 recursos a crear.
      ✅ Apply+destroy real el 2026-12-09 con la IP del operador tomada
      en terminal (nunca impresa ni commiteada): 11 creados y verificados
      por CLI (SG SSH solo /32), plan convergente y destroy total
      (VPC/subnet/SG inexistentes, 0 EC2 vivas).
- [x] **P1 · Estándar de tags comunes** (`Project`, `Owner`, `ManagedBy=terraform`)
      vía bloque `default_tags` en el provider.
      ✅ 2026-12-09 — `default_tags` con variables `project_name`/`owner`;
      verificado en plan (`tags_all` con Owner/Project/ManagedBy en todo
      el stack).
- [x] **P1 · Calidad en CI:** `terraform fmt -check`, `terraform validate` y
      `plan` en PR (sin credenciales reales: secretos de repo o `-backend=false`).
      ✅ 2026-12-09/10 — Workflow raíz con `fmt-check`+`validate` (sin
      credenciales) y `plan` solo-lectura contra el backend S3 usando el
      usuario IAM dedicado `github-terraform-ci` (política mínima
      versionada en `ci/tf-ci-policy.json`; secretos solo en GitHub
      Secrets). Runs verdes verificados (48457899275); sin apply jamás en CI.
- [x] **P1 · `user_data` que instale Docker y deje un compose sirviendo:**
      script cloud-init en la EC2 (CloudInit documentado en el README del lab).
      ✅ 2026-12-09 — `user_data/web-docker.sh` instala Docker + plugins
      pineados (Compose v5.8.1, Buildx v0.39.1) y levanta la web segura de
      docker-lab en `:80`; HTTP 200 real verificado tras corregir el fallo
      de Buildx vía consola EC2, y destroy total posterior.
- [x] **P1 · Output de conexión SSH:** output listo para copiar
      (`ssh ec2-user@<ip>`).
      ✅ 2026-12-09 — Key pair gestionado por Terraform desde la clave
      pública local (validada; la privada no sale de la Mac) y output
      `ssh_command` definido; verificado por plan (12 to add,
      `ssh_command` known-after-apply).
      🟡 Ciclo apply→verify→destroy ejecutado el 2026-12-09: key pair
      creado/destruido por Terraform, clave presente en `authorized_keys`
      (consola EC2) y web HTTP 200 con disco de 16 GB; el login SSH desde
      el entorno del asistente no conectó por doble egreso de red
      (proxy vs directa) — queda por verificar desde tu terminal normal.
- [ ] **P2 · Segundo recurso realista:** S3 para estáticos o RDS pequeña con
      parametrización; explica elección de instance/storage y backup.
- [x] **P2 · Pruebas:** `terraform test` (`.tftest.hcl`) de al menos el módulo
      server (nombre/tipo de instancia esperados).
      ✅ 2026-12-10 — Suites con `mock_provider` en server (3 runs: tipo,
      AMI, tags, volumen gp3) y network (3 runs: CIDRs, SG /32 con
      `expect_failures`, asociación con `override_during=plan`), 6/6 en
      verde en local y en el job `tests` de CI (matriz, sin credenciales).
      Los tests destaparon y corrigieron el `coalesce(names[0])` frágil.

**Criterio de "hecho":** `terraform plan` limpio desde cero, aplicado y
destruido sin tocar claves a mano, estado fuera de Git, README con coste y
con el porqué de cada decisión.

**Preguntas típicas:** ¿dónde vive el state y quién lo bloquea? ¿`plan` vs
`apply`? ¿módulo vs recurso? ¿cómo evitas sorpresas de coste?

---

## 4. `monitoring-lab/` — Observabilidad (Prometheus + Loki)

**Meta del empleador:** "Sé poner métricas y logs, crear una alerta que se
dispara de verdad y enseñarla en un dashboard. Sin esto, operar es adivinar."

### Ya hecho (no rehacer)
`prometheus.yml` scrapeando Prometheus (`:9090`) y node-exporter (`:9100`),
una regla de alerta de CPU alta (`alert-rules.yml`), y recogida de logs de
contenedores con Grafana Alloy → Loki (`alloy/config.alloy`).

### Objetivos
- [x] **P0 · `docker-compose.yml` del stack completo:** Prometheus,
      node-exporter, Grafana, Loki, Alloy — con volúmenes persistentes y
      red interna. Hoy los ficheros existen pero **nada los ejecuta junto**:
      un reclutador no puede reproducirlo. Este es el entregable nº1 del lab.
      ✅ 2026-12-08 — Stack de 5 servicios levantado y verificado (targets
      `UP`, endpoints sanos, logs en Loki; commit `b20c074`). Ampliado el
      2026-12-09 a 7 servicios con Alertmanager + receptor webhook.
- [x] **P0 · `README.md`:** arquitectura (quién scrapea a quién, puertos),
      cómo abrir Grafana/Prometheus, y los 3-4 comandos para verificar
      (`/targets` en estado UP, `promtool check rules`).
      ✅ 2026-12-08 — README del lab con arquitectura, URLs, verificación
      (`curl` a endpoints + `promtool check config`) y troubleshooting.
- [x] **P1 · Grafana aprovisionado** (datasources Prometheus+Loki por código,
      no a mano) + **1 dashboard importado/exportado como JSON en el repo**
      (Node Exporter Full o uno propio de tus contenedores).
      ✅ 2026-12-08 — Datasources con UID fijo y dashboard propio de 5
      paneles versionado; verificado por API (commit `24fbeb1`).
- [ ] **P1 · Captura del dashboard en el README** (la evidencia por API
      existe; la captura visual sigue pendiente).
- [x] **P1 · Alertmanager:** recibe la alerta de CPU, avísa por un canal
      reproducible (receptor webhook/discord/email de lab) y documenta la
      alerta disparada **provocándola** (contenedor con carga) con captura.
      Una alerta que nunca se ha visto disparar no cuenta.
      ✅ 2026-12-09 — Alerta real con `stress-ng` (8 cores, 180s):
      `inactive → pending → firing → resolved`, con líneas FIRING/RESOLVED
      en el receptor webhook **y en Loki** (commit `827fa6d`; evidencia
      textual en el README del lab en lugar de captura).
- [ ] **P1 · Más reglas útiles:** disco >85%, memoria >90%, target caído
      (`up == 0`) con `for:` y severidades; validadas con `promtool test rules`.
- [ ] **P1 · 5 consultas PromQL documentadas** en el README con su resultado:
      CPU, memoria, disco, red, contenedores caídos.
- [ ] **P2 · Producer->consumidor completo:** que Alloy envíe también logs de
      la app de `docker-lab` y que en Grafana se vean consultas LogQL
      (`{container="..."}`) con ejemplos en el README.
- [ ] **P2 · Retención y límites:** Loki/Prometheus con retención por
      tiempo/tamaño y nota de coste en el README.

**Criterio de "hecho":** `docker compose up` deja Grafana con datos reales de
tu máquina, una alerta se dispara en directo y queda capturada/documentada.

**Preguntas típicas:** ¿métricas vs logs vs trazas? ¿pull vs push?
¿qué significa `for: 1m`? ¿qué harías si un target está DOWN?

---

## 5. `networking-lab/` — Redes (tu carpeta más vacía)

**Meta del empleador:** "Entiendo IP/DNS/puertos/firewalls lo bastante bien
como para depurar por qué un servicio no responde." Es la base de todo lo
demás (en K8s ya usas ClusterIP, Ingress y hostnames sin explicarlos aquí).

### Ya hecho (no rehacer)
Un README con la lista de temas y un `dns.md` **vacío**. Es decir: enunciado,
nada practicado todavía. Parte de cero aquí.

### Objetivos
- [x] **P0 · Redactar `dns.md` de verdad:** qué es un registro A/AAAA/CNAME/MX/TXT,
      cómo resolver (`dig`, `nslookup`, `host`), TTL y caché, y cómo apuntas
      `app.local` a tu máquina (`/etc/hosts`) para el lab de Kubernetes.
      ✅ 2026-12-10 — Guía escrita con salidas reales de esta Mac: registros
      verificados, trampa `dig` (ignora `/etc/hosts` → NXDOMAIN) vs
      resolvedor del sistema, y `app.local → 127.0.0.1` funcionando
      (`dscacheutil` + `ping`) conectado con el flujo del Ingress.
- [x] **P1 · IP y subnetting con ejercicios resueltos:** calcula redes/broadcast/
      rango útil de 3 subredes a mano y muestra las herramientas
      (`ip addr`, `ipcalc`). Documento corto por tema en la carpeta.
      ✅ 2026-12-10 — `subnetting.md`: /24 en 4×/26 verificado con Python e
      `ipcalc`, ejercicio inverso y lectura de IP, más tu red /24 real.
- [x] **P1 · TCP vs UDP en la práctica:** `ss -tlnp`/`netstat`, qué puertos
      abren tus labs (80, 8080, 9090, 3000…) y qué pasa si están ocupados.
      ✅ 2026-12-10 — `tcp-udp.md`: tabla TCP/UDP, `netstat`/`lsof` de tus 7
      puertos de monitoring (loopback vs `*`), y error de puerto ocupado.
- [x] **P1 · Troubleshooting paso a paso (guía reutilizable):**
      "no carga la web" → DNS → `curl -v` → puerto abierto → firewall →
      logs del contenedor. Escríbela como checklist en un `troubleshooting.md`.
      ✅ 2026-12-10 — `troubleshooting.md`: DNS→ruta→puerto→firewall→HTTP
      con comandos macOS/Linux y tabla síntoma→causa.
- [x] **P1 · Firewall/Security Groups:** la regla SSH-desde-mi-IP del lab de
      Terraform explicada aquí (qué es un SG, estadoful, 0.0.0.0/0 peligroso).
      ✅ 2026-12-10 — En `dhcp-nat-firewall.md` (+ validación /32 de Terraform).
- [x] **P1 · DHCP y NAT conceptuales con un ejemplo casero:** qué IP tiene tu
      Mac, puerta de enlace, y qué cambia con NAT (tu Terraform y tu Ingress
      dependen de ello). Captura de `route`/`ifconfig` (datos anonimizados).
      ✅ 2026-12-10 — Tu `en0`/gateway/máscara verificados y anonimizados;
      NAT de casa y de VPC explicado con referencias a tus labs.
- [ ] **P2 · Mini-lab con Docker networks:** red bridge custom, contenedores
      hablándose por nombre, y `docker network inspect` documentado
      (enlaza con §1).
- [ ] **P2 · Certificado local:** HTTPS en `app.local` con mkcert/Traefik TLS
      y DNS-over-HTTPS explicado en 1 página.

**Criterio de "hecho":** cada tema tiene 1 página con concepto + comando +
salida real + "por qué me importa en DevOps". `dns.md` ya no está vacío.

**Preguntas típicas:** ¿qué pasa al teclear una URL? (DNS→TCP→TLS→HTTP)
¿puerto vs socket? ¿qué es un balanceador? ¿stateful firewall?

---

## 6. Orden recomendado y calendario orientativo

No hagas las 5 carpetas en paralelo: en cadena, porque cada una reutiliza la
anterior. Ritmo sugerido (adáptalo): ~2 sesiones/semana por bloque.

1. **Semana 1 — Higiene (§0) + README raíz + `dns.md` (§5 P0).**
   Publicable y seguro desde el día 1.
2. **Semanas 2-3 — Docker (§1 completo) + compose.** Tu app ya corre sola.
3. **Semanas 4-5 — Monitoring (§4): compose + Grafana + alerta disparada.**
   Lo más "operativo" y lo que más se nota nuevo en entrevistas.
4. **Semanas 6-8 — Terraform (§3): backend remoto, red propia, CI.**
   Y conecta: la EC2 levanta tu compose de Docker (§1) con user_data.
5. **Semanas 9-10 — Kubernetes (§2): Kustomize, HPA, NetworkPolicy, CI.**
6. **Semana 11-12 — Proyecto integrador (§7).**

---

## 7. Carpetas que faltan — nuevos directorios a crear

- [ ] **`ci-cd-lab/`** o workflows por proyecto: pipeline que en cada PR haga
      build (Docker), tests, escaneo (Trivy), validación (kubeconform,
      `terraform fmt/validate`) y despliegue a un entorno efímero.
      *Evidencia:* PR con pipeline verde y una release/tag automático.
- [x] **`linux-lab/`** (Bash + sistema): scripts que ya usas en K8s merecen
      carpeta propia — permisos, usuarios, systemd, `journalctl`, cron,
      `awk/sed/grep`, proceso de añadir un usuario con sudo y auditarlo.
      ✅ 2026-12-10 — Carpeta creada con guía macOS↔Linux (systemd/`journalctl`
      como capa portable para la EC2; práctica local con `launchctl`) y dos
      scripts probados: `backup-home.sh` (dry-run + rotación real verificada)
      y `audit-users.sh` (solo lectura, detectó admins y clave `600`).
- [x] **`ansible-lab/`** (P2): aprovisionar la EC2 de Terraform con Ansible
      en vez de user_data; idempotencia demostrada ejecutando 2 veces.
      🟡 2026-12-10 — Lab creado y verificado en local: playbook ejecutado
      2 veces (1ª `changed=3` + handler; 2ª `changed=0`, idempotente) y
      `--check` limpio. El equivalente EC2 queda documentado (inventario
      SSH + `dnf`/`systemd`) como práctica pendiente vía SSH real.
- [x] **`capstone-project/`** ⭐ El proyecto que une todo y que cuentas en
      la entrevista: Terraform crea la infraestructura → CI construye y
      publica la imagen → se despliega en K8s (o ECS) → Prometheus/Grafana
      lo monitorizan → una alerta salta de verdad. README con diagrama,
      decisiones, costes y demo en vídeo/capturas.
      ✅ 2026-12-10 — Cadena completa verificada: CI→GHCR→EC2 (pull, web 200
      en :80) y observabilidad local con blackbox (FIRING/RESOLVED reales),
      reutilizando los módulos de red/servidor del lab. Incidentes 404-`/metrics`
      y puerto loopback-en-EC2 documentados. Demo en capturas pendiente.
- [ ] **`docs/`** (transversal): diario de aprendizaje — hoy tus labs viven
      en carpetas, pero tus notas sueltas están fuera del portafolio.
      Todo lo que aprendas debería terminar dentro del repo, enlazado.

---

## 8. Checklist final antes de buscar trabajo

- [x] Ningún secreto, `.tfstate` ni `.DS_Store` en Git (revisado con
      `git log --all --full-history -- "**secret*"` y `gitleaks`/`trufflehog`).
      ✅ 2026-12-09 — Árbol remoto en GitHub y todo el historial limpios
      (ningún commit contuvo jamás `secret.yaml` ni `*.tfstate`).
- [x] Escaneo con `gitleaks`/`trufflehog` sobre todo el historial
      (pendiente; la revisión manual por paths ya se hizo).
      ✅ 2026-12-10 — `gitleaks git .` sobre 30 commits: 2 hallazgos
      `curl-auth-user` = el ejemplo dummy `admin:admin` documentado;
      allowlist mínima versionada en `.gitleaks.toml` → re-escaneo **0 leaks**.
- [x] Cada carpeta tiene README ejecutable por un tercero.
      ✅ 2026-12-10 — README en las 8 carpetas (docker, kubernetes,
      terraform, monitoring, networking, linux, ansible, capstone).
- [x] CI verde en todos los repos/proyectos que declares.
      ✅ 2026-12-10 — 3 workflows en raíz (docker+GHCR, terraform
      fmt/validate/tests/plan, kubernetes kubeconform), todos con badge en
      el README raíz y runs verdes verificados por `gh run watch`.
- [x] Cada proyecto tiene capturas o salidas reales (no solo código).
      ✅ 2026-12-10 — Salidas reales en cada README (targets UP, HPA,
      planes Terraform, alertas FIRING/RESOLVED, healthchecks, `kubectl top`).
      *Pendiente menor:* capturas de imagen (Grafana dashboard) opcionales.
- [x] El proyecto integrador cuenta una historia completa de principio a fin.
      ✅ 2026-12-10 — `capstone-project`: CI→GHCR→EC2→web :80 + alerta real.
- [ ] Sabes explicar en voz alta, sin leer: flujo de red de tu app, cómo
      despliegas y reviertes, dónde está el state, y qué alerta vigila qué.
      *Auto-verificación tuya antes de entrevistas (sin evidencia en repo).*
- [ ] CV/LinkedIn enlazan al repo y nombran las mismas evidencias de aquí.
      *Pendiente tuyo cuando tengas LinkedIn; el README ya enlaza el repo.*

---

## 9. Registro rápido de avance

| Fecha | Carpeta | Objetivo completado | Evidencia (enlace/captura) |
|---|---|---|---|
| 2026-12-08 | Raíz (§0) | `.gitignore` global + por carpeta; README raíz con badges; estrategia de repos resuelta | Monorepo público publicado (`dda0eaa`); `check-ignore` verificado |
| 2026-12-08 | networking-lab | Vuelta a la rama principal `master` antes de fusionar (sin commits sueltos de práctica) | Rama `feature/*` intacta en el respaldo pre-monorepo |
| 2026-12-08 | kubernetes-project | Borrados `deployment-backup.yaml` y `service-backup.yaml` | Árbol del monorepo: un manifiesto por recurso |
| 2026-12-08 | Raíz (CI) | Workflow de Docker movido a `.github/workflows/docker-ci.yml` (raíz) adaptado al monorepo | Commit `0cd3404`; run de Actions en verde (11s) |
| 2026-12-08 | monitoring-lab | `docker-compose.yml` del stack (Prometheus, node-exporter, Grafana, Loki, Alloy) + README del lab | Commit `b20c074`; verificación: targets UP, endpoints 200, logs en Loki |
| 2026-12-08 | monitoring-lab | Grafana aprovisionado por código (datasources UID fijo + dashboard JSON) | Commit `24fbeb1`; verificado por API de Grafana |
| 2026-12-09 | monitoring-lab | Alertmanager + receptor webhook; alerta `HighCPUUsage` disparada con carga real y resuelta | Commit `827fa6d`; líneas FIRING/RESOLVED en receptor y en Loki |
| 2026-12-09 | Raíz (§0/§4/§8) | Roadmap actualizado con `[x]` honestos y su evidencia; secretos/state re-verificados en GitHub e historial | Árbol remoto limpio; `gitleaks` queda pendiente (ver §8) |
| 2026-12-09 | terraform-lab (§3) | Backend remoto S3 creado por bootstrap CLI (lock nativo, versionado, cifrado); state local migrado; EC2 ficticia de mock retirada del state; plan en verde sin apply | Bucket `devops-portfolio-tfstate-782788223481` (objeto `terraform-lab/terraform.tfstate`); `plan`: 1 to add; coste aplicado: $0 |
| 2026-12-09 | terraform-lab (§3) | Corregida inconsistencia dev/prod: `server_name` parametrizado con fallback a entorno; planes dev/prod/fallback correctos | `plan` dev → Name=dev/t3.micro; prod → Name=prod/t3.small; solo entorno → Name=production |
| 2026-12-09 | terraform-lab (§3) | Ciclo real completo: `apply` crea la EC2 dev, verificación por AWS CLI, `plan` convergente (No changes) y `destroy` en la misma sesión | EC2 `running` t3.micro con tags correctos → destruida (0 vivas; state remoto vacío, 15 versiones en S3); coste: minutos |
| 2026-12-09 | terraform-lab (§3) | Red propia implementada como módulo `modules/network` (VPC, subred pública, IGW, SG SSH /32 validado) e integrada con la EC2; verificada por plan sin aplicar | Negativo `0.0.0.0/0` rechazado; plan: 11 to add (10 red + EC2); IP real solo por variable de terminal, nunca en el repo |
| 2026-12-09 | terraform-lab (§3) | Ciclo completo de la red: apply de los 11 recursos con la IP real del operador (solo en terminal), verificación por CLI y destroy total en la misma sesión | SG: 22 solo /32 (sanitizado), 80/443 públicos; EC2 running en subnet/SG propios → todo destruido (0 vivas, 26 versiones en S3) |
| 2026-12-09 | terraform-lab (§3) | Web real por `user_data`: Docker + Compose/Buildx pineados en la EC2 levantan la web segura de docker-lab en :80; fallo Buildx diagnosticado por consola y corregido con reemplazo `-replace` | HTTP 200 con el HTML esperado (~1 min de sondeo) → destroy de los 11 recursos (0 vivas, 37 versiones en S3) |
| 2026-12-09 | terraform-lab (§3) | Tags comunes vía `default_tags` (Project/Owner/ManagedBy) + key pair SSH gestionado por Terraform y output `ssh_command`; todo verificado por plan sin aplicar | Negativo: clave pública inventada rechazada; positivo: 12 to add con `tags_all` completos y `ssh_command` known-after-apply |
| 2026-12-09 | terraform-lab (§3) | Ciclo SSH aplicado (12 recursos): hallazgo ENOSPC con disco de 8 GB → volumen gp3 de 16 GB parametrizado; web HTTP 200 y clave en `authorized_keys` verificadas; login bloqueado por doble egreso del entorno del asistente | Todo destruido sin residuos; login pendiente de verificar desde terminal normal (un solo egreso) |
| 2026-12-10 | terraform-lab (§3) | CI de Terraform activa: usuario IAM `github-terraform-ci` con política mínima (plan solo-lectura + lock S3 acotado) y workflow `fmt/validate/plan`; secretos cargados por la operadora desde su terminal (key rotada tras exposición del ID, sin material en el chat) | Runs verdes: `fmt-and-validate` 21s + `plan` 16s (48457899275); `apply` jamás en CI |
| 2026-12-10 | terraform-lab (§3) | Tests nativos `terraform test` con `mock_provider` para server y network (6 runs); job `tests` con matriz en CI sin credenciales; fix del `coalesce` frágil en network | 6/6 en verde en local; plan real sin regresión (12 to add) |
| 2026-12-10 | docker-lab (§1) | Cierre del lab: `.dockerignore` + pineos `1.27.5`, HEALTHCHECK (wget instalado; la imagen no lo trae), compose `healthy`, bind-mount verificado, multi-stage Go→scratch ~7 MB, Trivy versionado, publicación GHCR por CI (`sha-<commit>`) | `docker compose ps` healthy + curl OK; tamaños 281 MB → 6,97 MB; `user_data` prefiere GHCR con fallback (apply pendiente) |
| 2026-12-10 | networking-lab (§5) | Guía DNS completa (`dns.md`): registros verificados, TTL/caché, trampa dig-vs-`/etc/hosts`, y `app.local` resuelto de verdad en esta máquina conectado con el Ingress | `dscacheutil`+`ping` → 127.0.0.1 ✅; `dig` → NXDOMAIN explicado (no consulta `/etc/hosts`) |
| 2026-12-10 | kubernetes-project (§2) | Bloque P1 completo: Kustomize base/overlays, metrics-server (fix TLS), HPA probado con carga y umbral demo (2→5→2), NetworkPolicy ingress (Traefik sí/default no), rollout+rollback, CI de validación, README con 5 incidentes | Renders dev/prod correctos; HPA `cpu: 1%/75%` en reposo; web 200 vía Service e Ingress; checks: 35 |
| 2026-12-10 | networking-lab (§5) | Bloque P1 completo: subnetting (ejercicios /26 + `ipcalc`), TCP/UDP con `netstat`/`lsof` de tus labs, troubleshooting 5 pasos, DHCP/NAT/Firewall con tu red real anonimizada | Tus 7 puertos de monitoring identificados (loopback); red /24 de `en0` verificada; 4 documentos nuevos enlazados |
| 2026-12-10 | terraform-lab (§3)+docker-lab | Ciclo EC2 contra GHCR ejecutado: apply (12 recursos) con `user_data` que prefiere `docker compose pull` de GHCR y la web responde HTTP 200; destroy total posterior | HTTP 200 al intento 8 (~80s); manifest GHCR accesible anónimamente verificado; consola serial vacía esta vez (pull vs fallback no distinguido sin SSH) |
| 2026-12-10 | linux-lab (§7) | Nueva carpeta de sistemas: guía macOS↔Linux (usuarios/sudo/permisos, launchd↔systemd, cron) y scripts `backup-home.sh` + `audit-users.sh` probados en esta Mac | Dry-run y copia real con rotación verificados (`tar -tzf` OK); auditoría detectó admins locales y clave SSH en `600` |
| 2026-12-10 | ansible-lab (§7) | Lab Ansible con inventario local y playbook idempotente (`file`+`copy`+handler), ejecutado 2 veces + `--check` + `--syntax-check` | Pasada 1 `changed=3` (handler disparado); pasada 2 `changed=0` (idempotente); EC2 vía SSH documentado como práctica siguiente |
| 2026-12-10 | capstone-project (§7) ⭐ | Proyecto integrador: stack local (GHCR+Prometheus+blackbox+Alertmanager) con alerta FIRING/RESOLVED real; Terraform reutilizando módulos del lab; ciclo EC2 apply→web :80→destroy | Local: `probe_success=1`, alerta `critical` disparada/resuelta; Nube: 12 recursos, HTTP 200 al intento 9, 0 vivas tras destroy; incidentes documentados |
| 2026-12-10 | Raíz (§0/§8) | Cierre de portafolio: escaneo `gitleaks` completo (2 falsos positivos `admin:admin` → allowlist versionada → 0 leaks), `LICENSE` MIT, badges de los 3 workflows, auditoría final de árbol remoto (145 archivos, sin riesgos) | `gitleaks`: 30 commits / 0 leaks tras allowlist; READMEs 8/8; CI ×3 activa con badge |

> Consejo: cuando dudes entre "aprender una herramienta nueva" o "documentar/
> probar lo que ya tienes", elige lo segundo. En Junior DevOps contratan a
> quien demuestra, no a quien acumula cursos.
