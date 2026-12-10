# Guía de trabajo DevOps — checklist para encargos reales

> Cómo pedir, ejecutar y cerrar una tarea DevOps sin improvisar.
> Úsala como plantilla: copia la sección 1, dime qué fase quieres y
> qué nivel de permiso me das (solo lectura / plan / aplicar).

---

## 1. Plantilla de encargo (copia, rellena y pégala)

```text
OBJETIVO:      <qué debe quedar funcionando, en una frase>
ENTORNO:       dev / staging / prod  (si es prod: ventana y aprobador)
REPO/RUTA:     <repo o carpeta exacta>
ACCESOS:       <cuenta/región/perfil; NUNCA pegues claves en el chat>
ALCANCE:       <qué SÍ entra>  /  <qué NO entra>
RESTRICCIONES: <coste máximo, horario, compliance, no downtime, etc.>
CRITERIO DE ÉXITO: <señal verificable: HTTP 200, plan sin cambios,
               alerta disparada, deploy en verde...>
ROLLBACK:      <cómo volvemos atrás si sale mal>
PLAZO/RESPUESTA: <cuándo y por dónde aviso: PR, ticket, chat>
```

Sin estos datos, lo correcto es parar y pedirlos. Un encargo vago +
acceso a producción es la combinación que rompe sistemas.

---

## 2. Las 9 fases (en orden, sin saltarse la revisión)

### Fase 0 — Revisión/auditoría (SOLO LECTURA, siempre primero)

- **Objetivo:** entender qué hay antes de tocar nada.
- **Acciones:** leer repo y manifiestos, `git status/log`, inventario
  (nube/contenedores/clúster), métricas y logs recientes, coste actual.
- **Entregable:** resumen de estado + riesgos detectados.
- **Diálogo útil:** *“Primero solo lectura, no cambies nada.”*

### Fase 1 — Diseño (antes de codificar)

- **Entregable:** diagrama simple (qué habla con qué, puertos, entornos),
  decisiones y alternativas, estimación de coste, plan de rollback.
- Para cambios con ADR: una nota corta `docs/adr-xxxx.md`
  (contexto → decisión → consecuencias). No hace falta para un fix de 1 línea.
- **Diálogo útil:** *“Haz propuesta y costes primero, sin implementar.”*

### Fase 2 — Seguridad (gate antes de implementar)

Checklist mínimo (detalles en §4): secretos fuera de Git, permisos
mínimos, red cerrada por defecto, imágenes pineadas, escaneo.

### Fase 3 — Implementación (en el entorno bajo, primero)

Orden sugerido según la pieza:

| Pieza | Archivos típicos |
|---|---|
| Infra (Terraform) | `main.tf`, `variables.tf`, `outputs.tf`, `modules/*` (red, servidor), backend S3 con lock, `.terraform.lock.hcl` |
| App (Docker) | `Dockerfile` pineado (sin `:latest`), `.dockerignore`, `docker-compose.yml`, `HEALTHCHECK` |
| Orquestación (K8s) | `base/` + `overlays/dev|prod` (Kustomize/Helm), probes, `resources`, HPA, PDB, NetworkPolicy, Ingress+TLS |
| Configuración (Ansible) | `ansible.cfg`, `inventory/`, `playbooks/*.yml` (idempotentes: 2ª pasada `changed=0`) |

Reglas: nada de secretos en ficheros del repo (solo `*.example`),
versiones pineadas en provider/imágenes/acciones, tags de coste
(`Project`/`Owner`/`ManagedBy`) en todo recurso cloud.

### Fase 4 — Pruebas (en dev/staging, con evidencia)

- **Estáticas:** `terraform fmt -check`/`validate`/`test`, `promtool`/
  `amtool check-config`, `kubeconform` o `kustomize build`,
  `bash -n` en scripts, YAML válido.
- **Funcionales:** levantar y probar de verdad (curl 200, login,
  flujo completo), no conformarse con “contenedor Up”.
- **Negativas (las que distinguen un buen trabajo):** secreto inválido
  rechazado, puerto cerrado timeout, alerta que **dispara** de verdad,
  rollback ensayado.
- **Diálogo útil:** *“Demuestra cada cosa ejecutando, con salida real.”*

