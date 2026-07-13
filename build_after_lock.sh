#!/bin/bash

# This script waits for the pacman lock to be released and starts the background build.
LOCK_FILE="/var/lib/pacman/db.lck"
USER_NAME=$(stat -c '%U' "$0")
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

echo "Waiting for pacman to exit..." >> /tmp/patch-bluez-hook.log

# Wait until the lock file is removed (maximum 60 seconds for safety)
count=0
while [ -f "$LOCK_FILE" ]; do
  sleep 1
  count=$((count + 1))
  if [ $count -gt 60 ]; then
    echo "Timeout waiting for the pacman lock to be released." >> /tmp/patch-bluez-hook.log
    exit 1
  fi
done

echo "Lock released. Starting BlueZ build as user $USER_NAME..." >> /tmp/patch-bluez-hook.log

# Run the compilation script as the regular user
sudo -u "$USER_NAME" "$SCRIPT_DIR/build_patched_bluez_pkg.sh" >> /tmp/patch-bluez-hook.log 2>&1

echo "Automatic build and installation completed!" >> /tmp/patch-bluez-hook.log
