FROM ubuntu:18.04

ENV DEBIAN_FRONTEND=noninteractive
ENV WORKSPACE=/workspace/jetpack-4.5

RUN apt update && apt install -y \
    wget \
    curl \
    usbutils \
    qemu-user-static \
    python3 \
    python \
    bzip2 \
    xz-utils \
    tar \
    sudo \
    nano \
    libxml2-utils \
    bc

WORKDIR /workspace

RUN mkdir -p ${WORKSPACE}

WORKDIR ${WORKSPACE}

RUN wget -O jetson-210_linux_r32.5.1_aarch64.tbz2 \
"https://developer.nvidia.com/embedded/l4t/r32_release_v5.1/r32_release_v5.1/t210/jetson-210_linux_r32.5.1_aarch64.tbz2"

RUN wget -O Tegra_Linux_Sample-Root-Filesystem_R32.5.1_aarch64.tbz2 \
"https://developer.nvidia.com/embedded/l4t/r32_release_v5.1/r32_release_v5.1/t210/tegra_linux_sample-root-filesystem_r32.5.1_aarch64.tbz2"

RUN tar -xjf jetson-210_linux_r32.5.1_aarch64.tbz2

WORKDIR ${WORKSPACE}/Linux_for_Tegra/rootfs

RUN tar -xjf ../../Tegra_Linux_Sample-Root-Filesystem_R32.5.1_aarch64.tbz2

WORKDIR ${WORKSPACE}/Linux_for_Tegra

RUN ./apply_binaries.sh

CMD ["/bin/bash"]
