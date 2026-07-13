#!/bin/bash
if [ "$EUID" -ne 0 ]; then
  echo "Please run this script with sudo: sudo bash $0"
  exit 1
fi

UPDATES_DIR="/lib/modules/$(uname -r)/updates"

echo "Unloading modified drivers from memory..."
rmmod btusb 2>/dev/null
rmmod btmtk 2>/dev/null

if [ -d "$UPDATES_DIR" ]; then
  echo "Removing custom drivers from updates folder..."
  if [ -f "$UPDATES_DIR/btmtk.ko" ]; then
    mv -v "$UPDATES_DIR/btmtk.ko" "$UPDATES_DIR/btmtk.ko.patched"
  fi
  if [ -f "$UPDATES_DIR/btusb.ko" ]; then
    mv -v "$UPDATES_DIR/btusb.ko" "$UPDATES_DIR/btusb.ko.patched"
  fi
fi

echo "Updating kernel module dependencies..."
depmod -a

echo "Loading official system drivers..."
modprobe btusb
if [ $? -eq 0 ]; then
  echo "Original distribution drivers loaded successfully!"
else
  echo "Error loading official drivers."
  exit 1
fi

lsmod | grep -E "btusb|btmtk"
