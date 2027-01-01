# Fullscreen wired Apple CarPlay — successful installation runbook

**Observed success: 2027-01-01.** Peugeot 3008 GT facelift, 1.2 PureTech 130 EAT8, 10-inch 1920 × 720 factory display, firmware 44.06.44.22_NAC-r0. NAC Unchained feature 03 v3.18, commit `091eea6`. ESP32-S3 DevKitC-1 N16R8 with Open My NAC v1.6.0.

Result: wired CarPlay visibly fills the display, without the factory side panels, after removing the ESP32 and allowing the vehicle to sleep. Original visible area 1280 × 720; configured new area 1920 × 720 (+50%). Actual pixel dimensions were reported by the installer, not independently measured from the photograph.

This is a record of one owner-authorized installation, not universal compatibility certification. Physical NAC hardware revision remains unconfirmed. Full recovery image and tested disaster recovery are unavailable. Work parked with stable power. Do not publish factory binaries, dumps, credentials or identifying device data.

## Prerequisites

### Hardware

- MacBook or another laptop with a terminal, Wi-Fi and a USB port.
- ESP32-S3 DevKitC-1, **N16R8 (16 MB flash / 8 MB PSRAM)**. The successful session used this board and Open My NAC v1.6.0. Do not assume another ESP32 model is compatible.
- USB-C **data** cable for connecting/programming the ESP32 from the laptop. Charge-only cables are unsuitable. Use the board port specified by its Open My NAC build instructions; do not guess between ports labelled COM and USB.
- Suitable USB cable/adapter to connect the ESP32 to the vehicle's USB port, as specified by the board and Open My NAC instructions.
- iPhone that supports wired CarPlay and a known-good USB **data** cable for the vehicle's normal CarPlay port.
- Optional but strongly recommended: a compatible 64 GB USB flash drive for a complete eMMC image. The NAC eMMC is approximately 31 GB; allow room for the image and filesystem overhead. The successful session did **not** obtain a full image.
- Optional: a suitable vehicle battery support unit for extended stationary work, used according to its manufacturer. Do not rely on an unstable or nearly discharged vehicle battery.

### Software and access

- macOS Terminal (or equivalent shell), Git, Python 3, OpenSSH client, `tar`, `shasum` and standard command-line utilities.
- Access to the owner's GitHub repositories and the upstream Open My NAC project.
- Wi-Fi on the laptop to join the ESP32 maintenance access point.
- A private local backup directory outside the public Git repository. Keep original NAC binaries, filesystem inventories and device identifiers private; do not commit them to a public repository.
- Stable vehicle power, a safely parked vehicle, the vehicle key, and enough time to complete a full sleep cycle and testing.

Internet access is needed beforehand to obtain the repositories and release files. The actual in-car installation can use the prepared local archive; it does not require downloading packages from the internet while connected to the NAC.

## Setup

1. Install/verify the local command-line prerequisites on the laptop. No Ghidra, Homebrew packages or compiler is required for the documented installation procedure.
2. Create the local workspace and private backup folder. Reuse existing clones/worktrees rather than cloning over them.

```bash
mkdir -p ~/desktop/playground
cd ~/desktop/playground
if [ ! -d car-nac/.git ]; then
  git clone https://github.com/Ntrakiyski/car-nac.git
fi
mkdir -p Nac-private
chmod 700 Nac-private
mkdir -p car-nac/workspace
cd car-nac/workspace
if [ ! -d nac_unchained/.git ]; then
  git clone https://github.com/Omelnyk55/nac_unchained.git
fi
cd nac_unchained
if [ ! -d ../nac-fullscreen-v318/.git ]; then
  git worktree add --detach ../nac-fullscreen-v318 091eea6
fi
cd ../nac-fullscreen-v318
git rev-parse --short HEAD
cat 03_True_Fullscreen/payload/config
tar -czf /tmp/nac-fullscreen-v318.tar.gz 03_True_Fullscreen _framework
shasum -a 256 /tmp/nac-fullscreen-v318.tar.gz
```

3. Keep the generated archive and private backups on the laptop. Do not put the archive, binary backups or NAC inventory into the public Git repository. Record the archive SHA-256 so the copy transferred to the NAC can be checked byte-for-byte.

## Category 1 — Before plugging the ESP32 into the vehicle

