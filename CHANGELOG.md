# 📜 Changelog

All notable changes to the **llbo** project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] - 2026-06-21

### Added
*   **Kernel-Level GATT Interceptor**: Implemented runtime packet translation inside the MediaTek Bluetooth driver (`btmtk.c`), dynamically inserting the `Indicate` property into the GATT Service Changed (UUID `0x2a05`) characteristic declarations.
*   **DKMS Integration**: Added out-of-tree kernel module build configurations (`dkms.conf` and `Makefile`) to automatically rebuild and sign the patched kernel drivers upon system kernel updates.
*   **BlueZ Daemon Compatibility Patch**: Patched `src/shared/gatt-client.c` in `bluetoothd` to force indication enablement on UUID `0x2a05` and make Service Changed registration failure non-fatal, preventing GATT client initialization aborts.
*   **Arch Linux/CachyOS Pacman Hook**: Created an ALPM post-transaction hook integration to automatically rebuild and reinstall the customized BlueZ package from source using native `-march=native -O3` optimizations whenever the distro updates `bluez`.
*   **Transaction Lock Monitoring Daemon**: Designed `build_after_lock.sh` to poll and wait for the Pacman database write lock (`db.lck`) release before executing background package compiles.
*   **Deployment & Testing Scripts**: Bundled automated installers, uninstallers, and scripts to toggle between patched and factory-default system drivers (`install.sh`, `uninstall.sh`, `install_hook.sh`, `restore_default_driver.sh`, `enable_patched_driver.sh`, `test_custom_bluez.sh`).
*   **Documentation & Project Setup**: Created comprehensive `README.md`, `LICENSE.md` (Apache 2.0), `CONTRIBUTING.md`, and `.gitignore` configurations.
