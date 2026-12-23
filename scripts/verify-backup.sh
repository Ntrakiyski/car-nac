#!/usr/bin/env bash
set -euo pipefail
[ "$#" -eq 1 ] || { echo "Usage: bash scripts/verify-backup.sh BACKUP_DIRECTORY" >&2; exit 2; }
cd "$1"
test -s manifest.json
test -s SHA256SUMS
test -s info.txt
shasum -a 256 -c SHA256SUMS
echo "Checksum verification complete. This does not establish that the image can be restored."
