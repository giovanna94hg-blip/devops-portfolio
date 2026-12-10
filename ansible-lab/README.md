# Ansible Lab — configuración idempotente

Ansible aprovisiona y configura servidores de forma declarativa e
**idempotente**: ejecutar el mismo playbook dos veces no duplica ni
rompe nada (la segunda pasada reporta `changed=0`). Este lab lo
demuestra localmente y documenta el equivalente sobre la EC2 de
`terraform-lab`.

## Qué hace el playbook (verificado)

`playbooks/site.yml` contra `localhost` (conexión local):

1. Crea la estructura `~/ansible-lab-test/` (`site/`, `logs/`).
2. Despliega `site/index.html` — si el contenido cambia, un **handler**
   se ejecuta (aquí simulado con `debug`; en la EC2 sería reiniciar el
   servicio con `systemd`).
3. Deja un `motd.txt` marcado como “no editar a mano”.

### Evidencia de idempotencia (esta sesión)

```text
$ ansible -m ping local            → "ping": "pong"
$ ansible-playbook playbooks/site.yml
  PLAY RECAP: ok=4 changed=3        (1ª pasada: crea todo + handler)
$ ansible-playbook playbooks/site.yml   (2ª vez)
  PLAY RECAP: ok=3 changed=0        (sin cambios: idempotente)
$ ansible-playbook playbooks/site.yml --check
  PLAY RECAP: ok=3 changed=0        (simulación sin aplicar)
```

El handler se disparó solo en la pasada 1 — exactamente el
comportamiento deseado (solo reinicia el servicio si algo cambió).

## Cómo ejecutarlo

```bash
cd ansible-lab
ansible -m ping local
ansible-playbook playbooks/site.yml
ansible-playbook playbooks/site.yml        # 2ª vez: changed=0
ansible-playbook playbooks/site.yml --check
ls -l ~/ansible-lab-test/site/
```

## Equivalente en la EC2 (documentado, no ejecutado en esta sesión)

El mismo playbook, cambiando inventario y conexión SSH:

```ini
# inventory/ec2.ini (crear tras un apply de terraform-lab)
[ec2]
<IP_PUBLICA> ansible_user=ec2-user ansible_ssh_private_key_file=~/.ssh/id_ed25519
```

```yaml
# Sustituciones en el playbook para la EC2:
- ansible.builtin.dnf: name=docker state=present   # en vez de estructura local
- ansible.builtin.systemd: name=docker state=started enabled=yes
- Handler real: systemd restart del servicio afectado
```

Este es el paso natural tras el backend remoto de Terraform: Terraform
crea la máquina; Ansible la configura. Ejecutar ese ciclo completo
(apply → ansible-playbook por SSH → destroy) queda como práctica
explícita — requiere tu terminal para el SSH (ver la nota de doble
egreso en `terraform-lab/README.md`).

## Conceptos que demuestra

- **Inventario** por grupos (`[local]`, `[ec2]`) y conexión local vs SSH.
- **Idempotencia:** estado deseado declarado; el módulo solo cambia lo
  que difiere (`file`, `copy` con `content`).
- **Handlers:** reacciones solo ante cambios reales.
- **`--check`:** simulación sin aplicar (auditoría previa a producción).
- **Variables y `loop`:** estructura declarada una vez, aplicada N veces.

## Archivos

| Archivo | Qué es |
|---|---|
| `ansible.cfg` | Configuración (inventario por defecto, sin retry files) |
| `inventory/localhost.ini` | Inventario local de práctica |
| `playbooks/site.yml` | Playbook verificado (2 pasadas idempotentes) |
| `README.md` | Esta guía + equivalente EC2 documentado |
