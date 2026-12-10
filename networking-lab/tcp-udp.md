# TCP vs UDP en la práctica

Por qué importa en DevOps: cada servicio de tus labs es un puerto escucha
con un protocolo. Cuando “no conecta”, la primera pregunta técnica es:
¿qué escucha, en qué protocolo, y está el puerto abierto?

## La diferencia en una tabla

| | TCP |UDP |
|---|---|---|
| Conexión | Orientado a conexión (handshake de 3 vías) | Sin conexión (se lanzan datagramas) |
| Fiabilidad | Ordenado y con retransmisión si se pierde un paquete | El que llegue, llega; si se pierde, se perdió |
| Velocidad | Más lento (establece y confirma) | Muy rápido, mínimo overhead |
| Uso típico | HTTP/HTTPS, SSH, bases de datos | DNS, streaming, juegos, telemetría |
| En tus labs | `:80/:443` web, `:22` SSH, `:3000` Grafana, `:9090` Prometheus | `:53` DNS (principalmente) |

Regla práctica: si los datos **no pueden perderse ni desordenarse** →
TCP. Si prima la velocidad y perderse un paquete es aceptable → UDP.

## Ver qué escucha en esta máquina (verificado)

```bash
# macOS (equivalente a ss -tlnp en Linux)
netstat -anv -p tcp | grep LISTEN
lsof -iTCP:3000 -sTCP:LISTEN -nP     # quien posee el puerto 3000
```

Salida real de esta sesión (extracto): tus servicios de `monitoring-lab`
escuchan en loopback (`127.0.0.1:9090` Prometheus, `:3000` Grafana,
`:3100` Loki, `:12345` Alloy, `:9093` Alertmanager, `:5001` receptor,
`:9100` node-exporter) y otros en todas las interfaces (`*`/`0.0.0.0`:
`4566` LocalStack, `8088` tu prueba de `mi-web-segura`).

- `127.0.0.1:puerto` = solo accesible desde esta máquina (**loopback**).
- `*:puerto` / `0.0.0.0:puerto` = accesible desde la red (cuidado en público).

## Comprobar conectividad real

```bash
nc -vz 127.0.0.1 3000                 # TCP: ¿alguien escucha en 3000?
curl -v http://127.0.0.1:3000/        # HTTP sobre TCP, con detalle
dig example.com @8.8.8.8 +udp         # DNS usa UDP/53 por defecto
```

Interpretar el resultado:

- **Connection refused:** el destino existe pero **nada escucha** en ese
  puerto (servicio caído o puerto equivocado).
- **Timeout:** hay firewall/SG de por medio (o la ruta no llega): el SYN
  no recibe respuesta.
- **HTTP 200:** escucha y responde (el objetivo final al depurar una web).

## Qué abrir en un firewall/SG (y qué no)

- TCP 80/443 → tu web pública (el SG de `terraform-lab` lo abre a `0.0.0.0/0`).
- TCP 22 → SSH, **solo desde tu IP /32** (validado en Terraform).
- UDP 53 → DNS saliente de tus pods/contenedores.
- Nunca expongas `*/` puertos de administración (3000/9090/12345…) a
  `0.0.0.0/0`: tus composes los publican en loopback por este motivo.

## Puerto ocupado: el error clásico

Si un `docker compose up` falla con *port is already allocated*, hay otro
proceso en ese puerto (`0.0.0.0:3000` de un contenedor anterior que sigue
corriendo, por ejemplo). Se resuelve con `lsof -i :3000` (quién) +
pararlo o mover tu servicio a otro puerto (en este lab usamos `5001`
para el receptor webhook precisamente por no chocar).

## Ejercicios rápidos (esta máquina)

1. Lista de escuchas TCP y marca cuáles son loopback vs todas-las-interfaces.
2. `nc -vz 127.0.0.1 9090` vs `nc -vz 127.0.1…`… (misma máquina, distinta IP).
3. ¿Qué protocolo usa `dig` contra un servidor y qué verías con `+tcp`?
4. Detecta un puerto ocupado: intentá levantar dos veces el mismo compose.
