# Shopping and compatibility

| Item | Status |
|---|---|
| MacBook | Owned |
| USB data cable | Owned; verify data capability |
| USB hub | Owned |
| 64 GB USB drive | Owned |
| ESP32-S3 DevKitC-1 N16R8 | Received; hardware checks reported by esptool |
| Protective case | Optional |

The board should be ESP32-S3-WROOM-1-N16R8: 16 MB flash, 8 MB PSRAM, native USB/OTG and BOOT/RESET buttons. A board with separate native USB and UART ports is convenient. No replacement display, soldering or Raspberry Pi is needed.

Use the front console's factory CarPlay USB data socket rather than rear charging sockets.

The 64 GB drive is for private backup storage; check actual available space and filesystem. FAT32 cannot hold individual files larger than 4 GiB. If backing up to the Mac or its attached drive, choose a filesystem that supports large files. Do not format a drive containing data. Direct-to-NAC USB backup has different compatibility requirements; review upstream documentation before using it.

# Vehicle compatibility gate

- Vehicle record: Peugeot 3008 II facelift GT 1.2 PureTech 130 EAT8, P84E, build date 2023-03-17.
- Factory wired CarPlay is present.
- The offered update recorded in the vehicle database was 44.06.44.22_NAC-r0; this is not proof that it is currently installed.
- A firmware version beginning with 4 does not prove native Wave 4 hardware: Wave 3 units can run Wave 4 firmware. Confirm the NAC hardware reference via PSA Diagbox / a trusted PSA diagnostic tool or the unit label/part number. Do not remove the head unit just for this unless a qualified technician does it.
- NAC Unchained current README states Wave 4 HW19/HW21 and says features are tested only on Peugeot 3008 (P84). Our P84E is promising but the exact NAC hardware revision must still be confirmed.
- The current NAC Unchained main branch at reviewed commit `f8e8cee516f5974a66d054b79fc613ba801788fd7309fcb96d73c8477f2f20fd` lists firmware 44.07.33.32, 44.07.05.22, 44.06.44.22 and 44.02.16.52. Its `_framework/fw-detect.sh` marks only 44.07.33.32 as tested; the other three are marked untested.
- README includes an owner report for older v1.5 features 02, 03 and 05–09 running on a Peugeot 2008 with 44.06.44.22. That is not equivalent to current v2.2 testing on our exact vehicle.

Do not install feature 03 until the actual installed firmware and hardware reference have been confirmed. If firmware is not 44.07.33.32, seek explicit maintainer confirmation / matching live-vehicle evidence before proceeding.
