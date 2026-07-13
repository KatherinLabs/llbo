#!/bin/bash

if [ "$EUID" -ne 0 ]; then
  echo "Please run this script with sudo: sudo bash $0"
  exit 1
fi

echo "Removing drivers from DKMS..."
dkms remove -m btusb-mt7925-patched -v 1.0 --all

echo "Removing sources from /usr/src..."
rm -rf /usr/src/btusb-mt7925-patched-1.0

echo "Updating module dependencies..."
depmod -a

echo "=========================================="
echo "DKMS uninstallation completed!"
echo "To revert to using the system default drivers now, restart your computer or run:"
echo "sudo rmmod btusb btmtk && sudo modprobe btusb"
echo "=========================================="
