# Jetson Nano JetPack Flash Docker

Docker-based flashing environment for NVIDIA Jetson Nano.

This project creates a fully automated flashing environment using Docker and supports flashing Jetson Nano eMMC boards from both Linux and Windows systems.

---

## Features

* Ubuntu 18.04 Docker environment
* Automatic JetPack download
* NVIDIA BSP automatic extraction
* RootFS automatic setup
* NVIDIA binaries automatic installation
* One-command flashing
* Recovery mode detection
* Supports Jetson Nano eMMC boards
* Supports Waveshare Jetson Nano eMMC boards
* Windows USBIPD support

---

## Project Structure

```text
jetson-jp45-flash/
├── Dockerfile
├── flash_jetson.sh
└── README.md
```

---

## Requirements

### Linux

* Ubuntu 18.04 or newer
* Docker installed
* USB access

### Windows

* Windows 10 or Windows 11
* Docker Desktop
* WSL2 enabled
* USBIPD-WIN installed
* Administrator PowerShell

---

# Build Docker Image

```bash
docker build -t jetson-jp45-flash .
```

---

# Changing JetPack Version

By default, this project is configured for:

| Component | Version |
| --------- | ------- |
| JetPack   | 4.5.1   |
| L4T       | R32.5.1 |

To use a different JetPack release, update the two download links inside the `Dockerfile`.

### BSP Package

```dockerfile
RUN wget -O jetson_linux.tbz2 \
"https://developer.nvidia.com/<BSP_DOWNLOAD_LINK>"
```

### Sample Root Filesystem

```dockerfile
RUN wget -O sample_rootfs.tbz2 \
"https://developer.nvidia.com/<ROOTFS_DOWNLOAD_LINK>"
```

After changing the links, rebuild the image:

```bash
docker build --no-cache -t jetson-jp45-flash .
```

---

# Windows Setup

## Install Docker Desktop

Download and install Docker Desktop:

https://www.docker.com/products/docker-desktop

Verify:

```powershell
docker --version
```

---

## Install USBIPD-WIN

Open PowerShell as Administrator:

```powershell
winget install usbipd
```

Restart PowerShell after installation.

Verify:

```powershell
usbipd --version
```

---

## Put Jetson Nano Into Recovery Mode

1. Power OFF the Jetson Nano
2. Short:

```text
FC REC ↔ GND
```

3. Connect the Micro USB cable
4. Power ON the board

---

## Verify Recovery Mode

Open PowerShell as Administrator:

```powershell
usbipd list
```

Expected:

```text
0955:7f21 APX
```

Example:

```text
BUSID   VID:PID    DEVICE
1-7     0955:7f21  APX
```

---

## Bind the Device

Replace the BUSID with the value shown on your system.

```powershell
usbipd bind --busid 1-7
```

---

## Attach the Device

Leave this PowerShell window running during the entire flashing process.

```powershell
usbipd attach --wsl --busid 1-7 --auto-attach
```

The Jetson reconnects multiple times during flashing. Auto-attach ensures it is automatically reconnected.

---

# Flash Jetson Nano

Make the script executable:

```bash
chmod +x flash_jetson.sh
```

Run:

```bash
./flash_jetson.sh
```

The script automatically:

* Checks recovery mode
* Verifies the Jetson Nano is detected
* Launches the Docker container
* Starts the flashing process

---

# Manual Docker Run

```bash
docker run -it --rm \
    --privileged \
    --network host \
    -e USER=root \
    -v /dev/bus/usb:/dev/bus/usb \
    jetson-jp45-flash \
    bash -c "
        cd /workspace/jetpack-4.5/Linux_for_Tegra && \
        export USER=root && \
        ./flash.sh jetson-nano-emmc mmcblk0p1
    "
```

---

# Linux Usage

Verify the Jetson is detected:

```bash
lsusb
```

Expected:

```text
0955:7f21 NVIDIA Corp.
```

Run:

```bash
chmod +x flash_jetson.sh
./flash_jetson.sh
```

Or manually:

```bash
docker run -it --rm \
    --privileged \
    --network host \
    -e USER=root \
    -v /dev/bus/usb:/dev/bus/usb \
    jetson-jp45-flash \
    bash -c "
        cd /workspace/jetpack-4.5/Linux_for_Tegra && \
        export USER=root && \
        ./flash.sh jetson-nano-emmc mmcblk0p1
    "
```

---

# Verify Installation

After the Jetson boots:

```bash
cat /etc/nv_tegra_release
```

Expected:

```text
# R32.5.1
```

---

# Troubleshooting

## flash.sh requires root privilege

Ensure the USER variable is set:

```bash
export USER=root
```

---

## Jetson Not Detected

Verify:

```powershell
usbipd list
```

Expected:

```text
0955:7f21 APX
```

Reattach:

```powershell
usbipd attach --wsl --busid <BUSID> --auto-attach
```

---

## USB Disconnects During Flash

Always use:

```powershell
usbipd attach --wsl --busid <BUSID> --auto-attach
```

and keep the PowerShell window open.

---

## Docker Cannot Access USB

Ensure the container is started with:

```text
--privileged
```

and

```text
-v /dev/bus/usb:/dev/bus/usb
```

---

# Default Versions

| Component | Version |
| --------- | ------- |
| JetPack   | 4.5.1   |
| L4T       | R32.5.1 |
| Ubuntu    | 18.04   |
| CUDA      | 10.2    |

---

# License

MIT License
