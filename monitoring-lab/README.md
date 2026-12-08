# Monitoring Lab — Prometheus, Grafana, Loki y Alloy

Stack de observabilidad completo levantado con Docker Compose: métricas del
host (node-exporter), reglas de alerta en Prometheus, visualización en
Grafana y logs de contenedores recolectados por Grafana Alloy hacia Loki.

## Arquitectura

```text
                    scrapes :9100/metrics
node-exporter ───────────────────────────► Prometheus ──► Grafana
   (métricas del host)                      (metricas+reglas)  ▲
                                              alert-rules.yml   │ datasources
                                                                │
contenedores con etiqueta logging=true ─► Alloy ──push──► Loki ─┘
   (logs vía Docker API / socket)          (config.alloy)  (logs)
```

| Servicio | Imagen (pineada) | Puerto host | Rol |
|---|---|---|---|
| `prometheus` | `prom/prometheus:v2.54.1` | `127.0.0.1:9090` | Métricas + reglas de alerta (`alert-rules.yml`) |
| `node-exporter` | `prom/node-exporter:v1.8.2` | `127.0.0.1:9100` | Métricas del host (CPU, memoria, disco, red) |
| `grafana` | `grafana/grafana:11.5.2` | `127.0.0.1:3000` | Dashboards sobre Prometheus y Loki |
| `loki` | `grafana/loki:3.3.2` | `127.0.0.1:3100` | Almacén de logs consultable por LogQL |
| `alloy` | `grafana/alloy:v1.5.1` | `127.0.0.1:12345` | Recolecta logs de contenedores y los envía a Loki |

Todos los puertos se publican **solo en loopback** (`127.0.0.1`): el stack es
accesible desde esta máquina, no desde la red local.

## Cómo levantarlo

```bash
cd monitoring-lab
cp .env.example .env        # opcional: cambia la contraseña de Grafana
docker compose up -d
docker compose ps
```

Credenciales por defecto del laboratorio: Grafana `admin` / `admin`
(o las de tu `.env`, que nunca se commitea).

- Prometheus: http://localhost:9090 → *Status → Targets* (ambos `UP`), *Alerts*
- Grafana: http://localhost:3000
- Alloy UI: http://localhost:12345

Para bajarlo conservando los datos: `docker compose down`.
⚠️ `docker compose down -v` **borra** métricas, logs y dashboards
(los volúmenes con nombre `prometheus-data`, `grafana-data`, etc.).

## Verificación rápida

```bash
curl -s http://localhost:9090/-/healthy        # Prometheus
curl -s http://localhost:3000/api/health       # Grafana
curl -s http://localhost:3100/ready            # Loki (tarda unos segundos)
curl -s -G http://localhost:9090/api/v1/query --data-urlencode 'query=up'
```

Consultas de ejemplo:

- PromQL: `up`, `100 * (1 - avg(rate(node_cpu_seconds_total{mode="idle"}[5m])))`
- LogQL: `{container="monitoring-lab-prometheus-1"}`

## Decisiones y troubleshooting documentado

- **DNS de servicio:** en la red de Compose los servicios se resuelven por su
  nombre (`node-exporter:9100`, `prometheus:9090`). `localhost` dentro de un
  contenedor apunta al propio contenedor, no al servicio vecino.
- **Recolección de logs opt-in (`logging=true`):** sin filtro, Alloy descubre
  *todos* los contenedores del host y, con el volumen de posiciones vacío,
  reproduce su histórico completo. Loki rechaza entradas con más de 7 días
  (`timestamp too old`, HTTP 400) e inunda los logs de Alloy de errores.
  Solución aplicada: solo se recolectan contenedores etiquetados
  `logging=true` (ver `docker-compose.yml` y la regla `keep` en
  `alloy/config.alloy`). Cualquier contenedor puede sumarse con
  `--label logging=true`.
- **Docker Desktop (macOS):** el montaje `/:ro,rslave` de node-exporter falla
  en la VM de Docker Desktop (`not a shared or slave mount`). Se usa `/:ro`
  a secas; `/proc` y `/sys` se montan explícitamente.
- **Persistencia:** Prometheus retiene 7 días (`--storage.tsdb.retention.time=7d`).
- **Secretos:** la contraseña de Grafana va por variable de entorno (`.env`
  ignorado en Git; se publica `.env.example`).

## Archivos

| Archivo | Qué es |
|---|---|
| `docker-compose.yml` | El stack completo (red `monitoring-lab-net`, volúmenes con nombre) |
| `prometheus.yml` | Targets: `prometheus:9090` y `node-exporter:9100` |
| `alert-rules.yml` | Alerta `HighCPUUsage` (CPU > 80% durante 1m) |
| `alloy/config.alloy` | Descubrimiento Docker → Loki, con filtro `logging=true` |
| `.env.example` | Plantilla de credenciales de Grafana |

## Siguientes pasos

- [ ] Datasources de Grafana aprovisionados por código (Prometheus + Loki)
- [ ] Dashboard importado y versionado en el repo
- [ ] Alertmanager conectado a la regla `HighCPUUsage` y alerta disparada en directo
