#!/bin/sh
set -e
cd "$(dirname "$0")"
install -Dm644 wifi-powersave-off.conf /etc/NetworkManager/conf.d/wifi-powersave-off.conf
install -Dm644 mt7921e.conf /etc/modprobe.d/mt7921e.conf
systemctl reload NetworkManager
iw dev wlan0 set power_save off || true
echo "Done. Reboot (or: modprobe -r mt7921e && modprobe mt7921e) for disable_aspm."