### Fase 5 — Revisión del cambio (antes del commit)

1. `git status` — ¿qué cambió exactamente?
2. `git add <rutas explícitas>` — **nunca** `git add .` a ciegas.
3. `git diff --cached` — buscar secretos/state/claves.
4. Commit atómico con mensaje `tipo(ámbito): qué y por qué`.

### Fase 6 — Despliegue (con ventana y responsable)

- Promoción dev → staging → prod; en prod, aprobación humana explícita.
- Estrategia: rolling (defecto), blue/green o canary si el riesgo lo exige.
- Verificar tras desplegar: salud, métricas clave, logs sin errores nuevos.
- **Si algo huele mal:** parar y revertir (ver §6), no “arreglar sobre la marcha” en prod.

### Fase 7 — Observabilidad mínima (no opcional)

Todo servicio nuevo nace con: métrica de salud o probe HTTP, dashboard
(por código, no a mano) y **una alerta probada en directo** que avise a
un canal real. Ver §7.

### Fase 8 — Documentación y entrega

- README/rubbook actualizado: cómo arrancar, cómo verificar, cómo
  revertir, cómo destruir (y su coste).
- Incidentes encontrados durante la tarea, dentro del README con causa
  y solución (es la evidencia más valiosa en una entrevista).
- Criterio de éxito de la §1 marcado como cumplido (o no, con honestidad).

### Fase 9 — Cierre y limpieza (coste $0 al terminar)

- [ ] Destruir recursos temporales (`terraform destroy` + verificar 0 vivas).
- [ ] Borrar claves/credenciales temporales; rotar si algo se expuso.
- [ ] Quitar contenedores/datos de prueba locales que ya no sirven.
- [ ] Dejar solo lo que deba seguir facturando, y decir cuánto.

---

## 3. Qué archivos pedir según la tarea

| Tarea | Pide estos artefactos |
|---|---|
| **Nueva web/app** | Dockerfile pineado + `.dockerignore`, compose o K8s (probes, resources, ingress+TLS), CI build+push+scan, healthcheck, backup de datos |
| **Infraestructura AWS** | Módulos Terraform (red/servidor), backend remoto con lock, `variables` tipadas sin defaults secretos, `plan` revisado, tags, estimación de coste y plan de destroy |
| **Bug “no carga”** | Checklist networking (DNS→ruta→puerto→firewall→HTTP), logs del servicio, estado de endpoints, reglas SG/NP afectadas |
| **Alerta nueva** | Regla + validación (`promtool test rules`), Alertmanager, canal de aviso real, prueba disparando la condición, dashboard |
| **CI/CD nuevo** | Workflow con triggers por `paths`, pin de versiones, secretos solo en el gestor, sin `apply` automático a prod sin aprobación |
| **Hacerlo más seguro** | Escaneo (`gitleaks`, Trivy), política IAM mínima versionada, SG/NP cerradas, rotación de lo expuesto, `.gitignore` verificado |

---

## 4. Seguridad — gate obligatorio (antes de cualquier push/apply)

- [ ] `.gitignore` cubre: `secret.yaml`, `.env*` (salvo `.env.example`),
      `*.tfstate*`, `.terraform/`, `.DS_Store`, claves `*.pem`/`*.key`.
- [ ] Verificado con `git check-ignore` y escaneo (`gitleaks`) limpio
      (allowlist solo para ejemplos dummy documentados).
- [ ] Usuario/proceso de CI con permisos mínimos (lectura + lock si hace
      `plan`; escritura solo en su ámbito). Nunca el admin personal.
- [ ] Red cerrada por defecto: SG/NP deny-by-default; SSH solo desde la
      IP del operador (`/32`); web pública solo en 80/443.
- [ ] Secretos por gestor de secretos / variables de entorno en terminal;
      **jamás pegados en chat, ticket o commit**. Si algo se imprime:
      rotarlo en el acto y documentarlo.
- [ ] Scripts destructivos con guarda: comprobar contexto/entorno y
      pedir confirmación escrita (patrón `cleanup.sh` de este repo).

## 5. Costes — gate obligatorio

