#!/bin/bash
if [ "$EUID" -ne 0 ]; then
  echo "Please run this script with sudo: sudo bash $0"
  exit 1
fi

UPDATES_DIR="/lib/modules/$(uname -r)/updates"
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

echo "Unloading current drivers from memory..."
rmmod btusb 2>/dev/null
rmmod btmtk 2>/dev/null

mkdir -p "$UPDATES_DIR"

# Check if renamed backups exist in updates folder, or if we need to copy from local folder
if [ -f "$UPDATES_DIR/btmtk.ko.patched" ]; then
  mv -v "$UPDATES_DIR/btmtk.ko.patched" "$UPDATES_DIR/btmtk.ko"
elif [ -f "$SCRIPT_DIR/btmtk.ko" ]; then
  cp -v "$SCRIPT_DIR/btmtk.ko" "$UPDATES_DIR/btmtk.ko"
fi

if [ -f "$UPDATES_DIR/btusb.ko.patched" ]; then
  mv -v "$UPDATES_DIR/btusb.ko.patched" "$UPDATES_DIR/btusb.ko"
elif [ -f "$SCRIPT_DIR/btusb.ko" ]; then
  cp -v "$SCRIPT_DIR/btusb.ko" "$UPDATES_DIR/btusb.ko"
fi

echo "Updating kernel module dependencies..."
depmod -a

echo "Loading patched drivers..."
modprobe btusb
if [ $? -eq 0 ]; then
  echo "Patched drivers loaded successfully!"
else
  echo "Error loading patched drivers."
  exit 1
fi

lsmod | grep -E "btusb|btmtk"
