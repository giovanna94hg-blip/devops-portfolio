# Subnetting — ejercicios resueltos

Por qué importa en DevOps: cada VPC/subred que creás con Terraform es una
decisión de subnetting (en `terraform-lab` usás `10.0.0.0/16` con una
subred pública `10.0.1.0/24`). Entender red/máscara/broadcast/rango útil
es la base y sale en toda entrevista de redes.

## Conceptos mínimos

- **Dirección IP** (IPv4): 32 bits, escrita como 4 octetos (`192.168.10.10`).
- **Máscara / prefijo**: cuántos bits identifican la **red** (`/24` = 255.255.255.0).
- **Dirección de red:** IP con los bits de host a cero (`192.168.10.0`).
- **Broadcast:** IP con los bits de host a uno (`192.168.10.255` en un /24).
- **Rango útil:** entre red+1 y broadcast−1 (se excluyen ambos extremos).
- **Hosts útiles** en un /n: `2^(32−n) − 2`.

## Herramientas

```bash
ipconfig getifaddr en0          # tu IPv4 actual (macOS)
ipconfig getsummary en0         # interfaz completa (mascara, router)
ipcalc 192.168.10.10/24         # red, broadcast y rango de una IP/prefijo
ipcalc 192.168.10.0/24 -s 26    # dividir un /24 en subredes de /26
```

En Linux: `ip addr`, `ip route`, `ipcalc` (mismo paquete).

## Tu red real hoy (esta Mac, anonimizada)

```text
Interfaz: en0 (Wi-Fi) · Gateway: 192.168.x.x · Máscara: 255.255.255.0 (/24)
```

Es una red doméstica típica: /24 = 254 hosts útiles (`.1` suele ser el
router, el resto DHCP). Lo verificás con los comandos de arriba.

## Ejercicio guiado 1 — partir un /24 en 4 subredes /26

Objetivo: empresa pequeña con 4 departamentos de ~50 equipos cada uno.
Partir `192.168.10.0/24` en /26 (cada una: 64 direcciones, 62 útiles).

| Subred | Red | Broadcast | Rango útil | Uso típico |
|---|---|---|---|---|
| 1 | `192.168.10.0/26` | `192.168.10.63` | `.1 – .62` | Oficina / router `.1` |
| 2 | `192.168.10.64/26` | `192.168.10.127` | `.65 – .126` | Invitados |
| 3 | `192.168.10.128/26` | `192.168.10.191` | `.129 – .190` | Servidores desde `.10` |
| 4 | `192.168.10.192/26` | `192.168.10.255` | `.193 – .254` | IoT |

Cálculo a mano (método reutilizable): un /26 fija los 2 primeros bits
del último octeto (`00`, `01`, `10`, `11` → sumás 64 cada salto:
0, 64, 128, 192). Cada subred siempre resta 2 (red y broadcast).

Verificación con la herramienta:

```bash
ipcalc 192.168.10.0/24 -s 26
```

## Ejercicio guiado 2 — ¿cuántos hosts necesito? (al revés)

Necesitás 100 hosts útiles → buscás el prefijo con `2^hostbits − 2 ≥ 100`:
`2^7 − 2 = 126` ✓ → host bits = 7 → prefijo `/25` (red de 128 direcciones).

Necesitás 500 hosts → `2^9 − 2 = 510` ✓ → `/23` (512 direcciones).

Regla mentalDevOps: primero el número de hosts, de ahí el prefijo, de
ahí la máscara.

## Ejercicio guiado 3 — leer una IP desconocida

Dada `10.0.1.10/24` (la subred pública de tu VPC en Terraform):

- ¿Red? `10.0.1.0` · ¿Broadcast? `10.0.1.255` · ¿Rango útil? `.1–.254`
- ¿Está en la misma subred que `10.0.1.200`? Sí (mismo /24).
- ¿Y que `10.0.2.5`? No: distinto tercer octeto → otra subred → pasa por el router.

Comprobación: `ipcalc 10.0.1.10/24`.

## Errores típicos (y de entrevista)

1. Contar la dirección de red y el broadcast como hosts utilizables.
2. Confundir “misma IP pública” con “misma subred” (tras NAT todo el LAN
   comparte una IP pública, pero son subredes distintas).
3. Olvidar que cada salto de subred `/26` suma 64 (2^6), no “25 %” a ojo.
4. Pensar que `/24` siempre alcanza: con más de 254 dispositivos hay que
   subir el prefijo o partir en subredes con router entre ellas.