- Estimar antes de crear (“¿cuánto cuesta/mes si lo dejo encendido?”).
- Etiquetar cada recurso (`Project`/`Owner`) para imputar y encontrar.
- `t3.micro` de práctica: minutos si destruyes en la sesión; ~$7–8/mes si olvidas.
- El bucket de state cuesta céntimos (KBs de estado); todo lo demás debe
  estar destruido o apagado con criterio explícito.
- Al cerrar: verificar con la API (`describe-instances` = 0 vivas), no fiarse.

## 6. Despliegue seguro y rollback

| Herramienta | Desplegar | Revertir |
|---|---|---|
| Kubernetes | `kubectl apply -k overlays/<env>` + `rollout status` | `kubectl rollout undo` + verificar salud |
| Terraform | `plan` revisado → `apply` → `plan` debe dar *No changes* | Corregir en código y re-aplicar; el versionado del state en S3 permite recuperar |
| Docker/Compose | `pull` de la imagen pineada → `up -d` → healthcheck | Volver al tag anterior (`:sha-…`) y `up -d` |
| Ansible | Playbook con `--check` previo | Idempotencia: corregir el playbook y re-ejecutar |

Regla de oro: **si el rollback no está ensayado, el despliegue no está listo.**

## 7. Observabilidad mínima por servicio

1. **Salud:** probe HTTP/K8s o `/metrics` (nginx estático → blackbox).
2. **Métrica clave** en Prometheus/Datadog/CloudWatch + dashboard por código.
3. **Alerta** con `for:` anti-flapping y severidad; probada disparándola.
4. **Logs** agregados y consultables (Loki/CloudWatch), con retención.
5. **Runbook de 5 líneas** en el README: síntoma → comando → arreglo.

## 8. Respuesta rápida a incidentes (orden fijo)

1. **Alcance:** ¿qué falla, desde cuándo, a quién afecta? (mira el reloj y los logs)
2. **DNS** → resuelve el resolvedor del sistema; `dig` ignora `/etc/hosts`.
3. **Conectividad** → ruta/gateway; ¿timeout (firewall) o refused (nada escucha)?
4. **Servicio** → está arriba, sano, sin errores nuevos en logs.
5. **Dependencias** → BD, registro, DNS, certs, cuota/coste.
6. **Mitigar primero** (rollback o feature-flag), diagnosticar después.
7. **Documentar** causa raíz y cambio en el README/runbook del servicio.

## 9. Definition of Done (checklist de cierre)

- [ ] Criterio de éxito de la §1 verificado **ejecutando** (salida real).
- [ ] Prueba negativa hecha (lo que debe fallar, falla).
- [ ] `git status` limpio tras commit; nada secreto en el diff.
- [ ] CI en verde en el pipeline que corresponda.
- [ ] Rollback probado o, al menos, procedimiento escrito y creíble.
- [ ] Coste final explícito: qué queda encendido y cuánto cuesta; resto destruido.
- [ ] README/runbook actualizado con lo aprendido y los incidentes.
- [ ] Sin secretos en chat/ticket/historial; temporales rotados/borrados.

## 10. Frases de control (qué decirme y qué obtienes)

| Di esto | Obtendrás |
|---|---|
| “Primero solo lectura, no cambies nada” | Auditoría sin tocar tu sistema/cuenta |
| “Haz plan, no apply” | Propuesta + coste + riesgos, sin ejecutar |
| “Muéstrame el diff antes del commit” | Revisión línea a línea del cambio |
| “Verifica coste 0 / que no queda nada encendido” | Comprobación por API y limpieza |
| “Si falla, vuelve atrás” | Rollback ejecutado y verificado |
| “No imprimas secretos/valores” | Salida sanitizada; material solo por disco |

## 11. Errores que hay que evitar siempre

- `git add .` a ciegas, `git add -f` para forzar secretos/state.
- Aplicar en producción sin plan revisado ni aprobación.
- Imágenes `:latest` en entornos reales; versiones sin pinear en CI/IaC.
- SSH o puertos de administración abiertos a `0.0.0.0/0`.
- Diagnosticar por intuición sin leer el log/estado real primero.
- Dejar instancias encendidas “por si acaso” (el coste silencioso).
- Afirmar “funciona” sin haberlo visto responder (HTTP 200, `changed=0`, `kubectl top`…).
