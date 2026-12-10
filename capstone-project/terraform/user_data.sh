#!/bin/bash
# cloud-init del capstone: instala Docker + plugins y levanta la web de
# GHCR (app/docker-compose.yml del repo clonado) en el puerto 80 publico.
# Sin secretos en este script.
set -euxo pipefail

dnf install -y docker

# Plugin Compose (binario oficial pineado si Docker no lo trae)
if ! docker compose version >/dev/null 2>&1; then
  mkdir -p /usr/local/lib/docker/cli-plugins
  curl -fsSL -o /usr/local/lib/docker/cli-plugins/docker-compose \
    "https://github.com/docker/compose/releases/download/v5.8.1/docker-compose-linux-x86_64"
  chmod +x /usr/local/lib/docker/cli-plugins/docker-compose
fi

# Buildx: Compose v5 lo exige para builds (fallback local)
curl -fsSL -o /usr/local/lib/docker/cli-plugins/docker-buildx \
  "https://github.com/docker/buildx/releases/download/v0.39.1/buildx-v0.39.1.linux-amd64" || true
chmod +x /usr/local/lib/docker/cli-plugins/docker-buildx || true

systemctl enable --now docker

# Clonar el repo publico del portafolio (solo lectura, sin credenciales)
dnf install -y git
cd /opt
rm -rf devops-portfolio
git clone --depth 1 https://github.com/giovanna94hg-blip/devops-portfolio.git

# Levantar la web del capstone: pull de GHCR primero, fallback build local.
# -f ec2.yml fusiona el puerto publico 80 (en local el compose usa 18080 loopback).
cd /opt/devops-portfolio/capstone-project/app
COMPOSE="docker compose -f docker-compose.yml -f docker-compose.ec2.yml"
if $COMPOSE pull; then
  $COMPOSE up -d
else
  echo "pull de GHCR fallo; fallback: build local desde docker-lab"
  $COMPOSE up -d --build
fi
$COMPOSE ps
echo "capstone: web levantada (GHCR preferida, fallback local)"
