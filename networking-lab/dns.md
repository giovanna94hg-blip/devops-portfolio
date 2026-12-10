# DNS — guía práctica

Por qué este tema importa en DevOps: casi todo fallo de conectividad empieza
en el DNS (“¿resuelve el nombre a la IP correcta?”). En este portafolio lo
usamos a diario: servicios de Compose se resuelven por nombre (`prometheus`,
`node-exporter`), Ingress escucha por host (`app.local`) y el `user_data`
de la EC2 descarga de `github.com`.

## ¿Qué es DNS en una frase?

Un sistema distribuido que traduce **nombres** (`example.com`) a **IPs**
(`93.184.215.14`) y otros datos (correo, alias…). Cuando tecleas una URL,
tu sistema pregunta primero en su caché local y luego a un servidor
recursivo, que a su vez puede consultar la jerarquía: raíz → TLD → autoritativo.

## Tipos de registro (los que verás en trabajo real)

| Registro | Qué guarda | Ejemplo real verificado |
|---|---|---|
| `A` | Nombre → IPv4 | `example.com → 172.66.147.243` |
| `AAAA` | Nombre → IPv6 | `example.com → 2606:4700:10::6814:179a` |
| `CNAME` | Alias → otro nombre | `www.google.com → (cadena de alias)` |
| `MX` | Servidores de correo del dominio (con prioridad) | `gmail.com → 40 alt4.gmail-smtp-in.l.google.com.` |
| `TXT` | Texto libre (SPF/DKIM, verificación…) | registros de verificación de dominio |

Comprobado con:

```bash
dig example.com A +short
dig example.com AAAA +short
dig www.google.com CNAME +short
dig gmail.com MX +short
nslookup example.com
host example.com
```

## Consultar DNS desde macOS

```bash
dig example.com             # consulta completa (cabeceras, TTL, servidor)
dig +short example.com A    # solo la respuesta, lista para scripts
dscacheutil -q host -a name example.com   # lo que usa el sistema (caché local)
```

**Trampa clásica:** `dig` pregunta **directamente al servidor DNS**
ignorando `/etc/hosts`, mientras que `ping`/`curl`/el navegador usan el
resolvedor del sistema (que sí lee `/etc/hosts` y su caché). Por eso un
nombre local puede funcionar en el navegador y dar `NXDOMAIN` en `dig`:
no es un error, son dos rutas distintas. Lo verificamos abajo con
`app.local`.

## `app.local` en esta máquina (verificado el 2026-12-10)

Entrada añadida a `/etc/hosts` y caché vaciada:

```bash
echo "127.0.0.1 app.local" | sudo tee -a /etc/hosts
sudo dscacheutil -flushcache
sudo killall -HUP mDNSResponder
```

Salida real tras aplicarlo:

```text
$ grep app.local /etc/hosts
127.0.0.1 app.local

$ dscacheutil -q host -a name app.local
name: app.local
ip_address: 127.0.0.1

$ ping -c 1 app.local
64 bytes from 127.0.0.1: icmp_seq=0 ttl=64 time=0.091 ms

$ dig app.local
;; ->>HEADER<<- opcode: QUERY, status: NXDOMAIN
```

La última línea es la trampa documentada arriba: `dig` no consulta
`/etc/hosts`, así que para el servidor DNS público `app.local` no existe.
Para todo el sistema (y Kubernetes/Traefik, más abajo) sí resuelve.

## TTL y caché

- **TTL:** segundos que una respuesta puede cachearse. Un TTL alto
  acelera y protege al servidor, pero retrasa los cambios de IP.
- **Caché local:** cada sistema y cada resolvedor guarda respuestas; por
  eso un cambio de DNS puede tardar en “verse” según la máquina.
- **Vaciar en macOS:** `sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder`.
- **En contenedores:** cada red de Docker tiene su propio DNS interno,
  que resuelve nombres de servicio (`web`, `prometheus`) sin pasar por
  tu `/etc/hosts` ni por internet. Es el mismo concepto aplicado dentro
  del bridge (ver el P2 de networking de `docker-lab`).

## Conexión con el lab de Kubernetes

El Ingress del proyecto escucha el host `app.local`. Flujo completo:

1. Tu navegador/`curl` resuelve `app.local` → gracias a `/etc/hosts` es
   `127.0.0.1` (tu máquina).
2. La petición llega a Traefik, que lee el header `Host: app.local` y
   aplica la regla del Ingress.
3. Traefik la envía al `web-service`, y el Service la reparte entre los
   pods del Deployment.

```bash
kubectl port-forward -n traefik service/traefik 8081:80
curl http://app.local:8081/        # sin -H Host: ahora el nombre resuelve solo
# retorno esperado: el HTML del ConfigMap del proyecto
```

Antes de este paso, el `curl` necesitaba `-H "Host: app.local"` porque
el nombre no resolvía; ahora resuelve por la vía local estándar.

## Checklist de troubleshooting DNS

1. ¿Resuelve el nombre? `dscacheutil -q host -a name <host>` o `ping -c1 <host>`.
2. ¿Es el resolvedor o el servidor? Compara con `dig <host>` (ignora `/etc/hosts`).
3. ¿Hay entrada local? `grep <host> /etc/hosts`.
4. ¿Caché vieja? Vacía con `dscacheutil -flushcache` y reintenta.
5. ¿TTL correcto en el registro autoritativo? `dig <host>` muestra el TTL en `ANSWER SECTION`.
