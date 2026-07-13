#!/bin/bash
if [ "$EUID" -ne 0 ]; then
  echo "Please run this script with sudo: sudo bash $0"
  exit 1
fi

HOOKS_DIR="/etc/pacman.d/hooks"
HOOK_FILE="$HOOKS_DIR/patch-bluez.hook"
SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"

echo "Creating hooks directory if it doesn't exist..."
mkdir -p "$HOOKS_DIR"

echo "Creating hook file in $HOOK_FILE..."
cat <<EOF > "$HOOK_FILE"
[Trigger]
Operation = Install
Operation = Upgrade
Type = Package
Target = bluez

[Action]
Description = Triggering automatic recompilation of custom BlueZ (Weibo Keyboard)...
When = PostTransaction
Depends = git
Depends = python
Depends = base-devel
Exec = /usr/bin/bash -c "nohup $SCRIPT_DIR/build_after_lock.sh >/dev/null 2>&1 &"
EOF

echo "=========================================================="
echo "Pacman hook installed successfully!"
echo "Now, whenever 'bluez' is updated or installed,"
echo "the system will automatically compile and reinstall the"
echo "custom version with the patch in the background."
echo ""
echo "You can follow the progress of the automatic builds in:"
echo "tail -f /tmp/patch-bluez-hook.log"
echo "=========================================================="
