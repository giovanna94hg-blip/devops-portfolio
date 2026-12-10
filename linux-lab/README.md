# Linux Lab — sistema, usuarios, servicios y automatización

Laboratorio de administración de sistemas ejecutado sobre esta Mac
(macOS) con su capa portable a Linux (el mismo conocimiento que usarás
en la EC2 de `terraform-lab`, donde sí hay `systemd`). Nada aquí toca tu
sistema de forma destructiva: los scripts importantes incluyen modo
*dry-run* y la auditoría es de solo lectura.

## 1. Identidad, usuarios y sudo

```bash
id                     # uid/gid/grupos de tu sesión
whoami                 # nombre corto
sudo -l                # que puedes ejecutar con sudo (pide password)
```

- En esta Mac perteneces al grupo `admin` (puedes escalar con sudo).
- **macOS:** usuarios en Directory Services (`dscl . -list /Users UniqueID`),
  administradores en el grupo `admin`.
- **Linux:** cuentas en `/etc/passwd`, grupos en `/etc/group`, sudo en
  `/etc/sudoers` + `/etc/sudoers.d/`. Alta segura de usuario (Linux):

```bash
sudo useradd -m -s /bin/bash -G sudo deploy   # usuario + home + grupo sudo
sudo passwd deploy                             # clave (nunca por chat)
sudo visudo -c                                 # validar sudoers ANTES de guardar nada
```

- `visudo` es la única forma segura de editar sudoers (valida sintaxis;
  un error aquí puede dejarte sin sudo). En esta sesión quedó validado
  el enfoque con `visudo -c` (requiere tu password interactiva).
- `scripts/audit-users.sh` (este lab) lista usuarios humanos, admins y
  permisos sensibles sin modificar nada — verificado en esta Mac
  (detecta a `giovanna` y a otra cuenta local, ambas uid≥500, y que tu
  `~/.ssh/id_ed25519` tiene permisos `600` correctos).

## 2. Permisos (lo que sale mal en producción)

```bash
ls -l archivo            # -rw-r--r-- : dueño | grupo | otros
chmod 600 ~/.ssh/id_ed25519   # solo dueño lee/escribe (OBLIGATORIO en SSH)
chmod 700 ~/.ssh              # solo dueño entra al directorio
ssh -i ~/.ssh/id_ed25519 host # SSH rechaza claves con permisos laxos (600 o menos)
```

Octales que debes memorizar: `4` lectura, `2` escritura, `1` ejecución;
`600` = `rw-------`, `644` = `rw-r--r--`, `755` = `rwxr-xr-x`.

En esta Mac tu clave privada ya está en `600` (verificado con
`stat`/`ls -l`) — sin esto AWS/SSH abren el grifo o se niegan.

## 3. Servicios: launchd (macOS) ↔ systemd (Linux)

| Concepto | macOS (aquí) | Linux (EC2) |
|---|---|---|
| Daemon de servicios | `launchd` (`launchctl list`) | `systemd` (`systemctl`) |
| Arrancar un servicio | `launchctl load -w ~/Library/LaunchAgents/x.plist` | `sudo systemctl start <svc>` |
| Logs del servicio | `log show --predicate 'process == "x"'` | `journalctl -u <svc>` |

La idea es la misma: un proceso supervisor mantiene servicios, los
relanza si caen y centraliza sus logs. En la EC2 de `terraform-lab` el
`user_data` usa `systemctl enable --now docker` (arrancar + habilitar al
boot) — el equivalente exacto de `launchctl load -w`.

## 4. Automatización: cron y scripts auditables

```bash
crontab -e               # en esta Mac aun no tienes ninguno (verificado)
# m h dom mon dow comando  -> ejemplo diario 02:00 con backup del lab:
# 0 2 * * * /ruta/a/linux-lab/scripts/backup-home.sh ~/datos ~/backups 7
```

`scripts/backup-home.sh` (este lab, probado):

- Crea `backup-<fecha>.tar.gz` del origen y rota borrando copias de más
  de N días **solo dentro del destino** y solo con el patrón
  `backup-*.tar.gz` (nunca borra fuera de ahí).
- `DRY_RUN=1` lo prueba sin crear ni borrar nada — práctica obligada
  antes de programar el cron de verdad.

Verificado en esta sesión: sintaxis OK, dry-run correcto, copia real
creada y listado con `tar -tzf` (contiene la estructura del origen).

## 5. Herramientas del día a día (presentes aquí)

`bash`/`zsh`, `awk`, `sed`, `grep`, `find`, `tar`, `rsync`, `scp`, `ssh`
están en tu Mac (`command -v` lo confirmó). No presentes (solo Linux):
`systemctl`, `journalctl`, `useradd` — se practican en la EC2 o un
contenedor Linux, nunca “inventados” en macOS.

Ejercicios de texto recomendados (rápidos y verificables):

```bash
ps aux | grep -v grep | head              # procesos
awk -F: '$3>=500 {print $1, $3}' /etc/passwd   # (Linux) usuarios humanos
find . -name '*.log' -mtime +7             # logs viejos a rotar
grep -R "ERROR" /ruta/logs | head          # buscar en muchos ficheros
du -sh ~/devops-portfolio/* | sort -h      # que ocupa mas
```

## Archivos

| Archivo | Qué es |
|---|---|
| `scripts/backup-home.sh` | Backup con rotación y dry-run (probado) |
| `scripts/audit-users.sh` | Auditoría de usuarios/admins/permisos (solo lectura) |
| `README.md` | Esta guía (doble capa macOS↔Linux) |

## Siguientes practicas sugeridas

- [ ] Crear un `LaunchAgent` local que corra `backup-home.sh` a diario
      (equivalente `systemd timer` en Linux).
- [ ] En la EC2: `systemctl status docker`, `journalctl -u docker -n 50`.
- [ ] Probar `chmod 644` en una copia de clave y ver cómo SSH la rechaza
      (en un fichero temporal, nunca en la real).
