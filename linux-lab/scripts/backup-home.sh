#!/usr/bin/env bash
# Backup con rotacion de un directorio a un destino (lab linux-lab).
# Uso: ./backup-home.sh <origen> <destino> [dias_a_conservar=7]
# - Comprime con tar.gz y nombra con fecha/hora.
# - Borra copias mas viejas que <dias> SOLO dentro del destino.
# - Dry-run seguro: DRY_RUN=1 ./backup-home.sh ...
set -euo pipefail

SRC="${1:?Uso: $0 <origen> <destino> [dias=7]}"
DEST="${2:?Uso: $0 <origen> <destino> [dias=7]}"
KEEP_DAYS="${3:-7}"
DRY_RUN="${DRY_RUN:-0}"

[[ -d "$SRC" ]] || { echo "ERROR: origen no es directorio: $SRC" >&2; exit 1; }
mkdir -p "$DEST"

STAMP="$(date +%Y%m%d-%H%M%S)"
ARCHIVE="$DEST/backup-${STAMP}.tar.gz"

if [[ "$DRY_RUN" == "1" ]]; then
  echo "[dry-run] crearia: $ARCHIVE (desde $SRC)"
else
  tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")"
  echo "copia creada: $ARCHIVE"
fi

# Rotacion: elimina del destino solo ficheros backup-*.tar.gz antiguos.
echo "rotando copias con mas de ${KEEP_DAYS} dias en $DEST ..."
find "$DEST" -maxdepth 1 -name 'backup-*.tar.gz' -type f -mtime "+${KEEP_DAYS}" -print |
  while IFS= read -r old; do
    if [[ "$DRY_RUN" == "1" ]]; then
      echo "[dry-run] borraria: $old"
    else
      rm -f -- "$old"
      echo "borrada: $old"
    fi
  done

echo "backup-home: OK"
