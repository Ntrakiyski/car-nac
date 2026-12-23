# macOS runbook

## 0. Stop conditions

Only proceed on a vehicle you own or are authorized to service. Confirm the NAC Wave 4 hardware, installed firmware (44.07.33.32 or 44.06.44.22 for feature 03), stable power, a recoverable baseline, and a secure administrative access plan. Park safely; if the engine runs, work outside. Do not proceed when any of these are unknown.

## 1. Prepare at home

Install Python 3.11+ from python.org if needed. Install Apple command line tools if git is unavailable.

```bash
git --version
python3 --version
bash scripts/setup-mac.sh
bash scripts/preflight-mac.sh
```

The setup keeps the three upstream repos in workspace/ and records their commit IDs. Inspect logs/upstream-revisions.txt and review the checked-out sources. No automatic updates.

## 2. Board verification

Connect the N16R8 using the data cable and hub, identify the native USB port, and compare the serial-device list before and after.

```bash
ls /dev/cu.*
source .venv/bin/activate
python -m esptool version
```

The board must have 16 MB flash. Consult the manufacturer's port labeling; do not confuse native USB and UART. Refer to the checked-out [Open My NAC README](https://github.com/ludwig-v/open-my-nac#readme) for board firmware requirements and programming documentation. This project does not package or automate the third-party jailbreak or its payload.

## 3. Vehicle and access

On the Peugeot display open Settings > Options > System settings > System information. Record the actual software version locally, alongside the display and hardware revision if available. Use a qualified technician or the upstream project's documented procedure for authorized access. Open My NAC alters the original Linux system and can leave passwordless root SSH; do not expose it to untrusted Wi-Fi. Secure the service before using network tools. Verify recovery options first: an image backup after administrative access is not a pristine pre-jailbreak backup.

## 4. Backup tooling

The upstream manager is officially Windows-hosted. Its Python backup CLI is a candidate for macOS, not a verified supported platform. Review its dependency/build hook before installing.

```bash
source .venv/bin/activate
python -m pip install -e workspace/psa-nac-toolbox/manager
python -m nac_manager.backup --help
```

If installation or the CLI fails, use a Windows machine/VM and the documented manager. After secure authorized SSH is available, substitute the actual local host:

```bash
bash scripts/backup-nac.sh NAC_HOST list
bash scripts/backup-nac.sh NAC_HOST all
```

Optionally choose an output directory on a mounted external drive with sufficient free space:

```bash
bash scripts/backup-nac.sh NAC_HOST all "/Volumes/YOUR_DRIVE/nac-backup"
```

No formatting is performed. The full backup may require tens of GB; inspect the list before choosing all. Preserve manifest.json, info.txt and SHA256SUMS. Repeat verification with:

```bash
bash scripts/verify-backup.sh "/path/to/backup"
```

Keep copies offline; do not commit them. A successful hash does not guarantee a consistent or restorable live-system snapshot.

## 5. Fullscreen feature

Review upstream feature 03 installer, firmware detection, framework, payload and uninstaller together at the recorded revision. The installer writes persistent files and services. Do not mix other authors' patches. Use the upstream documented file-transfer and installation procedure only after compatibility, security, backup and recovery gates pass. The entire NAC_UNCHAINED folder, including _framework, is required. The README uses /var/temp/NAC_UNCHAINED while community posts use /var/tmp/NAC_UNCHAINED; inspect the actual filesystem and do not assume equivalence.

The upstream commands below are for an already authorized, prepared NAC shell in the copied project directory, not the Mac Terminal:

```sh
sh install-all.sh 03
```

Read firmware confirmation and every line of output. Do not override detection or reboot a partially failed installation just to see what happens. Follow the author's rollback instructions and qualified recovery support. Only feature 03 is in scope initially.

## 6. Acceptance and rollback

See [RECOVERY.md](RECOVERY.md). Test while parked. The upstream uninstaller for feature 03 is:

```sh
sh uninstall-all.sh 03
```

It removes the feature, not necessarily SSH or the jailbreak. Confirm whether authorized administrative access should be removed after the work. Do not blindly restore raw flash or modify bootloader/kernel.

## Sources

- https://github.com/ludwig-v/open-my-nac
- https://github.com/morcibacsi/psa-nac-toolbox/blob/main/manager/README.md
- https://github.com/morcibacsi/psa-nac-toolbox/blob/main/manager/src/nac_manager/backup.py
- https://github.com/Omelnyk55/nac_unchained/blob/main/03_True_Fullscreen/about.txt
- https://github.com/Omelnyk55/nac_unchained/blob/main/03_True_Fullscreen/install.sh
- https://github.com/Omelnyk55/nac_unchained/blob/main/install-all.sh

Reviewed documentation and selected source files; no physical vehicle testing or exhaustive source audit performed.
