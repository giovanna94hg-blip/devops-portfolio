
#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$PROJECT_DIR"

NAMESPACE="k8s-project"

echo "================================"
echo " VERIFICACION DEL PROYECTO K8S"
echo "================================"

echo ""
echo "1. NAMESPACE"
kubectl get namespace "$NAMESPACE"

echo ""
echo "2. DEPLOYMENT"
kubectl get deployments -n "$NAMESPACE"

echo ""
echo "3. PODS"
kubectl get pods -n "$NAMESPACE"

echo ""
echo "4. SERVICES"
kubectl get services -n "$NAMESPACE"

echo ""
echo "5. INGRESS"
kubectl get ingress -n "$NAMESPACE"

echo ""
echo "6. PERSISTENT VOLUME CLAIMS"
kubectl get pvc -n "$NAMESPACE"

echo ""
echo "7. ENDPOINT SLICES"
kubectl get endpointslices -n "$NAMESPACE"

echo ""
echo "8. SERVICE ACCOUNT"
kubectl get serviceaccount web-app-sa -n "$NAMESPACE"

echo ""
echo "9. ESTADO DEL ROLLOUT"
kubectl rollout status deployment/web-app -n "$NAMESPACE"

echo ""
echo "10. HPA Y NETWORKPOLICIES"
kubectl get hpa,networkpolicy -n "$NAMESPACE" 2>/dev/null || true

echo ""
echo "Verificacion completada."

