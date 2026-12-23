#!/usr/bin/env bash
# Use only after owner-authorized, secured SSH and reviewed toolbox setup.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
ROOT="$PWD"
if [ "$#" -lt 2 ]; then
  echo "Usage: bash scripts/backup-nac.sh HOST list | all [OUTPUT_DIRECTORY]" >&2
  exit 2
fi
HOST="$1"; MODE="$2"
case "$HOST" in ""|-*|*[!a-zA-Z0-9.:-]*) echo "Invalid host" >&2; exit 2;; esac
PY="$ROOT/.venv/bin/python"
[ -x "$PY" ] || { echo "Run setup first" >&2; exit 1; }
"$PY" -m nac_manager.backup --help >/dev/null
case "$MODE" in
  list) "$PY" -m nac_manager.backup --host "$HOST" --port 22 --list ;;
  all)
    OUT="$ROOT/backups/nac-$(date +%Y%m%d-%H%M%S)"
    if [ "$#" -ge 3 ]; then OUT="$3"; fi
    mkdir -p "$OUT"
    df -h "$OUT"
    echo "Full image backup may be tens of GB. Confirm partition sizes, stable power, storage and recovery plan."
    printf 'Type BACKUP to proceed: '
    read -r answer
    [ "$answer" = BACKUP ] || exit 1
    "$PY" -m nac_manager.backup --host "$HOST" --port 22 --all --out "$OUT"
    bash "$ROOT/scripts/verify-backup.sh" "$OUT"
    ;;
  *) echo "Use list or all" >&2; exit 2;;
esac
