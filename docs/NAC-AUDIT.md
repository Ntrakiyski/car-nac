# NAC baseline audit — read before feature 03

## Purpose

This audit is a read-only inventory to run **after Open My NAC has established its root shell and before NAC Unchained is installed**. It records the actual firmware, kernel, device-tree clues, storage, mounts, services, input devices and baseline hashes of the files feature 03 may patch.

It does not prove that the NAC can be restored. Open My NAC has already modified the root filesystem by this stage; this is not a pre-jailbreak image.

## 1. First collect factory-screen information

Before connecting the ESP32 to the vehicle, photograph these screens:

1. Settings → Options → System settings → System information → View. Capture the complete software version and any displayed hardware/system references.
2. Navigation → Map settings / map information. Capture map database version.
3. Photograph the normal home screen, CarPlay screen, climate controls, reverse camera, parking views and instrument cluster as a baseline.

A firmware number beginning with 4 does **not** by itself prove native Wave 4 hardware. Community technical guidance notes that Wave 3 hardware can run Wave 4 firmware. Confirm the NAC hardware reference via PSA Diagbox / a trusted PSA diagnostic tool or the unit label/part number. Do not remove the head unit just for this unless a qualified technician does it.

NAC Unchained's current README says Wave 4 HW19/HW21 and says its features are tested only on Peugeot 3008 (P84). Our 3008 P84E vehicle description is promising but does not independently prove the NAC hardware revision.

## 2. Run the read-only inventory after Open My NAC

The script is designed for BusyBox/Linux shell on the NAC. It reads system files and hashes; it does not remount filesystems, install software, alter settings or write a report to the NAC.

From the Mac project directory, after connecting the Mac to the isolated `OPEN-MY-NAC` Wi-Fi and obtaining the NAC IP shown by the Open My NAC status page:

```bash
cd ~/Projects/car-nac
OUT="logs/nac-baseline-$(date +%Y%m%d-%H%M%S).txt"
ssh -T -p 22 "root@NAC_IP" 'sh -s' < scripts/nac-readonly-audit.sh > "$OUT"
```

Replace `NAC_IP` with the actual address. Keep the laptop on the ESP32's isolated network only. Accept the SSH host key only when you have verified that the address belongs to your own NAC. The first connection may prompt to trust the host key.

If using the browser terminal at `http://192.168.4.1`, copy the contents of `scripts/nac-readonly-audit.sh` into the terminal instead. Do not paste it into the Mac terminal as a local script; it must execute on the NAC.

Keep the report private. Before sharing it, redact any VIN, serial number, MAC address, IP address, phone number, or other identifier if present. Do not upload it to the public GitHub repository.

## 3. What feature 03 actually targets

The current NAC Unchained feature-03 `check-clean.sh` identifies these principal factory files as its patch/restore scope:

- `/usr/bin/conn_AndroidAutoProjection.out` — Android Auto projection executable.
- `/usr/lib/ovip/AAuto/libAAutoHMILib.so.1.0.0` — Android Auto HMI library.
- `/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0` — CarPlay connection library.
- `/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0` — CarPlay HMI library.
- `/usr/share/ovip/ScreenManager/ScreenAreas.ini` — screen-area geometry.
- Four status-bar QML files: `LWHDScreenUILogicZ5.qml`, `RWHDScreenUILogicZ5.qml`, `LWHDScreenUILogicZ5_DS.qml`, `RWHDScreenUILogicZ5_DS.qml`.
- Three additional projection UI QML files: Android Auto `INTERNET_0033SkinLogic.qml`, and CarPlay `INTERNET_0008SkinLogic.qml` and `INTERNET_6003SkinLogic.qml`.

The exact paths are under the NAC's `/mnt/mmc_ovip/media/datastore/ui/HMIApplications/` tree. The audit script records their presence and hashes. The installer uses firmware marker-file hashes and feature-specific checks; do not bypass its checks or manually edit these files.

Feature 03 also installs its own watcher/config/library and the shared NAC Unchained framework under `/opt/nac-unchained` and systemd. The feature-03 uninstaller is designed to reverse its own changes and the read-only `check-clean.sh` checks for remaining traces. It is not a full NAC restore.

## 4. What feature 03 does not intentionally target

Feature 03 does not list the engine ECU, gearbox ECU, ABS/ESP, airbag ECU, immobilizer, steering, BSI, or the instrument-cluster ECU among its patch targets. It is an infotainment modification, not a powertrain remap or CAN telecoding operation.

It also does not directly patch the rear-camera executable in the feature-03 file list. However, the screen-area and status-bar UI are shared display components. Therefore the following may be temporarily unavailable during a NAC reboot, or need post-change testing:

- Centre touchscreen, CarPlay, radio/audio, navigation and phone interface.
- Climate information/side-panel visibility while projection is fullscreen.
- Rear camera and parking overlays shown on the centre display.
- Any menu or vehicle setting presented through the NAC screen.

The HVAC, engine, transmission, ABS, airbags and instrument cluster are separate vehicle systems, but do not interpret this as a guarantee that every vehicle function is unaffected. Never test while driving; if the centre display or camera view is unavailable, do not rely on it.

## 5. Firmware confidence as of 2027-01-01

Reviewed NAC Unchained main branch commit: `f8e8cee516f5974a66d054b79fc613ba801788fd7309fcb96d73c8477f2f20fd` (v2.2 README; feature 03 installer v3.19).

- README requirements: NAC Wave 4 HW19/HW21; tested only on Peugeot 3008 (P84).
- The current `_framework/fw-detect.sh` marks `44.07.33.32` as **tested**.
- It marks `44.07.05.22`, `44.06.44.22` and `44.02.16.52` as **untested**.
- The README includes an owner report that features 02, 03 and 05–09 from older v1.5 ran on a Peugeot 2008 with 44.06.44.22. That is not equivalent to current v2.2 testing on our exact 3008 hardware.

If our actual firmware is not 44.07.33.32, stop before feature 03 and obtain explicit maintainer confirmation / matching live-vehicle evidence. The installer recognizing a version and asking for confirmation is not proof that the feature is field-tested on that exact vehicle.

## 6. Do not touch

- Do not modify the NAC bootloader, kernel, partition table, raw NAND/eMMC or firmware update packages manually.
- Do not change CAN/BSI/engine/gearbox/ABS/airbag/immobilizer coding.
- Do not install features 02, 04, 05, 06, 07, 08, 09 or 10 in this first experiment.
- Do not combine feature 03 with another author's fullscreen patches.
- Do not put passwordless root SSH on your home/office/public network. The Open My NAC README states it enables root SSH on port 22 without a password by default. Keep access isolated and secure it before connecting the NAC to any other network.

## Sources

- https://github.com/ludwig-v/open-my-nac
- https://github.com/Omelnyk55/nac_unchained/tree/main/03_True_Fullscreen
- https://github.com/Omelnyk55/nac_unchained/blob/main/03_True_Fullscreen/check-clean.sh
- https://github.com/Omelnyk55/nac_unchained/blob/main/_framework/fw-detect.sh
- https://www.mittns.de/thread/12-fragen-und-antworten-zu-firmware-karten-updates/
- https://www.forum-peugeot.com/Forum/threads/open-my-nac-rootez-votre-nac-avec-un-esp32-s3-à-10€.141655/

This audit plan is based on current repository documentation and selected source files. It has not been run on the vehicle.
