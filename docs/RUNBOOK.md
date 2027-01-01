# macOS runbook

## 0. Stop conditions

Only proceed on a vehicle you own or are authorized to service. Confirm the NAC hardware reference, installed firmware, stable power, a recoverable baseline, and a secure administrative access plan. Park safely; if the engine runs, work outside. There is no 100% byte-for-byte rollback guarantee. See [RECOVERY.md](RECOVERY.md) and [NAC-AUDIT.md](NAC-AUDIT.md).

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

## 3. Before connecting to the car

Photograph the factory System Information screen and map version. Confirm the NAC hardware reference with PSA Diagbox / a trusted PSA diagnostic tool or the head-unit label. A firmware version beginning with 4 is not enough to distinguish native Wave 4 from Wave 3 hardware upgraded to Wave 4 firmware.

Review [NAC-AUDIT.md](NAC-AUDIT.md) and [RECOVERY.md](RECOVERY.md). Do not connect the ESP32 to the vehicle unless you accept that Open My NAC is an exploit-based root modification and exact-state rollback is not guaranteed.

## 4. Open My NAC first stage

Open My NAC uses a crafted USB serial device to exploit the NAC's USB-serial driver, obtain root, install SSH/support files, change firewall access and reboot the NAC. It does not claim to rewrite factory applications or the signed bootloader/kernel, but it does modify the NAC root filesystem. The NAC's USB hub thread may be wedged for the remainder of that boot; the upstream README describes one exploit attempt per NAC boot.

After the ESP32 creates `OPEN-MY-NAC`, the documented procedure has the NAC join that network. That association triggers the automated installation. Do not connect the Mac or the NAC to a home, office or public network while the default passwordless root SSH service is active.

The current Open My NAC README says SSH on port 22 is passwordless root by default. Keep access isolated. Before connecting the NAC to any other network, secure SSH and firewall access or have a qualified technician handle this stage.

## 5. Read-only baseline audit before NAC Unchained

Once Open My NAC reports success, and before installing any NAC Unchained feature, run the read-only inventory in [NAC-AUDIT.md](NAC-AUDIT.md):

```bash
OUT="logs/nac-baseline-$(date +%Y%m%d-%H%M%S).txt"
ssh -T -p 22 root@NAC_IP 'sh -s' < scripts/nac-readonly-audit.sh > "$OUT"
```

Replace `NAC_IP` with the IP shown by the ESP32 status page. The script runs on the NAC and reads system information, services, mounts, partitions, input devices and baseline hashes of the files feature 03 may patch. It does not intentionally write to the NAC. Keep the report private and redact identifiers before sharing.

Review the output before doing anything else. If any target file is missing, a hash is unexpected, the system is not the expected Wave 4 hardware, or firmware is not the tested build, stop.

## 6. Firmware confidence and NAC Unchained

Reviewed NAC Unchained main branch commit: `f8e8cee516f5974a66d054b79fc613ba801788fd7309fcb96d73c8477f2f20fd` (v2.2 README; feature 03 installer v3.19).

The current README states Wave 4 HW19/HW21 and says features were tested only on Peugeot 3008 (P84). The current `_framework/fw-detect.sh` marks `44.07.33.32` as tested; `44.07.05.22`, `44.06.44.22` and `44.02.16.52` are marked untested. The README has an owner report for older v1.5 features 02, 03 and 05–09 on a Peugeot 2008 with 44.06.44.22; this is not current v2.2 testing on our exact vehicle.

Do not infer compatibility from the installer's list alone. If actual firmware is not 44.07.33.32, obtain explicit maintainer confirmation or matching live-vehicle evidence before feature 03.

If the compatibility gate is passed, review the feature-03 installer, firmware detection, framework, payload and uninstaller together at the recorded revision. Copy the entire project folder, including `_framework`, to `/var/temp/NAC_UNCHAINED`. Use the upstream documented installation procedure. The install command is executed in the NAC shell, not the Mac Terminal:

```sh
sh install-all.sh 03
```

Read firmware confirmation and every line of output. Do not override detection or reboot a partially failed installation just to see what happens. Only feature 03 is in scope initially.

## 7. Acceptance and rollback

See [RECOVERY.md](RECOVERY.md). Feature 03's uninstaller is:

```sh
sh uninstall-all.sh 03
```

It removes feature 03, not necessarily Open My NAC root access or SSH. Do not assume it restores the whole NAC to its exact prior state. Do not blindly restore raw flash or modify bootloader/kernel.

## Sources

- https://github.com/ludwig-v/open-my-nac (reviewed commit: 7ada413c2b77047533d8cb4aa3bba4805a468540)
- https://github.com/morcibacsi/psa-nac-toolbox/blob/main/manager/README.md
- https://github.com/morcibacsi/psa-nac-toolbox/blob/main/manager/src/nac_manager/backup.py
- https://github.com/Omelnyk55/nac_unchained (reviewed commit: f8e8cee516f5974a66d054b79fc613ba801788fd7309fcb96d73c8477f2f20fd)
- https://github.com/Omelnyk55/nac_unchained/blob/main/03_True_Fullscreen/check-clean.sh
- https://github.com/Omelnyk55/nac_unchained/blob/main/_framework/fw-detect.sh
- https://www.mittns.de/thread/12-fragen-und-antworten-zu-firmware-karten-updates/

Reviewed documentation and selected source files; no physical vehicle testing or exhaustive source audit performed.
