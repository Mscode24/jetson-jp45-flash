# Jetson Nano JetPack 4.5 Flash Docker

Docker-based flashing environment for NVIDIA Jetson Nano using JetPack 4.5.1 (L4T R32.5.1).

This setup creates a fully automated flashing environment using Docker on Ubuntu Linux.

---

# Features

* Ubuntu 18.04 Docker environment
* JetPack 4.5.1 auto download
* NVIDIA BSP auto extraction
* RootFS auto setup
* One-click Jetson Nano flashing
* Recovery mode auto detection
* Works with eMMC Jetson Nano boards
* Supports Waveshare Jetson Nano eMMC

---

# Project Structure

```text
jetson-jp45-flash/
├── Dockerfile
├── flash_jetson.sh
```

---

# Requirements

Host system:

* Ubuntu Linux
* Docker installed
* USB access

Supported board:

* Jetson Nano eMMC
* Waveshare Jetson Nano

---

# Build Docker Image

```bash
docker build -t jetson-jp45-flash .
```

---

# Put Jetson Nano into Recovery Mode

1. Power OFF Jetson Nano
2. Short:

   * FC REC ↔ GND
3. Connect micro USB to PC
4. Power ON

Verify on host:

```bash
lsusb
```

Expected:

```text
0955:7f21 NVIDIA Corp.
```

---

# Make Flash Script Executable

```bash
chmod +x flash_jetson.sh
```

---

# Flash Jetson Nano

```bash
./flash_jetson.sh
```

The script automatically:

* checks recovery mode
* starts Docker
* launches flashing
* flashes JetPack 4.5.1

---

# Manual Docker Run

```bash
docker run -it --rm \
    --privileged \
    --network host \
    -v /dev/bus/usb:/dev/bus/usb \
    jetson-jp45-flash
```

Inside container:

```bash
cd /workspace/jetpack-4.5/Linux_for_Tegra
```

Flash manually:

```bash
./flash.sh jetson-nano-emmc mmcblk0p1
```

Alternative board config:

```bash
./flash.sh p3448-0002+p3449-0000-qspi-emmc mmcblk0p1
```

---

# Verify Installation

After booting Jetson Nano:

```bash
cat /etc/nv_tegra_release
```

Expected:

```text
R32.5.1
```

---

# Notes

* Flashing only works reliably on Linux hosts
* Windows Docker Desktop USB passthrough is not recommended
* Use Ubuntu host or WSL2 + USBIPD on Windows

---

# JetPack Version

| Component | Version |
| --------- | ------- |
| JetPack   | 4.5.1   |
| L4T       | R32.5.1 |
| Ubuntu    | 18.04   |
| CUDA      | 10.2    |

---

# License

MIT License
