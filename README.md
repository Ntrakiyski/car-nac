# Car NAC — Peugeot 3008 facelift

Personal infotainment research and macOS preparation for NAC Wave 4. Goal: retain the original hardware and evaluate full-screen wired Apple CarPlay (feature 03).

## Start here

- [Installation runbook](docs/RUNBOOK.md)
- [Shopping and compatibility checklist](docs/HARDWARE.md)
- [Recovery and validation](docs/RECOVERY.md)

```bash
git clone https://github.com/Ntrakiyski/car-nac.git
cd car-nac
bash scripts/setup-mac.sh
```

This prepares a local workspace only. It does not connect to, root, flash or modify the vehicle.

## Status

- MacBook, data cable, USB hub and 64 GB USB drive: owned.
- ESP32-S3 DevKitC-1 N16R8: outstanding.
- Actual installed firmware, Mac backup compatibility, recovery procedure: not yet verified.

## Upstream projects

- [open-my-nac](https://github.com/ludwig-v/open-my-nac)
- [psa-nac-toolbox](https://github.com/morcibacsi/psa-nac-toolbox)
- [nac_unchained](https://github.com/Omelnyk55/nac_unchained)

Upstream projects remain separate and retain their own licenses. Do not publish proprietary firmware, vehicle identifiers, SSH keys, dumps, logs or credentials. This repository is public. Do not run changes on a moving vehicle or without a tested recovery route. No vehicle changes have been performed.
