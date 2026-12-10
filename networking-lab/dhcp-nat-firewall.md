# DHCP, NAT y Firewall/Security Groups

Tres conceptos que conectan tu casa con tu nube: cómo conseguís IP
automáticamente (DHCP), cómo toda tu red sale por una sola IP pública
(NAT) y quién decide qué entra y qué sale (firewall / Security Group).

## DHCP — tu IP automática de hoy

Al conectarte por Wi-Fi (`en0`), tu router actúa como servidor DHCP: le
pedís IP y te asigna una privada (p. ej. `192.168.x.x`) más la puerta de
enlace y el servidor DNS, por un tiempo (la *concesión*).

Lo verificás en esta máquina:

```bash
ipconfig getifaddr en0            # tu IPv4 privada actual
ipconfig getsummary en0           # mascara, router/gateway, BSSID (oculto)
route -n get default              # gateway por defecto
```

En la nube el equivalente es el DHCP de la VPC de AWS (opciones DHCP +
la IP privada que vimos en `terraform-lab`: `10.0.x.x`).

## NAT — una IP pública para toda la casa (y para la nube)

Tu Mac tiene una IP **privada** (`192.168.x.x`, que no existe en
internet). Al salir a internet, el router hace **NAT**: reescribe tu IP
privada por la pública de la línea y recuerda la traducción para
responderte. Por eso todos los dispositivos de casa se ven desde fuera
con la **misma** IP pública.

Lo mismo ocurre en AWS: tu EC2 en una subred pública recibe IP pública
automática (`map_public_ip_on_launch = true` en `modules/network`) y su
tráfico NAT lo gestiona la VPC/IGW. Los ejemplos del lab lo verificaron
con la CLI (`aws ec2 describe-instances` → `PublicIpAddress` presente).

> Implicancia DevOps: “mi IP actual” para el SG `/32` es la **pública de
> tu salida** (la que ve `curl checkip.amazonaws.com`). Si cambia (otra
> red, VPN, re-asignación del ISP), el SSH deja de pasar — por eso se
> captura en el momento de aplicar, con la ruta que usará SSH.

## Firewall en macOS / Security Group en AWS

Ambos filtran paquetes por IP/puerto/protocolo, pero su modelo difiere:

| | Firewall macOS (socketfilterfw) | Security Group AWS |
|---|---|---|
| Dónde | En tu Mac, por aplicación | En la VNIC de la EC2, por diseño |
| Modelo | Principalmente de salida (por app) | Stateful: si entra una conexión permitida, la respuesta sale sola |
| Regla típica | Permitir app X | 22 solo desde mi IP /32; 80/443 público |

Tu SG de `terraform-lab` (verificado con `describe-security-groups`)
permite: TCP 22 desde `/32` del operador, TCP 80/443 desde `0.0.0.0/0`,
egress libre. Todo lo demás queda denegado por defecto.

> Stateful en una frase: el SG recuerda las conexiones que dejó entrar
> y admite su tráfico de vuelta sin reglas de egress especiales para la
> respuesta (por eso el egress libre que definimos es para conexiones
> *iniciadas* por la instancia, como descargas de `user_data`).

## Por qué `0.0.0.0/0` en el 22 es peligroso (y en el 80 no)

- Puerto **22 (SSH)**: exponerlo a todo internet invita escaneos y
  fuerza bruta constantes (hay bots 24/7). Por eso la variable de
  Terraform valida `/32` (el plan con `0.0.0.0/0` **falla**).
- Puerto **80/443 (web)**: tu página es pública por diseño; el riesgo
  se gestiona en la app/TLS, no ocultando el puerto.

## Referencias en este portafolio

- SG: `terraform-lab/modules/network` (reglas `aws_vpc_security_group_*`).
- Tu IP en el SG: solo por terminal (`TF_VAR_ssh_allowed_cidr`), jamás en Git.
- Loopback vs público en Docker: los composes publican en `127.0.0.1`
  por defecto (ver `monitoring-lab/docker-compose.yml`).
