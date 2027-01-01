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

## 2. Verify and flash the ESP32-S3

Connect the N16R8 board to the Mac using its port labelled USB (native USB), not COM (CH343P USB-UART). The data cable and hub must support data.

```bash
ls /dev/cu.*
```

Identify the newly appearing /dev/cu.usbmodem... port. The device name can change after reset. Check the ESP32 chip and 16 MB flash using the project venv:

```bash
source .venv/bin/activate
python -m esptool --chip esp32s3 -p /dev/cu.usbmodemXXXX flash_id
```

The flash ID command does not independently verify PSRAM; N16R8 is the 16 MB flash / 8 MB PSRAM module designation.

This runbook was checked against Open My NAC commit `7ada413c2b77047533d8cb4aa3bba4805a468540`. If the local checkout differs, first ensure it has no uncommitted changes, then:

```bash
git -C workspace/open-my-nac status --short
git -C workspace/open-my-nac fetch origin main
git -C workspace/open-my-nac checkout --detach 7ada413c2b77047533d8cb4aa3bba4805a468540
git -C workspace/open-my-nac rev-parse HEAD
```

Only checkout the reviewed revision when the working tree is clean. Flash using the guarded script:

```bash
bash scripts/flash-open-my-nac.sh /dev/cu.usbmodemXXXX
```

It checks the target port, expected upstream revision and prebuilt files, reads flash ID, and requires typing FLASH. The upstream flashing command writes four images at offsets 0x0, 0x8000, 0xf000 and 0x20000. Expect four `Hash of data verified.` confirmations. It flashes the ESP32 only, not the vehicle. Do not connect it to the car until the NAC firmware and recovery/security plan have been confirmed.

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

The upstream command below is for an already authorized, prepared NAC shell in the copied project directory, not the Mac Terminal:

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

## Security note

Open My NAC's current README says the resulting NAC exposes SSH on port 22 with no password by default. Anyone who can reach that network can obtain a root shell. Do not bridge the NAC/ESP network to your home or public network. Before connecting it to any other network, secure SSH with key-only access or an appropriate password and firewall policy, and verify that the security change works. If you cannot confidently administer Linux SSH and firewall settings, have a qualified technician handle this stage.

## Sources

- https://github.com/ludwig-v/open-my-nac (reviewed commit: 7ada413c2b77047533d8cb4aa3bba4805a468540)
- https://github.com/morcibacsi/psa-nac-toolbox/blob/main/manager/README.md
- https://github.com/morcibacsi/psa-nac-toolbox/blob/main/manager/src/nac_manager/backup.py
- https://github.com/Omelnyk55/nac_unchained/blob/main/03_True_Fullscreen/about.txt
- https://github.com/Omelnyk55/nac_unchained/blob/main/03_True_Fullscreen/install.sh
- https://github.com/Omelnyk55/nac_unchained/blob/main/install-all.sh

Reviewed documentation and selected source files; no physical vehicle testing or exhaustive source audit performed.
