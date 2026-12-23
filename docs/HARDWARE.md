# Shopping and compatibility

| Item | Status |
|---|---|
| MacBook | Owned |
| USB data cable | Owned; verify data capability |
| USB hub | Owned |
| 64 GB USB drive | Owned |
| ESP32-S3 DevKitC-1 N16R8 | Buy one |
| Protective case | Optional |

[Amazon Germany: ESP32-S3 DevKitC-1 N16R8](https://www.amazon.de/s?k=ESP32-S3+DevKitC-1+N16R8)

Choose 16 MB flash, 8 MB PSRAM, native USB/OTG and BOOT/RESET buttons. A board with separate native USB and UART ports is convenient. Budget estimate EUR 8–15; listing/stock/delivery not verified. Do not buy a regular ESP32, C3, C6 or 8 MB board for the prebuilt firmware. No replacement display, soldering or Raspberry Pi needed.

Use the front console's factory CarPlay USB data socket rather than rear charging sockets.

The 64 GB drive is for private backup storage; check actual available space and filesystem. FAT32 cannot hold individual files larger than 4 GiB. If backing up to the Mac or its attached drive, choose a filesystem that supports large files. Do not format a drive containing data. Direct-to-NAC USB backup has different compatibility requirements; review upstream documentation before using it.

# Compatibility gate

- Vehicle: Peugeot 3008 II facelift, P84 family, factory wired CarPlay.
- NAC Unchained feature 03 lists firmware 44.07.33.32 and 44.06.44.22.
- The installed firmware must be checked on the screen, not inferred from an available update.
- Wave 2 is explicitly unsupported by NAC Unchained. No downgrade or cross-flash.
- Firmware 44.07.33.32 has documented vehicle testing; 44.06.44.22 is listed by the installer, not equivalent proof of testing on every hardware revision.
