# Shopping and compatibility

| Item | Status |
|---|---|
| MacBook | Owned |
| USB data cable | Owned; verify data capability |
| USB hub | Owned |
| 64 GB USB drive | Owned |
| ESP32-S3 DevKitC-1 N16R8 | Purchased / received |
| Protective case | Optional |

Choose 16 MB flash, 8 MB PSRAM, native USB/OTG and BOOT/RESET buttons. A board with separate native USB and UART ports is convenient. No replacement display, soldering or Raspberry Pi is needed.

Use the front console's factory CarPlay USB data socket rather than rear charging sockets.

The 64 GB drive is for private backup storage; check actual available space and filesystem. FAT32 cannot hold individual files larger than 4 GiB. If backing up to the Mac or its attached drive, choose a filesystem that supports large files. Do not format a drive containing data. Direct-to-NAC USB backup has different compatibility requirements; review upstream documentation before using it.

# Compatibility gate

- Vehicle: Peugeot 3008 II facelift, P84 family, factory wired CarPlay.
- NAC Unchained feature 03 lists firmware 44.07.33.32 and 44.06.44.22.
- The installed firmware must be checked on the screen, not inferred from an available update.
- Wave 2 is explicitly unsupported by NAC Unchained. No downgrade or cross-flash.
- Important distinction from the current upstream `_framework/fw-detect.sh`: 44.07.33.32 is labelled **tested**; 44.06.44.22 is labelled **untested**, even though feature 03 lists it in `about.txt`. Do not treat those as equal confidence. If the car runs 44.06.44.22, pause and seek explicit maintainer confirmation or live-vehicle test evidence before installing feature 03.
- Open My NAC is a separate first-stage root/SSH modification and has its own risks regardless of NAC Unchained compatibility.
