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
    bc \
    device-tree-compiler

WORKDIR /workspace

RUN mkdir -p ${WORKSPACE}

WORKDIR ${WORKSPACE}

# Download JetPack 4.5.1 BSP (L4T R32.5.1)
RUN wget -O jetson-210_linux_r32.5.1_aarch64.tbz2 \
"https://developer.nvidia.com/embedded/l4t/r32_release_v5.1/r32_release_v5.1/t210/jetson-210_linux_r32.5.1_aarch64.tbz2"

# Download Sample RootFS
RUN wget -O Tegra_Linux_Sample-Root-Filesystem_R32.5.1_aarch64.tbz2 \
"https://developer.nvidia.com/embedded/l4t/r32_release_v5.1/r32_release_v5.1/t210/tegra_linux_sample-root-filesystem_r32.5.1_aarch64.tbz2"


# Extract BSP
RUN tar -xjf jetson-210_linux_r32.5.1_aarch64.tbz2

# Extract RootFS
WORKDIR ${WORKSPACE}/Linux_for_Tegra/rootfs

RUN tar -xjf ../../Tegra_Linux_Sample-Root-Filesystem_R32.5.1_aarch64.tbz2

# Apply NVIDIA binaries
WORKDIR ${WORKSPACE}/Linux_for_Tegra

RUN ./apply_binaries.sh

# ============================================
# Patch DTB for Waveshare SD Card Support
# ============================================

WORKDIR ${WORKSPACE}/Linux_for_Tegra/kernel/dtb

# Convert DTB -> DTS
RUN dtc -I dtb -O dts \
    -o tegra210-p3448-0002-p3449-0000-b00.dts \
    tegra210-p3448-0002-p3449-0000-b00.dtb

# Enable SD card node only if disabled exists
RUN grep -q 'status = "disabled";' tegra210-p3448-0002-p3449-0000-b00.dts && \
    sed -i '/sdhci@700b0400 {/,/};/ s/status = "disabled";/status = "okay";/' \
    tegra210-p3448-0002-p3449-0000-b00.dts || true

# Modify uhs-mask only if old value exists
RUN grep -q 'uhs-mask = <0x00>;' tegra210-p3448-0002-p3449-0000-b00.dts && \
    sed -i '/sdhci@700b0400 {/,/};/ s/uhs-mask = <0x00>;/uhs-mask = <0xc>;/' \
    tegra210-p3448-0002-p3449-0000-b00.dts || true

# Add cd-gpios only if missing
RUN grep -q 'cd-gpios' tegra210-p3448-0002-p3449-0000-b00.dts || \
    sed -i '/uhs-mask = <0xc>;/i \
        cd-gpios = <0x5b 0xc2 0x0>;' \
    tegra210-p3448-0002-p3449-0000-b00.dts

# Add sd-uhs-sdr104 only if missing
RUN grep -q 'sd-uhs-sdr104' tegra210-p3448-0002-p3449-0000-b00.dts || \
    sed -i '/uhs-mask = <0xc>;/i \
        sd-uhs-sdr104;' \
    tegra210-p3448-0002-p3449-0000-b00.dts

# Add sd-uhs-sdr50 only if missing
RUN grep -q 'sd-uhs-sdr50' tegra210-p3448-0002-p3449-0000-b00.dts || \
    sed -i '/uhs-mask = <0xc>;/i \
        sd-uhs-sdr50;' \
    tegra210-p3448-0002-p3449-0000-b00.dts

# Add sd-uhs-sdr25 only if missing
RUN grep -q 'sd-uhs-sdr25' tegra210-p3448-0002-p3449-0000-b00.dts || \
    sed -i '/uhs-mask = <0xc>;/i \
        sd-uhs-sdr25;' \
    tegra210-p3448-0002-p3449-0000-b00.dts

# Add sd-uhs-sdr12 only if missing
RUN grep -q 'sd-uhs-sdr12' tegra210-p3448-0002-p3449-0000-b00.dts || \
    sed -i '/uhs-mask = <0xc>;/i \
        sd-uhs-sdr12;' \
    tegra210-p3448-0002-p3449-0000-b00.dts

# Add no-mmc only if missing
RUN grep -q 'no-mmc' tegra210-p3448-0002-p3449-0000-b00.dts || \
    sed -i '/uhs-mask = <0xc>;/i \
        no-mmc;' \
    tegra210-p3448-0002-p3449-0000-b00.dts

# Compile patched DTS -> DTB
RUN dtc -I dts -O dtb \
    -o tegra210-p3448-0002-p3449-0000-b00.dtb \
    tegra210-p3448-0002-p3449-0000-b00.dts

# Return to flashing directory
WORKDIR ${WORKSPACE}/Linux_for_Tegra

CMD ["/bin/bash"]
