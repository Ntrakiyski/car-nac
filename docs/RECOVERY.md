# Recovery and acceptance

## Before changing anything

- [ ] Photograph installed software version and normal screen behavior.
- [ ] Verify Wave 4 hardware and feature 03 firmware support.
- [ ] Establish a technician/bench recovery option, including how to recover if SSH and the screen stop working.
- [ ] Verify sufficient storage, stable power, and secure access.
- [ ] Back up firmware and validate all checksums; keep a second copy private.
- [ ] Record reviewed upstream commit IDs and retain the exact checkout.
- [ ] Confirm only feature 03 is planned.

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

Stop further changes. Record the exact error locally. If the device is still reachable and the upstream documentation supports it, use the matching feature uninstaller. Do not assume disabling a feature restores every file or that a successful backup is a tested restore method. If boot fails or safe vehicle functions are impaired, seek qualified recovery support; do not use the affected features until resolved.

## Scope of later work

09 themes, 05 speed/touch and 08 camera are candidates only after separate reviews. 02 wireless CarPlay and 06 cluster navigation have reported CarPlay lag or instability. 04 and 06 are mutually exclusive. 07 debloating disables diagnostics services. None are enabled by this repository.
