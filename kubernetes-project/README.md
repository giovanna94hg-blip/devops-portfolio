# Kubernetes Web Application – DevOps Portfolio

## 1. Project Overview

This project demonstrates the deployment and management of a containerized Nginx web application using Kubernetes.

The application runs with two replicas and uses Kubernetes resources to provide configuration management, persistent storage, internal networking, traffic routing, health checks, and security controls.

## 2. Technologies

- Kubernetes
- Docker Desktop Kubernetes
- kubectl
- Nginx
- Traefik Ingress Controller
- YAML
- Bash scripting

## 3. Architecture

The project uses the following Kubernetes resources:

| Resource | Purpose |
|---|---|
| Namespace | Isolates project resources |
| Deployment | Manages two Nginx replicas |
| Pods | Run the application containers |
| ConfigMap | Provides application configuration and HTML content |
| Secret | Stores application credentials |
| PersistentVolumeClaim | Requests persistent storage |
| Service | Provides stable internal access to Pods |
| Ingress | Routes HTTP traffic through Traefik |
| ServiceAccount | Provides a dedicated application identity |

### Application flow

1. The user sends an HTTP request to `app.local`.
2. Traefik receives the request through the Ingress rule.
3. The Ingress routes traffic to `web-service`.
4. The Service forwards traffic to an available application Pod.
5. Nginx serves the HTML content provided by the ConfigMap.

## 4. Project Structure

```text
kubernetes-project/
├── configmap.yaml
├── deployment.yaml
├── ingress.yaml
├── namespace.yaml
├── rbac.yaml
├── secret.example.yaml
├── service.yaml
├── storage.yaml
├── .gitignore
├── README.md
└── scripts/
    ├── deploy.sh
    ├── verify.sh
    └── cleanup.sh
```

The local `secret.yaml` file is intentionally excluded from Git.

## 5. Prerequisites

- Docker Desktop with Kubernetes enabled.
- kubectl installed.
- Helm installed.
- Traefik Ingress Controller installed in the cluster.
- Kubernetes context set to `docker-desktop`.

## 6. Configuration

Create the local Secret manifest from the example:

```bash
cp secret.example.yaml secret.yaml
```

Edit `secret.yaml` and replace the placeholder values with local laboratory credentials.

**Do not commit `secret.yaml` or publish real credentials.**

## 7. Deployment

Make the scripts executable:

```bash
chmod +x scripts/*.sh
```

Deploy all Kubernetes resources:

```bash
./scripts/deploy.sh
```

The script applies the manifests in dependency order.

## 8. Verification

Run:

```bash
./scripts/verify.sh
```

This script checks:

- Namespace status.
- Deployment availability.
- Pod readiness.
- Services and Ingress.
- PersistentVolumeClaim status.
- EndpointSlices.
- ServiceAccount.
- Deployment rollout status.

## 9. Accessing the Application

Forward the Traefik Service port:

```bash
kubectl port-forward -n traefik service/traefik 8081:80
```

In another terminal, test the application:

```bash
curl -H "Host: app.local" http://localhost:8081
```

The response should contain the HTML configured in the ConfigMap.

## 10. Security

The project implements basic Kubernetes security practices:

- Dedicated ServiceAccount for the application.
- Automatic ServiceAccount token mounting disabled.
- No unnecessary API permissions granted to Nginx.
- Secret manifest excluded from Git.
- Example Secret manifest provided for reproducibility.

## 11. Persistent Storage

The application uses a PersistentVolumeClaim with a capacity of 1Gi and access mode ReadWriteOnce.

The volume is mounted inside the application containers at `/data`.

Persistence was tested by writing a file from one Pod, reading it from another Pod, deleting a Pod, and verifying that the data remained available after replacement.

## 12. Cleanup

To remove the project resources:

```bash
./scripts/cleanup.sh
```

The script requires explicit confirmation and checks the Kubernetes context before deleting the namespace.

**Warning:** Deleting the namespace also deletes its PVC. The underlying persistent volume and stored data may be permanently removed.

## 13. Learning Outcomes

This project demonstrates practical experience with:

- Kubernetes workloads and Deployments.
- ConfigMaps and Secrets.
- Persistent storage.
- Services and Ingress routing.
- Health probes and resource requests/limits.
- ServiceAccounts and least-privilege principles.
- Bash automation.
- Git repository hygiene and secret protection.
- Application deployment and validation.