1. Confirm normal wired CarPlay works with the intended iPhone and data cable. Record firmware and display configuration.
2. Prepare the ESP32 using the upstream [Open My NAC documentation](https://github.com/ludwig-v/open-my-nac), using the correct board and release. The successful session used v1.6.0. Use only on equipment you own or are authorized to service. Initial flashing commands were not captured in this runbook; follow the release-specific upstream instructions rather than guessing flash offsets.
3. Confirm the local v3.18 worktree and archive from the Setup section are ready. Verify the pinned commit is `091eea6` and the configuration matches the values below.

4. Verify configuration: AA_CFG=1, AA_LOW_RES=0, PATCH_AAP=1, PATCH_HMI=1, SIDEBARS=1, CARPLAY_FULLSCREEN=1, CARPLAY_LOW_RES=0, CARPLAY_WIDTH=1920, CARPLAY_BWB_OFF=0. Android Auto dependencies are intentionally included because this version requires them for the side panels. Do not substitute the newer opaque packed installer.

## Category 2 — While the ESP32 is plugged in

1. Park safely, maintain stable power, disconnect the iPhone, and connect the prepared ESP32 native USB port to the vehicle. Follow upstream Open My NAC instructions for authorized maintenance access. Join its maintenance network on the Mac and wait until the interface is idle. The successful session used NAC address 192.168.4.3.
2. Verify existing maintenance access and inventory.

```bash
ssh root@192.168.4.3 'id; uptime; cat /proc/device-tree/model; echo; fbset'
```

3. Back up the original files before any fullscreen writes. A full verified recovery image is preferable; the actual session stopped the slow full-image transfer and retained a verified targeted backup instead. Do not treat the partial image as recoverable. The following targeted backup procedure reconstructs the original backup approach; it must run before patching, never overwrite a known-good baseline.

```bash
cd ~/desktop/playground/car-nac
python3 - <<'PY'
import hashlib, pathlib, subprocess
base = pathlib.Path('../Nac-private/fullscreen-rollback')
base.mkdir(parents=True, exist_ok=False)
paths = [
 '/usr/bin/conn_AndroidAutoProjection.out',
 '/usr/lib/ovip/AAuto/libAAutoHMILib.so.1.0.0',
 '/usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0',
 '/usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0',
 '/usr/share/ovip/ScreenManager/ScreenAreas.ini',
]
prefix = '/mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar/'
paths += [prefix+n+'.qml' for n in ('LWHDScreenUILogicZ5','RWHDScreenUILogicZ5','LWHDScreenUILogicZ5_DS','RWHDScreenUILogicZ5_DS')]
manifest = []
for p in paths:
    data = subprocess.check_output(['ssh','root@192.168.4.3','cat '+p])
    expected = subprocess.check_output(['ssh','root@192.168.4.3','sha256sum '+p]).decode().split()[0]
    assert hashlib.sha256(data).hexdigest() == expected, p
    dst = base / p.lstrip('/')
    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_bytes(data)
    manifest.append(expected+'  '+p.lstrip('/'))
(base/'SHA256SUMS.txt').write_text('\n'.join(manifest)+'\n')
PY
```

This backup does not capture all filesystem metadata or pre-root state. The original session independently verified firmware marker hashes and six binary signature windows before proceeding. The upstream installer also checks firmware and patch signatures; abort on unexpected firmware or signatures.

4. Verify systemd communication and perform a normal reboot before installing.

```bash
ssh root@192.168.4.3 '
export DBUS_SYSTEM_BUS_ADDRESS=unix:path=/run/dbus/system_bus_socket
systemctl list-units --type=service --no-pager | head -20
'
ssh root@192.168.4.3 '
export DBUS_SYSTEM_BUS_ADDRESS=unix:path=/run/dbus/system_bus_socket
sync
reboot
'
```

Wait for the interface to return and maintenance activity to finish.

```bash
ssh -o ConnectTimeout=5 root@192.168.4.3 'id; uptime'
```

The explicit D-Bus address fixed the observed reboot failure. Do not force reboot. SSH reconnection was observed, but ESP32 auto-install can obscure whether SSH independently persists.

5. Transfer and verify the pinned archive after reboot.

```bash
ssh -T root@192.168.4.3 'cat > /tmp/nac-fullscreen-v318.tar.gz' < /tmp/nac-fullscreen-v318.tar.gz
shasum -a 256 /tmp/nac-fullscreen-v318.tar.gz
ssh root@192.168.4.3 'sha256sum /tmp/nac-fullscreen-v318.tar.gz'
```

Compare hashes; stop if different.

```bash
ssh root@192.168.4.3 '
mkdir -p /tmp/nac-fullscreen-v318 &&
tar -xzf /tmp/nac-fullscreen-v318.tar.gz -C /tmp/nac-fullscreen-v318
'
```

6. Install only feature 03, with explicit reboot separation.

```bash
ssh -t root@192.168.4.3 '
export DBUS_SYSTEM_BUS_ADDRESS=unix:path=/run/dbus/system_bus_socket
cd /tmp/nac-fullscreen-v318 &&
sh 03_True_Fullscreen/install.sh --no-reboot
'
```

The installer recognizes 44.06.44.22 but labels it not live-tested in this release. Confirm only after verifying the exact firmware, backups and accepting recovery risk. The observed installation reported all four CarPlay locations patched, four side panels modified, both Android Auto binaries patched, watcher active and factory video decoder unchanged. Stop on any error; do not blindly reboot a partial installation.

7. Restart and verify persistence.

```bash
ssh root@192.168.4.3 '
export DBUS_SYSTEM_BUS_ADDRESS=unix:path=/run/dbus/system_bus_socket
sync
reboot
'
ssh -o ConnectTimeout=5 root@192.168.4.3 'id; uptime'
ssh root@192.168.4.3 '
export DBUS_SYSTEM_BUS_ADDRESS=unix:path=/run/dbus/system_bus_socket
sh /opt/nac-unchained/features/03-fullscreen/feature-apply.sh --status
'
```

Wait between reboot and reconnection. Expected: four CarPlay locations patched, frame 1920x720, picture 1920 px, four side panels modified, watcher active. Projection state 0 before phone connection is not an error.

8. If rollback is necessary, retransfer the archive as in step 5 if /tmp was cleared, then use the pinned uninstaller.

```bash
ssh -t root@192.168.4.3 '
export DBUS_SYSTEM_BUS_ADDRESS=unix:path=/run/dbus/system_bus_socket
cd /tmp/nac-fullscreen-v318 &&
sh 03_True_Fullscreen/uninstall.sh --no-reboot &&
sh 03_True_Fullscreen/check-clean.sh
'
```

Inspect results before normal reboot. Compare restored files with the private baseline. Rollback was available but not exercised in the successful session; it is not guaranteed recovery from a nonbooting NAC.

## Category 3 — Unplugging, vehicle sleep and final testing

1. Wait until Open My NAC shows no running upload or installation. Exit browser terminal with `exit`. Disable automatic installation if the interface offers that option.
2. Unplug the ESP32 from the vehicle USB port. Disconnect the Mac from OPEN-MY-NAC Wi-Fi. No manual vehicle Wi-Fi disconnection is required.
3. Disconnect the iPhone. Switch off the vehicle, exit, lock it, keep the key away, and allow the electronics to sleep without opening doors. A 15-minute wait was recommended conservatively; the exact successful waiting duration was not recorded.
4. Unlock and start the vehicle. Unlock the iPhone and connect the normal wired CarPlay cable. Open CarPlay.
5. If the phone only charges and CarPlay is greyed out, do not immediately repatch. This happened in the successful session even after an engine stop/start. Exiting and locking the vehicle before returning resolved it without further software changes. A USB state reset is plausible but not proven.
6. Confirm fullscreen rendering. The owner photograph showed the full-width CarPlay home screen, five app columns and no factory climate side panels. Radio and Bluetooth were also reported working.
7. Validate touch at both edges, navigation, audio, steering controls, native menus, climate controls, side-panel restoration, reversing camera and parking sensors, and reconnection after another sleep cycle. These checks are still pending unless separately recorded.
8. Security closeout: removing the ESP32 does not prove that temporary privileged maintenance access has been removed. Before normal use, verify and close temporary root access using the supported upstream cleanup procedure, including any unauthenticated listener, and verify that no unintended access remains. Cleanup was not completed or verified in this session. Keep the private backup and pinned archive offline.

**Final status:** fullscreen wired CarPlay demonstrated on the specified vehicle. Remaining work: functional safety validation, security cleanup, and optional complete recovery backup. No further display parameter changes are recommended while the working configuration remains stable.
