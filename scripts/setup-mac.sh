#!/usr/bin/env bash
# Local preparation only; no vehicle or serial-device access.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
ROOT="$PWD"
command -v git >/dev/null
command -v python3 >/dev/null
command -v ssh >/dev/null
python3 -c 'import sys; assert sys.version_info >= (3,11), "Python 3.11+ required"'
mkdir -p workspace backups logs
if [ ! -d .venv ]; then python3 -m venv .venv; fi
.venv/bin/python -m pip install esptool
# Clone only if absent; never update an already reviewed checkout silently.
clone_once() {
  local url="$1" dir="$2"
  if [ ! -d "$dir/.git" ]; then git clone "$url" "$dir"; fi
  git -C "$dir" rev-parse HEAD
}
{
  clone_once https://github.com/ludwig-v/open-my-nac.git workspace/open-my-nac
  clone_once https://github.com/morcibacsi/psa-nac-toolbox.git workspace/psa-nac-toolbox
  clone_once https://github.com/Omelnyk55/nac_unchained.git workspace/nac_unchained
} > logs/upstream-revisions.txt
.venv/bin/python -m pip freeze > logs/python-packages.txt
cat logs/upstream-revisions.txt
printf '%s\n' 'Local preparation complete. Review each upstream checkout before executing its code.'
