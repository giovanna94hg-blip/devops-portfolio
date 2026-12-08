
#!/usr/bin/env bash

set -euo pipefail

NAMESPACE="k8s-project"
EXPECTED_CONTEXT="docker-desktop"

echo "================================"
echo " LIMPIEZA DEL PROYECTO K8S"
echo "================================"

# Verificar el contexto de Kubernetes
CURRENT_CONTEXT="$(kubectl config current-context)"

if [[ "$CURRENT_CONTEXT" != "$EXPECTED_CONTEXT" ]]; then
    echo "ERROR: Contexto incorrecto."
    echo "Contexto actual: $CURRENT_CONTEXT"
    echo "Se esperaba: $EXPECTED_CONTEXT"
    exit 1
fi

# Verificar que el namespace exista
if ! kubectl get namespace "$NAMESPACE" >/dev/null 2>&1; then
    echo "El namespace $NAMESPACE no existe."
    exit 0
fi

echo ""
echo "ADVERTENCIA:"
echo "Se eliminara el namespace: $NAMESPACE"
echo "Esto incluye Pods, Deployments, Services,"
echo "ConfigMaps, Secrets y PVC."
echo "El volumen persistente y sus datos podrian perderse."
echo ""

read -r -p "Para confirmar, escribe DELETE-k8s-project: " CONFIRMATION

if [[ "$CONFIRMATION" != "DELETE-k8s-project" ]]; then
    echo "Operacion cancelada."
    exit 0
fi

kubectl delete namespace "$NAMESPACE"

echo "Limpieza completada."

