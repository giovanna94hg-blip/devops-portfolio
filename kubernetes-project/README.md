# Kubernetes Web Application – DevOps Portfolio

## 1. Project Overview

This project demonstrates the deployment and management of a containerized Nginx web application using Kubernetes, organized with **Kustomize** (`base/` + `overlays/dev|prod`) and protected with **NetworkPolicy** and Pod security settings. Includes an **HPA** driven by metrics-server, rolling updates with rollback, and CI validation of the rendered manifests.

The application serves the HTML provided by a ConfigMap, reads its configuration from ConfigMap/Secret references, and persists data on a PVC. It uses the secure local image `mi-web-segura:v3` (built from `docker-lab/Dockerfile.secure`: nginx non-root on port 8080).

## 2. Technologies

- Kubernetes (Docker Desktop) + kubectl (Kustomize v5.6 integrated)
- Nginx (secure image, non-root, `HEALTHCHECK`)
- Traefik Ingress Controller
- metrics-server (for HPA) — see troubleshooting §14
- YAML + Bash scripting, GitHub Actions (validation CI)

## 3. Architecture

| Resource | Purpose |
|---|---|
| Namespace (`k8s-project`) | Isolates project resources |
| Deployment (`web-app`) | Manages replicas of the secure nginx image |
| Pods | Run the application containers |
| ConfigMap (`web-config`) | App configuration + `index.html` content |
| Secret (`web-secret`, local only) | App credentials (never in Git) |
| PersistentVolumeClaim (`web-storage`, 1Gi RWO) | Persistent storage at `/data` |
| Service (`web-service`, ClusterIP 80→8080) | Stable internal access to Pods |
| Ingress (Traefik, `app.local`) | Routes HTTP traffic from Traefik |
| ServiceAccount (`web-app-sa`) | Dedicated identity, token automount disabled |
| HorizontalPodAutoscaler (`web-app`) | Scales CPU 75% (dev 2–5, prod 3–8) |
| NetworkPolicies | Ingress deny-by-default; only Traefik may enter |

### Application flow

1. The user request reaches `app.local` (name resolved locally via `/etc/hosts` → `127.0.0.1`, see `networking-lab/dns.md`).
2. Traefik receives it through the Ingress rule.
3. The Ingress routes traffic to `web-service`.
4. The Service forwards to an available Pod (port 8080).
5. Nginx serves the HTML from the ConfigMap volume mount.

## 4. Project Structure (Kustomize)

```text
kubernetes-project/
├── base/                      # common manifests (no env differences)
│   ├── namespace.yaml  configmap.yaml  storage.yaml  rbac.yaml
│   ├── deployment.yaml service.yaml    ingress.yaml
│   ├── networkpolicy.yaml
│   └── kustomization.yaml     # namespace: k8s-project (injected once)
├── overlays/
│   ├── dev/                   # 2 replicas, HPA 2-5 @75%, development msg
│   │   ├── kustomization.yaml deployment-patch.yaml hpa.yaml
│   └── prod/                  # 3 replicas, HPA 3-8 @70%, production msg
│       ├── kustomization.yaml deployment-patch.yaml hpa.yaml
├── secret.example.yaml        # template (real secret.yaml stays local)
├── .gitignore
├── README.md
└── scripts/
    ├── deploy.sh [dev|prod]   # kubectl apply -k + local Secret
    ├── verify.sh
    └── cleanup.sh
```

Base manifests no longer repeat `namespace:` — Kustomize injects it from `base/kustomization.yaml`. The HPA lives in each overlay with explicit namespace.

## 5. Prerequisites

- Docker Desktop with Kubernetes enabled (context `docker-desktop`).
- kubectl (Kustomize included).
- Traefik Ingress Controller installed.
- metrics-server for the HPA (see §14 for the Docker Desktop TLS fix).
- The `mi-web-segura:v3` image built locally (from `../docker-lab/Dockerfile.secure`).

## 6. Configuration

Create the local Secret from the template and edit values **locally**:

```bash
cp secret.example.yaml secret.yaml
```

**Do not commit `secret.yaml` or publish real credentials.**

## 7. Deployment

```bash
./scripts/deploy.sh dev     # or: ./scripts/deploy.sh prod
```

`deploy.sh` applies the chosen overlay with `kubectl apply -k` and then the local `secret.yaml` if present.

## 8. Verification

```bash
./scripts/verify.sh
kubectl get deploy,pods,hpa,networkpolicy -n k8s-project
kubectl top pods -n k8s-project
```

## 9. Accessing the Application

Forward Traefik and request with the local hostname (resolves via `/etc/hosts`):

