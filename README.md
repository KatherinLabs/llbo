# 🌌 llbo

> **"The only script you need to distribution Low Energy devices support on Linux."**

Welcome to **llbo**, a simple utility designed to get your custom Bluetooth Low Energy (BLE) devices—like the Weibo BLE Keyboard—working flawlessly on your Linux PC. If your keyboard pairs but refuses to type (and keeps its pairing light flashing), this tool is for you.

---

## well long story short BLE and Linux

Some Bluetooth keyboards are built with custom internal settings that differ slightly from Linux standard expectations. While some operating systems are flexible, Linux is very strict about security and protocols. When Linux sees these differences, it gets confused and refuses to let you type, leaving your keyboard in a constant "connecting" loop.

### what llbo does
**llbo** optimizes this layer. It can run in two distinct approaches:

1. Either by patching your bluetooth network driver acting as a translator in the driver level (bare metal, extreme optimization).
2. Or by building from the source with your Linux kernel optimizations (very optimized) automatically adjusting your bluez installation with the keyboard's signals to meet Linux's requirements.

The moment you run llbo, Linux accepts the keyboard, the pairing light stops flashing, and you can type immediately!

---

## ⚡ The Technical Details

* **The Mismatch**: Peripherals like the Weibo BLE Keyboard list the mandatory **Service Changed** characteristic (UUID `0x2a05`) as `Read` (`0x02`) instead of `Indicate` (`0x20`). BlueZ strictly rejects this and aborts GATT client initialization.
* **The Fix**: llbo corrects this by either:
  1. **Kernel Driver Patch**: Modifying `btmtk.ko` to dynamically translate the GATT properties byte from `0x02` to `0x22` inside the incoming ATT packets.
  2. **BlueZ Daemon Patch**: Customizing `bluetoothd` to force indication writes to UUID `0x2a05` and make registration non-fatal.
* **Smart Loading**: An automated **Pacman Hook** compiles and installs a patched, native `-march=native -O3` BlueZ package whenever the system updates, keeping the fix permanently active without locking packages.

---

## 🛠️ For Advanced Users: Installation & Deployment

> If you are an beginner be carefull when running this command as it will for a moment disable and enable your bluetooth in order to switch to the new driver and bluetooth service, this is necessary in order for llbo to apply the necessary patches and also when building it can take some time, so be patient!

You can choose between the two architectural approaches depending on your preference.

### BlueZ-Level Patch & Pacman Hook (Recommended)
This approach patches the user-space Bluetooth daemon (`bluetoothd`) so it works with the official, unmodified kernel.

#### 1. Compile & Install the Patched BlueZ:
Run the script as a regular user (it will ask for sudo password only at the end to install the package):
```bash
chmod +x build_patched_bluez_pkg.sh build_after_lock.sh
./build_patched_bluez_pkg.sh
```

#### 2. Install the Pacman Hook:
To ensure this patch automatically rebuilds and survives package updates, install the hook:
```bash
sudo chmod +x install_hook.sh
sudo ./install_hook.sh
```
*You can monitor automatic compilation logs during system updates at `/tmp/patch-bluez-hook.log`.*

---

### Kernel-Level Patch (DKMS)
This approach patches the MediaTek Bluetooth kernel driver (`btmtk.ko`), which is ideal if you want to bypass user-space packages completely.

#### 1. Install Build Dependencies & Kernel Headers:
* **Arch / CachyOS**: `sudo pacman -S dkms linux-headers`
* **openSUSE**: `sudo zypper in dkms devel_kernel kernel-devel-default`

#### 2. Install via DKMS:
```bash
sudo chmod +x install.sh uninstall.sh
sudo ./install.sh
```

#### 3. Reload Drivers:
```bash
sudo rmmod btusb btmtk
sudo modprobe btusb
```

---

## 🧹 Uninstall

* **To remove the Pacman Hook**:
  ```bash
  sudo rm /etc/pacman.d/hooks/patch-bluez.hook
  ```
* **To remove the DKMS Kernel Module**:
  ```bash
  sudo ./uninstall.sh
  ```

---

## 📄 License

This project is licensed under the Apache License 2.0. See the [LICENSE.md](LICENSE.md) file for details.

---

## Credits

Originally built at [bluelight4](https://gitlab.com/bluelight4), researched and built with Google DeepMind.

Disclaimer: This project (bluelight4/llbo) is an independent, community-driven open-source utility. It is not affiliated, associated, authorized, endorsed by, or in any way officially connected with Google LLC, Google DeepMind, or any of their subsidiaries or affiliates. "Google" and "Google DeepMind" are registered trademarks of Google LLC.
