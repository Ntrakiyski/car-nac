#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
printf '%s\n' '=== macOS / Python / SSH ==='
sw_vers
uname -m
python3 --version
ssh -V
printf '%s\n' '=== Serial devices (no write) ==='
find /dev -maxdepth 1 -name 'cu.*' -print
printf '%s\n' '=== Storage ==='
df -h .
printf '%s\n' '=== Mounted external volumes ==='
ls -la /Volumes
printf '%s\n' '=== Local environment ==='
if [ -x .venv/bin/python ]; then .venv/bin/python -m esptool version; fi
