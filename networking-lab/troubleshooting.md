# Guía de troubleshooting de red (checklist reutilizable)

Para el síntoma más común de DevOps: **“no carga la web / no conecta”**.
Ejecutá en orden; no saltes pasos. Cada paso tiene su comando (macOS;
en Linux el equivalente va entre paréntesis).

## Checklist paso a paso

### 1. ¿Resuelve el nombre? (DNS)

```bash
dscacheutil -q host -a name app.local     # (Linux: getent hosts app.local)
ping -c 1 app.local
```

- Si no resuelve → revisá `/etc/hosts` y la caché
  (`sudo dscacheutil -flushcache`). Ver `dns.md` (ojo: `dig` ignora `/etc/hosts`).

### 2. ¿Hay ruta hasta el destino? (red/ruteo)

```bash
route -n get default          # (Linux: ip route)
traceroute app.local          # saltos hasta el destino (puede tardar)
```

- Si el gateway es el esperado y no hay respuesta al primer salto, el
  problema es de red local (Wi-Fi/router), no de tu app.

### 3. ¿Algo escucha en el puerto correcto? (servicio)

```bash
netstat -anv -p tcp | grep LISTEN   # (Linux: ss -tlnp)
lsof -iTCP:3000 -sTCP:LISTEN -nP    # quién posee el puerto concreto
docker ps                            # ¿corre el contenedor/servicio?
docker compose ps                    # (en el lab correspondiente)
curl -v http://127.0.0.1:3000/       # ¿responde en local?
```

- Local responde pero remoto no → el servicio está bien; mirá 4 y 5.
- Ni local responde → el servicio está caído: `docker logs <svc> --tail=50`.

### 4. ¿Está abierto en el firewall/SG? (filtro)

- **macOS local:** el firewall de la app (`/usr/libexec/ApplicationFirewall/socketfilterfw`).
- **Nube (Security Group):** `aws ec2 describe-security-groups` o mirá tu
  Terraform: en `terraform-lab` el SG abre 80/443 a `0.0.0.0/0` y 22 solo
  a tu IP `/32`. Un timeout (no refused) suele ser SG/firewall.
- **Docker:** el puerto se publica en el compose (`127.0.0.1:3000:3000` =
  solo loopback; sin prefijo = todas las interfaces).

### 5. Capa HTTP (ya hay conexión TCP)

```bash
curl -v http://app.local:8081/      # verbosidad: DNS, conexión, cabeceras
curl -s -o /dev/null -w '%{http_code}\n' http://app.local:8081/
```

- 200 → funciona. 502/503 → el proxy (Traefik) no encuentra backend sano.
  Revisá `kubectl get endpoints` / logs de Traefik.
- Verbose muestra en qué fase muere: DNS → connect → TLS → HTTP.

## Tabla síntoma → causa probable

| Síntoma | Causa típica | Primer comando |
|---|---|---|
| `Unknown host` | Nombre no resuelve | `dscacheutil -q host -a name <h>` |
| `Connection refused` | Nada escucha en el puerto | `lsof -i :<puerto>` |
| `Connection timed out` | Firewall/SG o sin ruta | `route -n get default` + SG |
| `502 Bad Gateway` (Ingress) | Pod/backend caído tras el proxy | `kubectl get pods,endpoints` |
| Funciona en local, no desde fuera | Puerto en loopback o SG cerrado | compose `ports:` + SG |
| Puerto ocupado al arrancar | Otro proceso/contenedor anterior | `lsof -i :<puerto>` |

## Antes de escalar el problema, anotá

- Comando exacto que falla y su salida completa.
- ¿Desde dónde lo probás (local, otro contenedor, internet)?
- ¿Qué cambió justo antes (deploy, compose, SG)?

En este portafolio cada incidente real quedó documentado en el README de
su lab (p. ej. el `ENOSPC` de build en `terraform-lab`, el `wget` ausente
en el healthcheck de `docker-lab`, el `x509` de metrics-server en
`kubernetes-project`) siguiendo esta misma checklist.
