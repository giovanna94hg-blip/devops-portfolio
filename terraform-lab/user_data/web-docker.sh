#!/bin/bash
# cloud-init (user_data): instala Docker y levanta la web segura de
# docker-lab con Compose en /opt/devops-lab (host :80 -> contenedor :8080).
# Los ficheros embebidos son copia de docker-lab/ (Dockerfile.secure,
# nginx.conf.secure, index.html). Sin secretos en este script.
set -euxo pipefail

dnf install -y docker

# Plugin de Compose: binario oficial fijado si Docker no lo trae.
if ! docker compose version >/dev/null 2>&1; then
  mkdir -p /usr/local/lib/docker/cli-plugins
  curl -fsSL -o /usr/local/lib/docker/cli-plugins/docker-compose \
    "https://github.com/docker/compose/releases/download/v5.8.1/docker-compose-linux-x86_64"
  chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
fi

# Buildx: Compose v5 lo exige para `build` (>= 0.17) y AL2023 no lo trae.
mkdir -p /usr/local/lib/docker/cli-plugins
curl -fsSL -o /usr/local/lib/docker/cli-plugins/docker-buildx \
  "https://github.com/docker/buildx/releases/download/v0.39.1/buildx-v0.39.1.linux-amd64"
chmod +x /usr/local/lib/docker/cli-plugins/docker-buildx
docker buildx version

systemctl enable --now docker

APP_DIR=/opt/devops-lab
mkdir -p "$APP_DIR"

cat > "$APP_DIR/index.html" <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Mi primer Dockerfile</title>
</head>
<body>
    <h1>Mi primera imagen Docker</h1>
    <p>Mi laboratorio Junior DevOps está funcionando.</p>
    <p>Estoy aprendiendo a actualizar imágenes Docker.</p>
</body>
</html>
EOF

cat > "$APP_DIR/nginx.conf.secure" <<'EOF'
user nginx;
worker_processes auto;

error_log /dev/stderr notice;
pid /tmp/nginx-run/nginx.pid;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    access_log /dev/stdout;

    client_body_temp_path /tmp/nginx-cache/client_temp;
    proxy_temp_path /tmp/nginx-cache/proxy_temp;
    fastcgi_temp_path /tmp/nginx-cache/fastcgi_temp;
    uwsgi_temp_path /tmp/nginx-cache/uwsgi_temp;
    scgi_temp_path /tmp/nginx-cache/scgi_temp;

    sendfile on;
    keepalive_timeout 65;

    include /etc/nginx/conf.d/*.conf;
}
EOF

cat > "$APP_DIR/Dockerfile.secure" <<'EOF'
FROM nginx:1.27

COPY index.html /usr/share/nginx/html/index.html
COPY nginx.conf.secure /etc/nginx/nginx.conf

RUN mkdir -p /tmp/nginx-cache/client_temp \
    /tmp/nginx-cache/proxy_temp \
    /tmp/nginx-cache/fastcgi_temp \
    /tmp/nginx-cache/uwsgi_temp \
    /tmp/nginx-cache/scgi_temp \
    /tmp/nginx-run \
    && chown -R nginx:nginx /tmp/nginx-cache /tmp/nginx-run \
    && sed -i 's/listen       80;/listen       8080;/' /etc/nginx/conf.d/default.conf

USER nginx

EXPOSE 8080
EOF

cat > "$APP_DIR/docker-compose.yml" <<'EOF'
services:
  web:
    image: ghcr.io/giovanna94hg-blip/devops-portfolio-web:latest
    ports:
      - "80:8080"
    restart: unless-stopped
EOF

cd "$APP_DIR"
# Preferido: imagen publicada en GHCR por CI. Fallback: build local.
if docker compose pull; then
  docker compose up -d
else
  echo "pull de GHCR fallo; construyendo localmente (fallback)"
  cat > docker-compose.yml <<'XEOF'
services:
  web:
    build:
      context: .
      dockerfile: Dockerfile.secure
    ports:
      - "80:8080"
    restart: unless-stopped
XEOF
  docker compose up -d --build
fi
docker compose ps
echo "user_data: web segura levantada en el puerto 80 del host"
