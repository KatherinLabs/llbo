# 🤝 Contributing to llbo

First off, thank you for taking the time to contribute! 🎉

**llbo** is a community-driven project dedicated to keeping Linux user-friendly and compatible with custom or non-standard Bluetooth LE hardware. Whether you want to fix a bug, add compatibility for a new device, improve the documentation, or just share your ideas—every contribution is incredibly welcome!

Here is a quick guide on how you can get involved and help out.

---

## 💡 How You Can Help

### 1. Adding Support for New BLE Devices
If you have a custom BLE keyboard, mouse, or controller that pairs but doesn't work (or suffers from connection loops), we'd love to help you fix it! 
* You can capture the pairing handshake using `btmon`.
* Add custom shims or property translations either in the driver `btmtk.c` or the BlueZ `gatt-client.c` patch.
* Submit a PR to add your device's specific workaround to this repository.

### 2. Testing on Other Linux Distributions
llbo has been validated on Arch Linux, CachyOS, and openSUSE. If you run Fedora, Ubuntu, Debian, Gentoo, or any other distro, we'd love to hear your feedback:
* Did the DKMS installation work out of the box?
* Does your distro's package manager support post-transaction hooks for BlueZ updates?
* Share your configurations and scripts to expand our cross-distribution support!

### 3. Reporting Issues & Suggesting Features
Found a bug? Or have a cool idea for improving our auto-rebuilding scripts? 
* Open an **Issue** on the repository.
* Include details about your Linux distribution, kernel version, and Bluetooth controller model (e.g., `lsusb`).
* Share logs from `journalctl -u bluetooth` or `dmesg` if you're dealing with connectivity errors.

---

## 🛠️ Submitting a Pull Request (PR)

Ready to submit some code? Here is the standard workflow:

1. **Fork the Repository**: Create your own copy of this project on GitHub.
2. **Create a Feature Branch**:
   ```bash
   git checkout -b feature/cool-new-shim
   ```
3. **Commit Your Changes**: Keep your commit messages clear, clean, and descriptive.
4. **Push to Your Fork**:
   ```bash
   git push origin feature/cool-new-shim
   ```
5. **Open a Pull Request**: Submit your PR back to our main repository and describe your changes. We will review it together!

---

## 🌟 Our Philosophy & Community Code

* **Be Welcoming**: We want this project to be a safe, inclusive, and supportive space for everyone.
* **Keep it Diplomatic**: Frame device incompatibilities gracefully—manufacturers design custom profiles for various platforms, and our job is simply to build bridges, not to criticize their implementation choices.
* **Collaborate**: If you're stuck, just ask! We are happy to help you with code reviews, GPG issues, or shell scripting.

Thank you again for making Linux better for everyone! 🌌
