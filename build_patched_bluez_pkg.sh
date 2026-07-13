#!/bin/bash
if [ "$EUID" -eq 0 ]; then
  echo "WARNING: Please DO NOT run this script with sudo. Arch's 'makepkg' command must be run as a regular user. The script will request the sudo password automatically when necessary for installation."
  exit 1
fi

SCRIPT_DIR="$(dirname "$(readlink -f "$0")")"
BUILD_DIR="/tmp/bluez-pkg-build"

echo "=== Preparing Custom BlueZ Build (CachyOS/Arch) ==="
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

echo "Cloning official BlueZ packaging repository..."
git clone --depth=1 https://gitlab.archlinux.org/archlinux/packaging/packages/bluez.git "$BUILD_DIR"
if [ $? -ne 0 ]; then
  echo "Error cloning the package repository."
  exit 1
fi

echo "Copying patch file..."
cp "$SCRIPT_DIR/gatt-client.patch" "$BUILD_DIR/"

echo "Modifying BlueZ PKGBUILD..."
python3 - <<'EOF' "$BUILD_DIR/PKGBUILD"
import sys

pkgbuild_path = sys.argv[1]
with open(pkgbuild_path, 'r') as f:
    lines = f.readlines()

out = []
in_source = False
in_sha = False

for line in lines:
    if 'source=(' in line:
        in_source = True
    if any(s in line for s in ['sha256sums=(', 'b2sums=(', 'sha512sums=(', 'md5sums=(', 'sha1sums=(']):
        in_sha = True
        
    if in_source and ')' in line:
        line = line.replace(')', '\n        gatt-client.patch)')
        in_source = False
        
    if in_sha and ')' in line:
        line = line.replace(')', '\n            \'SKIP\')')
        in_sha = False
        
    if 'prepare() {' in line:
        line = line + '\n  if [ -d "${pkgbase}-${pkgver}" ]; then\n    patch -Np1 -d "${pkgbase}-${pkgver}" -i "${srcdir}/gatt-client.patch"\n  else\n    patch -Np1 -d "${pkgbase}" -i "${srcdir}/gatt-client.patch"\n  fi\n'
        
    out.append(line)

with open(pkgbuild_path, 'w') as f:
    f.writelines(out)
print("PKGBUILD modified successfully!")
EOF

if [ $? -ne 0 ]; then
  echo "Error modifying the PKGBUILD!"
  exit 1
fi

echo "Starting package compilation and installation (makepkg)..."
cd "$BUILD_DIR"
# makepkg -s (installs dependencies) -i (installs package at the end)
makepkg -si --noconfirm --skippgpcheck
if [ $? -ne 0 ]; then
  echo "Error compiling or installing the package!"
  exit 1
fi

echo ""
echo "=========================================================="
echo "Success! The custom bluez package has been compiled and installed."
echo "It was compiled using your system's optimizations (CachyOS/Zen)."
echo ""
if [ -f "/etc/pacman.d/hooks/patch-bluez.hook" ]; then
  echo "Note: Pacman hook detected. Official BlueZ updates will"
  echo "trigger the automatic recompilation of the patch in the background."
  echo "It is not necessary to add 'bluez' to IgnorePkg in pacman.conf."
else
  echo "IMPORTANT: If you do not want to use the pacman hook and want to manage"
  echo "updates manually, add 'bluez' to IgnorePkg in the /etc/pacman.conf file"
  echo "to prevent it from being overwritten:"
  echo "  IgnorePkg = bluez bluez-libs bluez-utils obexd"
fi
echo ""
echo "Restarting bluetooth service to apply..."
sudo systemctl restart bluetooth
echo "Done! Weibo Keyboard enabled with the official BlueZ compiled from distro!"
echo "=========================================================="
