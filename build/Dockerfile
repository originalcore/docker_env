FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

ARG USERNAME=hilbert
ARG PASSWORD=1
ARG TZ=Asia/Shanghai

# =============================
# Base System
# =============================
RUN apt-get update && apt-get install -y \
    sudo ssh openssh-server \
    vim tmux git curl wget \
    locales tzdata \
    net-tools iputils-ping dnsutils \
    rsync unzip zip p7zip-full \
    tree htop lsof

# timezone
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# locale
RUN locale-gen en_US.UTF-8
ENV LANG=en_US.UTF-8

# =============================
# User
# =============================
RUN useradd -m -s /bin/bash ${USERNAME} && \
    echo "${USERNAME}:${PASSWORD}" | chpasswd && \
    usermod -aG sudo ${USERNAME}

RUN echo "%sudo ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# =============================
# Build Essentials (RK SDK核心)
# =============================
RUN apt-get update && apt-get install -y \
    build-essential gcc g++ make \
    cmake ninja-build \
    autoconf automake libtool pkg-config \
    bc bison flex \
    patch diffstat \
    chrpath \
    gawk sed grep

# =============================
# SDK Extra Compatibility Tools
# =============================
# Ubuntu 22.04 does not provide expect-dev; tcl-expect-dev is the available
# development package for Expect/Tcl integration.
RUN apt-get install -y \
    python2 \
    python-is-python3 \
    libgmp-dev \
    libmpc-dev \
    gettext \
    expect \
    tcl-expect-dev \
    bsdmainutils

# =============================
# RK Linux / Kernel / UBoot
# =============================
RUN apt-get install -y \
    device-tree-compiler \
    u-boot-tools \
    libssl-dev \
    libncurses5-dev libncursesw5-dev \
    libelf-dev \
    zlib1g-dev \
    liblz4-tool \
    liblzma-dev \
    cpio file

# =============================
# Cross Compile Toolchain
# =============================
RUN apt-get install -y \
    gcc-aarch64-linux-gnu \
    g++-aarch64-linux-gnu \
    gcc-arm-linux-gnueabihf \
    g++-arm-linux-gnueabihf

ENV CROSS_COMPILE=aarch64-linux-gnu-
ENV ARCH=arm64

# =============================
# Debug Tools (核心升级)
# =============================
RUN apt-get install -y \
    gdb gdb-multiarch \
    strace ltrace \
    valgrind \
    cscope universal-ctags \
    clang-format \
    ripgrep fd-find

# =============================
# Camera / V4L2 / Media
# =============================
RUN apt-get install -y \
    v4l-utils \
    media-player-info \
    ffmpeg

# =============================
# GStreamer (RK camera pipeline)
# =============================
RUN apt-get install -y \
    gstreamer1.0-tools \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    gstreamer1.0-plugins-bad \
    gstreamer1.0-plugins-ugly \
    gstreamer1.0-libav

# =============================
# Python（RKNN / 工具链）
# =============================
RUN apt-get install -y python3 python3-pip python3-dev

RUN pip3 config set global.index-url https://pypi.tuna.tsinghua.edu.cn/simple
RUN pip3 install --no-cache-dir \
    numpy pyaml opencv-python \
    matplotlib pandas \
    pyelftools packaging

# =============================
# RKNN（可选AI推理）
# =============================
RUN pip3 install --no-cache-dir \
    onnx onnxruntime

# =============================
# Android tools（可选）
# =============================
RUN apt-get install -y \
    adb fastboot openjdk-11-jdk

# =============================
# SSH
# =============================
RUN mkdir /var/run/sshd
RUN sed -ri 's/#?X11UseLocalhost yes/X11UseLocalhost no/' /etc/ssh/sshd_config

# =============================
# ccache（关键：加速编译）
# =============================
RUN apt-get install -y ccache

ENV USE_CCACHE=1
ENV CCACHE_DIR=/home/${USERNAME}/.ccache

# =============================
# Clean
# =============================
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

# =============================
# Workspace
# =============================
WORKDIR /workspace

RUN apt-get update && apt-get install -y openssh-server sshpass

RUN mkdir -p /run/sshd
RUN ssh-keygen -A

RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
RUN sed -i 's/PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config

RUN echo "hilbert:1" | chpasswd

EXPOSE 22

# ================= ENTRY =================
CMD ["/usr/sbin/sshd", "-D", "-e"]
