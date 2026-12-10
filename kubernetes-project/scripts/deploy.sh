#!/usr/bin/env bash

set -euo pipefail

# Identificar el directorio del proyecto
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$PROJECT_DIR"

# Entorno a desplegar: ./scripts/deploy.sh [dev|prod]   (defecto: dev)
ENV="${1:-dev}"
OVERLAY="overlays/${ENV}"

if [[ ! -d "$OVERLAY" ]]; then
    echo "ERROR: overlay no encontrado: $OVERLAY (usa dev o prod)"
    exit 1
fi

echo "Desplegando entorno '${ENV}' con Kustomize (${OVERLAY})..."

# 1) Manifiestos del overlay (incluye namespace, config, storage, app, svc, ingress, hpa)
kubectl apply -k "$OVERLAY"

# 2) Secret local (creado desde secret.example.yaml; nunca va a Git)
if [[ -f secret.yaml ]]; then
    kubectl apply -f secret.yaml
    echo "Secret local aplicado."
else
    echo "ADVERTENCIA: secret.yaml no existe; los pods arrancaran sin APP_USERNAME/APP_PASSWORD."
    echo "Crea uno desde la plantilla: cp secret.example.yaml secret.yaml"
fi

echo "Despliegue completado (entorno: ${ENV})."
