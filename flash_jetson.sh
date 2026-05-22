#!/bin/bash

IMAGE="jetson-jp45-flash"

echo "===================================="
echo " Jetson Nano JP4.5 Auto Flash Tool "
echo "===================================="

echo ""
echo "[1] Checking NVIDIA recovery device..."

if ! lsusb | grep -q "0955:7f21"; then
    echo ""
    echo "ERROR: Jetson Nano not detected!"
    echo ""
    echo "Put Nano into recovery mode:"
    echo "  FC REC <-> GND"
    echo "  Connect micro USB"
    echo "  Power ON"
    echo ""
    exit 1
fi

echo ""
echo "Jetson Nano detected!"
echo ""

docker run -it --rm \
    --privileged \
    --network host \
    -e USER=root \
    -v /dev/bus/usb:/dev/bus/usb \
    ${IMAGE} \
    bash -c "
        cd /workspace/jetpack-4.5/Linux_for_Tegra && \
        export USER=root && \
       ./flash.sh jetson-nano-emmc mmcblk0p1
    "

echo ""
echo "===================================="
echo " Flash Completed "
echo "===================================="
