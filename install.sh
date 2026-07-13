#!/bin/bash

if [ "$EUID" -ne 0 ]; then
  echo "Please run this script with sudo: sudo bash $0"
  exit 1
fi

# Check if dkms is installed
if ! command -v dkms &> /dev/null; then
  echo "Error: dkms is not installed."
  echo "Install it using your distribution's package manager:"
  echo "  - openSUSE: sudo zypper in dkms"
  echo "  - Arch Linux: sudo pacman -S dkms"
  echo "  - Ubuntu/Debian: sudo apt install dkms"
  echo "  - Fedora: sudo dnf install dkms"
  exit 1
fi

SRC_DIR="/usr/src/btusb-mt7925-patched-1.0"
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

echo "Preparing source directory in $SRC_DIR..."
# Remove old installation if it exists
if [ -d "$SRC_DIR" ]; then
  echo "Removing old DKMS installation..."
  dkms remove -m btusb-mt7925-patched -v 1.0 --all &>/dev/null
  rm -rf "$SRC_DIR"
fi

# Create and copy sources
mkdir -p "$SRC_DIR"
cp "$SCRIPT_DIR"/btusb.c "$SRC_DIR"/
cp "$SCRIPT_DIR"/btmtk.c "$SRC_DIR"/
cp "$SCRIPT_DIR"/btmtk.h "$SRC_DIR"/
cp "$SCRIPT_DIR"/btintel.h "$SRC_DIR"/
cp "$SCRIPT_DIR"/btbcm.h "$SRC_DIR"/
cp "$SCRIPT_DIR"/btrtl.h "$SRC_DIR"/
cp "$SCRIPT_DIR"/Makefile "$SRC_DIR"/
cp "$SCRIPT_DIR"/dkms.conf "$SRC_DIR"/

echo "Registering module with DKMS..."
dkms add -m btusb-mt7925-patched -v 1.0

echo "Compiling module with DKMS..."
dkms build -m btusb-mt7925-patched -v 1.0
if [ $? -ne 0 ]; then
  echo "Error compiling module!"
  exit 1
fi

echo "Installing module into system..."
dkms install -m btusb-mt7925-patched -v 1.0
if [ $? -ne 0 ]; then
  echo "Error installing module!"
  exit 1
fi

echo "Updating module dependencies..."
depmod -a

echo "=========================================="
echo "Installation successfully completed with DKMS!"
echo "The modified driver will be automatically recompiled upon every kernel update."
echo ""
echo "To load the new driver now, restart your computer or run:"
echo "sudo rmmod btusb btmtk && sudo modprobe btusb"
echo "=========================================="