```bash
kubectl port-forward -n traefik service/traefik 8081:80
curl http://app.local:8081/
```

## 10. Security

- Dedicated ServiceAccount; `automountServiceAccountToken: false` (Deployment + ServiceAccount).
- Pod `securityContext` in the manifest (aligned with what was running): `allowPrivilegeEscalation: false`, `capabilities.drop: [ALL]`, `runAsNonRoot: true`, `runAsUser: 101` (uid of `nginx` in the secure image, verified with `docker run --rm mi-web-segura:v3 id nginx`).
- NetworkPolicy (ingress deny-by-default; only Traefik may reach port 8080) — see the Docker Desktop CNI caveat in §14.
- Secret manifest excluded from Git; `secret.example.yaml` template included.
- Resource requests/limits and readiness/liveness probes on port 8080.

## 11. Persistent Storage

PVC `web-storage` (1Gi, RWO, `standard` StorageClass) mounted at `/data`. Persistence tested by writing from one Pod, reading from another, deleting a Pod, and verifying data survives replacement.

## 12. Autoscaling (HPA) — verified behavior

- With metrics-server working, `kubectl get hpa` showed `cpu: 1%/75%` at rest.
- Under load (90k+ requests in 2 min, then parallel waves), CPU peaked at 62–69% — **below the 75% target, so it correctly did not scale** (nginx static content is efficient; 2 pods were enough).
- To observe the full cycle, the threshold was temporarily lowered to 30% **in the cluster only** (manifest untouched): replicas went **2 → 3 → 5** under load and, after restoring 75%, returned to **2** following the stabilization window.

## 13. Rolling update & rollback — verified

```bash
kubectl set image deployment/web-app nginx=mi-web-segura:v2 -n k8s-project
kubectl rollout status deployment/web-app -n k8s-project
kubectl rollout undo deployment/web-app -n k8s-project   # back to v3
kubectl rollout status deployment/web-app -n k8s-project
```

## 14. Troubleshooting (real incidents from this lab)

**1. HPA `<unknown>` / `Metrics API not available`** — Docker Desktop ships no metrics-server. Installed the official manifest; its pods then failed readiness: `x509: cannot validate certificate for 172.20.0.2 because it doesn't contain any IP SANs` (kubelet cert without IP SAN). Fix applied in-cluster: add `--kubelet-insecure-tls` via JSON patch (local dev only — never in production). `kubectl top` then worked.

**2. HPA created in the wrong namespace (`default`)** — the first `apply -k` created the overlay-only HPA without namespace. Fixed by adding explicit `namespace: k8s-project` to each overlay's `hpa.yaml` and deleting the orphan in `default`.

**3. CrashLoopBackOff after applying the repo manifest** — `mkdir("/var/cache/nginx/client_temp") failed (13: Permission denied)`. Root cause by diffing ReplicaSets: the cluster was running `mi-web-segura:v3` (secure image, caches under `/tmp`, port 8080) while the repo manifest pointed at stock `nginx:1.27` port 80. Aligned the manifest to reality (image `mi-web-segura:v3`, port 8080 everywhere, probes and Service `targetPort`).

**4. NetworkPolicy egress oddities (Docker Desktop CNI)** — with deny-by-default + explicit egress rules (podSelector, ClusterIP ipBlock, port-only), pod→Service traffic timed out although Traefik ingress and cross-namespace blocking worked. Without any NP the internal path returns 200. The shipped manifests therefore restrict **ingress only** (only Traefik enters — verified: allowed from `traefik` ns, blocked from `default` ns), documenting that egress restriction needs a standard CNI (Calico/Cilium) — see comments in `base/networkpolicy.yaml`. The CNI also needed the policies recreated from scratch to reconverge after in-flight edits.

**5. Rollout to v2 did not converge within the timeout** — observed once during `set image`; the immediate `rollout undo` restored v3 cleanly (documented in the session log). Treat slow rollouts under load with a longer `--timeout` and check `kubectl rollout history`.

## 15. Cleanup

```bash
./scripts/cleanup.sh
```

Requires the `docker-desktop` context and explicit confirmation (`DELETE-k8s-project`). Deleting the namespace also deletes the PVC and its data.

## 16. Learning Outcomes

- Kustomize base/overlays with per-env replicas, HPA and ConfigMap merges.
- HPA behavior under real load (including *not* scaling when unnecessary).
- NetworkPolicy design and its CNI-dependent caveats.
- Rolling updates and rollback; aligning repo manifests with cluster reality.
- metrics-server installation and kubelet TLS troubleshooting on Docker Desktop.
- CI validation of rendered manifests (`.github/workflows/k8s-ci.yml`).
