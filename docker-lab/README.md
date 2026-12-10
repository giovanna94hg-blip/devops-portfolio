# Docker Lab — imágenes seguras, salud y escaneo

Laboratorio de contenedores: imagen Nginx básica y versión segura (versión
pineada, usuario no-root), compose local, ejemplo multi-stage mínimo y
escaneo de vulnerabilidades con Trivy.

## Qué demuestra

- **Reproducibilidad:** nada de `:latest`; nginx fijado a `1.27.5` en ambos
  Dockerfiles y contexto de build recortado con `.dockerignore`.
- **Seguridad en runtime:** la imagen segura corre como `USER nginx`
  (no-root → escucha en el puerto 8080, no en el 80 privilegiado) y su
  web se publica solo en `127.0.0.1:8080`.
- **Salud:** `HEALTHCHECK` con `wget` (la imagen nginx no trae curl/wget;
  se instala solo lo necesario y se limpia `apt lists`).
- **Superficie mínima:** ejemplo multi-stage Go → `scratch` de ~7 MB.
- **Escaneo:** informes Trivy versionados en `security/` para la web y la
  imagen multi-stage.

## Uso

```bash
cd docker-lab

# Imagen basica (nginx pineado, puerto 80)
docker build -t devops-lab-basic:local -f Dockerfile .
docker run --rm -p 127.0.0.1:8080:80 devops-lab-basic:local

# Imagen segura + compose (recomendado para el lab)
docker compose up -d --build
docker compose ps            # web: healthy
curl http://127.0.0.1:8080/
docker compose down          # conserva el volumen; down -v lo borra

# Multi-stage (Go minimo en scratch)
docker build -f multistage/Dockerfile.multistage -t devops-lab-multistage:local .
docker run --rm -p 127.0.0.1:8080:8080 devops-lab-multistage:local
curl http://127.0.0.1:8080/healthz
```

## Volumen con nombre vs bind-mount

- **Volumen con nombre** (`web-data:` en el compose): los datos viven en
  el volumen de Docker; sobreviven a recrear el contenedor y solo se
  pierden con `docker compose down -v`. Úsalo para persistencia real.
- **Bind-mount** (`./site:/usr/share/nginx/html:ro`): refleja archivos
  del host en vivo dentro del contenedor. Ideal en desarrollo (edita y
  refresca), pero acopla el contenedor a una ruta del host. Verificado
  sirviendo un `index.html` distinto desde `site/`.

## Multi-stage: 281 MB → 7 MB

| Imagen | Tamaño aprox. | Contenido |
|---|---|---|
| `devops-lab-web:local` (nginx seguro) | ~281 MB | Debian + nginx + wget |
| `devops-lab-multistage:local` (final) | **~7 MB** | Solo el binario Go compilado (`scratch`) |
| `golang:1.23-alpine` (builder, intermedia) | cientos de MB | Toolchain Go (no llega a la imagen final) |

La idea: compilar en una imagen con herramientas y copiar **solo el
artefacto** a una imagen final sin distribución (aquí `scratch`, con
usuario `65534` no-root). Menos superficie = menos CVEs y despliegues más
rápidos.

## Escaneo con Trivy

```bash
trivy image --severity HIGH,CRITICAL devops-lab-web:local
trivy image --severity HIGH,CRITICAL devops-lab-multistage:local
```

Informes versionados en `security/trivy-web.json` y
`security/trivy-multistage.json` (formato JSON, HIGH/CRITICAL). Resumen
de la corrida documentada:

- **Web (nginx/Debian):** 192 HIGH + 12 CRITICAL heredados de los
  paquetes base de la imagen `nginx:1.27.5`. Son mayormente CVEs de
  librerías del sistema (apt, curl, bsdutils…) con fix vía imagen base
  más reciente: el vector de corrección es reconstruir sobre una patch
  de nginx/Debian más nueva, no parchear a mano cada paquete. El
  informe completo queda en el repo como evidencia y línea base.
- **Multi-stage (scratch):** 25 HIGH + 1 CRITICAL, todos dentro del
  stdlib de Go del binario: se corrigen subiendo la versión de Go del
  builder. Aun así, es una superficie muy inferior a la de una imagen
  con distribución completa.

> Lección real (2026-12-10): el primer `HEALTHCHECK` con `wget` falló
> porque la imagen `nginx` no trae ni `curl` ni `wget`
> (`unhealthy: wget: not found` en `docker inspect`). Se corrigió
> instalando `wget` explícitamente y limpiando las listas de apt.

## Archivos

| Archivo | Qué es |
|---|---|
| `Dockerfile` | Nginx básico pineado (`1.27.5`) |
| `Dockerfile.secure` | Nginx seguro: no-root, :8080, healthcheck con wget |
| `nginx.conf.secure` | Config de nginx para correr sin root (pids/caché en /tmp) |
| `index.html` | Página del laboratorio |
| `docker-compose.yml` | Web segura en local con volumen con nombre |
| `multistage/` | Ejemplo Go → scratch (6,97 MB final en la corrida documentada) |
| `security/trivy-*.json` | Informes Trivy HIGH/CRITICAL de ambas imágenes |
| `bind-mount-lab/` · `site/` | Ejercicios/servicio de bind-mount |
| `.dockerignore` | Contexto de build mínimo |
