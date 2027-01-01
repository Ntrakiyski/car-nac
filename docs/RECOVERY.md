# Recovery, reversibility and acceptance

## Important: no 100% rollback guarantee

This project changes the original NAC software. Do not proceed if your requirement is a guaranteed byte-for-byte return to the exact current state.

There are two distinct modification stages:

1. **Open My NAC:** the ESP32-S3 presents a crafted USB device to the NAC. The upstream project describes exploiting the NAC's USB-serial driver, obtaining root, opening firewall access and installing SSH/support files. It reboots the head unit. The upstream README says it does not rewrite factory applications or the signed bootloader/kernel, but it does change the NAC root filesystem and leaves passwordless root SSH on port 22 by default. This is not a read-only operation.
2. **NAC Unchained feature 03:** a separate patch to the NAC's CarPlay/Android Auto components and side-panel UI. Its uninstaller is designed to reverse the feature's own modifications, keeping emergency copies under `/opt/nac-unchained/backup/03-fullscreen`. The uninstaller can report partial failure; follow its output and do not assume one command always restores everything.

The Open My NAC README describes reverting root by installing an official firmware package matching the exact hardware reference. That is a vendor-firmware recovery route, not a guaranteed byte-for-byte restoration of the previous state. It may not preserve every user setting, pairing, navigation data, telecoding/configuration or third-party modification. The project does not provide a tested full-image restore guarantee for every failure mode.

## Before changing anything

- [ ] Photograph the installed software version and normal screen behavior.
- [ ] Verify the NAC generation/hardware reference and actual firmware from the screen.
- [ ] If firmware is 44.06.44.22, note that the current NAC Unchained detector labels it **untested**; obtain maintainer confirmation before feature 03.
- [ ] Establish a qualified technician / bench recovery option, including how to recover if SSH and the screen stop working.
- [ ] Understand that the NAC Toolbox backup is available only after SSH access is established; therefore it is not a pristine pre-jailbreak backup and cannot protect against the first-stage exploit.
- [ ] Verify sufficient storage, stable power, and secure access.
- [ ] Back up firmware after SSH is established and validate all checksums; keep a second copy private. A checksum proves transfer integrity, not restorability.
- [ ] Record reviewed upstream commit IDs and retain the exact checkout.
- [ ] Confirm only feature 03 is planned.

## Stop / do not proceed if

- You need guaranteed exact restoration.
- The actual firmware is unknown or not recognised by the relevant installer.
- There is no practical recovery route for a non-booting NAC.
- You cannot secure the passwordless root SSH service.
- Power is unstable, or the vehicle is not safely parked.

## Acceptance test (vehicle parked)

- [ ] Factory boot and normal menus
- [ ] Wired iPhone connection; CarPlay full width
- [ ] Touch response and audio; Siri, microphone and phone calls
- [ ] Climate controls, factory vehicle settings
- [ ] Parking sensors and reversing camera (test with safe surroundings)
- [ ] Factory navigation and instrument cluster
- [ ] Steering wheel controls
- [ ] Repeat normal start/ignition cycle
- [ ] Review and close unnecessary administrative network access

## If anything fails

Stop further changes. Record the exact error locally. If the device is still reachable and the upstream documentation supports it, use the matching feature uninstaller. NAC Unchained's feature-03 uninstaller reverses only feature 03; it does not remove Open My NAC's root access or SSH. Do not assume disabling a feature restores every file or that a successful backup is a tested restore method. If boot fails or safe vehicle functions are impaired, seek qualified recovery support; do not use the affected features until resolved.

## Scope of later work

09 themes, 05 speed/touch and 08 camera are candidates only after separate reviews. 02 wireless CarPlay and 06 cluster navigation have reported CarPlay lag or instability. 04 and 06 are mutually exclusive. 07 debloating disables diagnostics services. None are enabled by this repository.
