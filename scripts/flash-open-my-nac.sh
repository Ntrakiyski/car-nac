#!/usr/bin/env bash
# Flash the upstream Open My NAC prebuilt image to an ESP32-S3 N16R8.
# This writes the ESP32 only; it does not connect to or modify the vehicle.
set -euo pipefail
umask 077
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
UPSTREAM="$ROOT/workspace/open-my-nac"
PY="$ROOT/.venv/bin/python"
EXPECTED_COMMIT="7ada413c2b77047533d8cb4aa3bba4805a468540"

if [ "$#" -ne 1 ]; then
  echo "Usage: bash scripts/flash-open-my-nac.sh /dev/cu.usbmodemXXXX" >&2
  exit 2
fi
PORT="$1"
case "$PORT" in
  /dev/cu.*) ;;
  *) echo "Pass the macOS /dev/cu.* device path, not a COM port." >&2; exit 2 ;;
esac
[ -e "$PORT" ] || { echo "Serial device not found: $PORT. Re-run ls /dev/cu.*" >&2; exit 1; }
[ -x "$PY" ] || { echo "Run bash scripts/setup-mac.sh first." >&2; exit 1; }
[ -d "$UPSTREAM/.git" ] || { echo "Missing workspace/open-my-nac; run setup first." >&2; exit 1; }
ACTUAL_COMMIT="$(git -C "$UPSTREAM" rev-parse HEAD)"
if [ "$ACTUAL_COMMIT" != "$EXPECTED_COMMIT" ]; then
  echo "Unexpected Open My NAC checkout: $ACTUAL_COMMIT" >&2
  echo "This script was reviewed against $EXPECTED_COMMIT." >&2
  echo "Review upstream changes and update this script before proceeding." >&2
  exit 1
fi
for f in bootloader.bin partition-table.bin ota_data_initial.bin open-my-nac.bin; do
  [ -s "$UPSTREAM/prebuilt/$f" ] || { echo "Missing prebuilt/$f" >&2; exit 1; }
done
echo "Upstream revision: $ACTUAL_COMMIT"
echo "Serial device: $PORT"
echo "Prebuilt image sizes:"
ls -lh "$UPSTREAM/prebuilt/"{bootloader.bin,partition-table.bin,ota_data_initial.bin,open-my-nac.bin}
echo
echo "Reading ESP32-S3 flash ID (this does not verify PSRAM):"
"$PY" -m esptool --chip esp32s3 -p "$PORT" flash_id
echo
echo "WARNING: the next command writes firmware to the ESP32-S3."
echo "It does not flash the Peugeot NAC. Confirm the target is your N16R8 board."
printf 'Type FLASH to continue: '
read -r answer
[ "$answer" = "FLASH" ] || { echo "Cancelled; no firmware written."; exit 1; }
"$PY" -m esptool --chip esp32s3 -p "$PORT" -b 460800 \
  --before default_reset --after watchdog_reset write_flash \
  0x0 "$UPSTREAM/prebuilt/bootloader.bin" \
  0x8000 "$UPSTREAM/prebuilt/partition-table.bin" \
  0xf000 "$UPSTREAM/prebuilt/ota_data_initial.bin" \
  0x20000 "$UPSTREAM/prebuilt/open-my-nac.bin"
echo
echo "Flash command completed. Check for four 'Hash of data verified.' confirmations."
echo "Do not connect to the vehicle yet. Re-run ls /dev/cu.* and review docs/RUNBOOK.md."
