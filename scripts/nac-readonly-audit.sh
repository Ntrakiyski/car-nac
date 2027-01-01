#!/bin/sh
# Read-only NAC inventory. Run on the NAC as root after Open My NAC,
# before installing NAC Unchained. It writes nothing to the NAC.
set -u

section() { echo; echo "========== $* =========="; }
show_file() {
  f="$1"
  if [ -r "$f" ]; then
    echo "--- $f"
    cat "$f" 2>&1
  else
    echo "--- $f (not present/readable)"
  fi
}
hash_file() {
  f="$1"
  if [ -f "$f" ]; then
    echo "--- $f"
    ls -l "$f" 2>&1
    if command -v sha256sum >/dev/null 2>&1; then sha256sum "$f" 2>&1; fi
    if command -v md5sum >/dev/null 2>&1; then md5sum "$f" 2>&1; fi
  else
    echo "--- $f (not present)"
  fi
}

section "IDENTITY AND FIRMWARE"
uname -a 2>&1
show_file /etc/os-release
show_file /etc/issue
if [ -r /proc/cpuinfo ]; then
  echo "--- selected /proc/cpuinfo fields (serial intentionally omitted)"
  grep -E '^(processor|model name|Hardware|Revision|CPU architecture|BogoMIPS)[[:space:]]*:' /proc/cpuinfo 2>&1
fi
for f in /proc/device-tree/model /sys/firmware/devicetree/base/model; do
  if [ -r "$f" ]; then
    echo "--- $f"
    tr -d '\000' < "$f" 2>&1
    echo
  fi
done
for f in /proc/device-tree/compatible /sys/firmware/devicetree/base/compatible; do
  if [ -r "$f" ]; then
    echo "--- $f"
    tr '\000' '\n' < "$f" 2>&1
  fi
done
show_file /proc/cmdline

section "MEMORY AND LOAD"
show_file /proc/meminfo
show_file /proc/loadavg

section "STORAGE, FILESYSTEMS AND PARTITIONS"
df -h 2>&1
mount 2>&1
show_file /proc/partitions
show_file /proc/mtd
ls -l /dev/mmcblk* /dev/mtd* 2>&1

section "INPUT DEVICES / TOUCHSCREEN"
show_file /proc/bus/input/devices
ls -l /dev/input 2>&1

section "RUNNING SERVICES AND PROCESSES"
if command -v systemctl >/dev/null 2>&1; then
  systemctl list-units --type=service --all --no-pager 2>&1
else
  echo "systemctl not available"
fi
ps 2>&1

section "NAC UNCHAINED / OPEN-MY-NAC STATE"
for f in \
  /opt/nac-unchained/features \
  /opt/nac-unchained/backup \
  /opt/nac-unchained/boot-apply.sh \
  /etc/systemd/system/nac-unchained.service \
  /etc/systemd/system/nacu-projection-watch.service \
  /etc/ssh/sshd_config \
  /etc/dropbear/dropbear.conf
do
  if [ -e "$f" ]; then ls -ld "$f" 2>&1; else echo "--- $f (not present)"; fi
done

section "NAC UNCHAINED FEATURE 03 TARGET FILES — BASELINE HASHES"
for f in \
  /usr/bin/conn_AndroidAutoProjection.out \
  /usr/lib/ovip/AAuto/libAAutoHMILib.so.1.0.0 \
  /usr/lib/ovip/Conn/libCarPlayAL.so.1.0.0 \
  /usr/share/ovip/CarPlayHMILib/libCarPlayHMILib.so.1.0.0 \
  /usr/share/ovip/ScreenManager/ScreenAreas.ini \
  /mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar/LWHDScreenUILogicZ5.qml \
  /mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar/RWHDScreenUILogicZ5.qml \
  /mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar/LWHDScreenUILogicZ5_DS.qml \
  /mnt/mmc_ovip/media/datastore/ui/HMIApplications/UIFramework/UIFwkApplications/HMIInternalApplication/qml/StatusBar/RWHDScreenUILogicZ5_DS.qml \
  /mnt/mmc_ovip/media/datastore/ui/HMIApplications/AAuto/qml/AAutoHMILib/INTERNET_0033SkinLogic.qml \
  /mnt/mmc_ovip/media/datastore/ui/HMIApplications/CarPlay/qml/CarPlayHMILib/INTERNET_0008SkinLogic.qml \
  /mnt/mmc_ovip/media/datastore/ui/HMIApplications/CarPlay/qml/CarPlayHMILib/INTERNET_6003SkinLogic.qml
do
  hash_file "$f"
done

section "END"
echo "Read-only inventory complete. No files were intentionally created, edited or deleted by this script."
echo "Review this report before installing any NAC Unchained feature."
