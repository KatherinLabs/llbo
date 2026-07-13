#!/bin/bash
if [ "$EUID" -ne 0 ]; then
  echo "Please run this script with sudo: sudo bash $0"
  exit 1
fi

echo "Stopping official system bluetooth service..."
systemctl stop bluetooth

echo "Running custom compiled patched bluetoothd..."
echo "Press Ctrl+C to stop the test."
echo "--------------------------------------------------------"

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
PARENT_DIR="$(dirname "$SCRIPT_DIR")"
"$PARENT_DIR/bluez_build/bluez-5.86/src/bluetoothd" -n -d

echo "--------------------------------------------------------"
echo "Restoring official system bluetooth service..."
systemctl start bluetooth
echo "Original service restored!"
