#!/usr/bin/env bash
# Auditoria rapida de cuentas y privilegios (solo lectura).
# Funciona en macOS (dscl/id) y en Linux (/etc/passwd, /etc/shadow si hay permiso).
set -euo pipefail

echo "== quien soy =="
id
echo "shell: $SHELL"
echo

if [[ "$(uname)" == "Darwin" ]]; then
  echo "== usuarios humanos (macOS) =="
  dscl . -list /Users UniqueID 2>/dev/null | awk '$2 >= 500 && $2 < 600 {printf "%s uid=%s\n", $1, $2}'
  echo
  echo "== administradores locales =="
  dscl . -read /Groups/admin GroupMembership 2>/dev/null || true
  echo
  echo "== sudoers (solo nombres de fichero, sin contenido) =="
  ls -l /etc/sudoers /etc/sudoers.d 2>/dev/null | head -12
else
  echo "== usuarios con shell valida (Linux) =="
  awk -F: '$7 !~ /(nologin|false)$/ {printf "%s uid=%s shell=%s\n", $1, $3, $7}' /etc/passwd
  echo
  echo "== sudo (grupo sudo/wheel o /etc/sudoers.d) =="
  getent group sudo wheel 2>/dev/null || true
  ls -l /etc/sudoers /etc/sudoers.d 2>/dev/null | head -12
fi

echo
echo "== permisos sensibles en ~ (deberian ser 600/700) =="
for f in "$HOME/.ssh/id_ed25519" "$HOME/.ssh/id_rsa" "$HOME/.gnupg"; do
  [[ -e "$f" ]] && ls -ld "$f"
done
echo "auditoria terminada (sin cambios realizados)"
