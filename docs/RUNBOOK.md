# macOS runbook

## 0. Stop conditions

Only proceed on a vehicle you own or are authorized to service. Confirm the NAC Wave 4 hardware, installed firmware, stable power, a recoverable baseline, and a secure administrative access plan. Park safely; if the engine runs, work outside. Do not proceed when any of these are unknown. See [RECOVERY.md](RECOVERY.md): there is no 100% byte-for-byte rollback guarantee.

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

It checks the target port, expected upstream revision and prebuilt files, reads flash ID, and requires typing FLASH. The upstream flashing command writes four images at offsets 0x0, 0x8000, 0xf000 and 0x20000. Expect four `Hash of data verified.` confirmations. It flashes the ESP32 only, not the vehicle.

## 3. Understand the vehicle-side effect before connecting

Open My NAC is an exploit-based root-access tool, not a passive diagnostic dongle. The ESP32 enumerates as a crafted USB serial device. The upstream project says the NAC's USB-serial driver is exploited to obtain root, then the tool installs SSH/support files, adjusts firewall access and reboots the NAC. It does not claim to rewrite factory applications or the signed bootloader/kernel, but it does modify the NAC root filesystem. The NAC's USB hub thread may be wedged for the remainder of that boot; the upstream README describes one exploit attempt per NAC boot.

The ESP32 first provides its Wi-Fi network. The documented procedure then has the NAC join `OPEN-MY-NAC`; the project says this association triggers the automated install. Do not join that network unless you have deliberately decided to proceed and accept the risk.

After installation, SSH on port 22 is passwordless root by default. Do not connect this NAC/ESP network to your home, office or public network. Secure SSH and firewall access before exposing it to any other network. If you cannot confidently administer Linux SSH and firewall settings, have a qualified technician handle this stage.

## 4. Firmware compatibility and recovery

Check the installed firmware on the vehicle screen; do not infer it from an update offered by Peugeot Update.

For NAC Unchained feature 03, the current upstream `about.txt` lists 44.07.33.32 and 44.06.44.22. However, the current `_framework/fw-detect.sh` labels 44.07.33.32 **tested** and 44.06.44.22 **untested**. If the car is on 44.06.44.22, stop before feature 03 and seek explicit maintainer confirmation or live-vehicle test evidence.

There is no 100% exact-state rollback guarantee. The upstream Open My NAC README describes reverting root with an official firmware package matching the exact hardware reference. Treat this as a recovery route, not proof that every personal setting, pairing, navigation datum or vehicle configuration will be restored identically. The NAC Toolbox backup can only be made after SSH has been established; it is not a pristine pre-jailbreak backup. See [RECOVERY.md](RECOVERY.md).

## 5. Backup tooling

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

## 6. Fullscreen feature

Review upstream feature 03 installer, firmware detection, framework, payload and uninstaller together at the recorded revision. The installer writes persistent files and services. Do not mix other authors' patches. Use the upstream documented file-transfer and installation procedure only after compatibility, security, backup and recovery gates pass. The entire NAC_UNCHAINED folder, including _framework, is required. The README uses /var/temp/NAC_UNCHAINED while community posts use /var/tmp/NAC_UNCHAINED; inspect the actual filesystem and do not assume equivalence.

The upstream command below is for an already authorized, prepared NAC shell in the copied project directory, not the Mac Terminal:

```sh
sh install-all.sh 03
```

Read firmware confirmation and every line of output. Do not override detection or reboot a partially failed installation just to see what happens. Follow the author's rollback instructions and qualified recovery support. Only feature 03 is in scope initially.

## 7. Acceptance and rollback

See [RECOVERY.md](RECOVERY.md). Test while parked. The upstream feature-03 uninstaller is:

```sh
sh uninstall-all.sh 03
```

It removes the feature, not necessarily SSH or the jailbreak. Confirm whether authorized administrative access should be removed after the work. Do not blindly restore raw flash or modify bootloader/kernel.

## Sources

- https://github.com/ludwig-v/open-my-nac (reviewed commit: 7ada413c2b77047533d8cb4aa3bba4805a468540)
- https://github.com/morcibacsi/psa-nac-toolbox/blob/main/manager/README.md
- https://github.com/morcibacsi/psa-nac-toolbox/blob/main/manager/src/nac_manager/backup.py
- https://github.com/Omelnyk55/nac_unchained/blob/main/03_True_Fullscreen/about.txt
- https://github.com/Omelnyk55/nac_unchained/blob/main/03_True_Fullscreen/install.sh
- https://github.com/Omelnyk55/nac_unchained/blob/main/install-all.sh

Reviewed documentation and selected source files; no physical vehicle testing or exhaustive source audit performed.
