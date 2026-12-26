#!/bin/bash
set -euo pipefail

TARGET_DIR=$(mktemp -d)
trap 'rm -rf "$TARGET_DIR"' EXIT

REPO="https://github.com/Genymobile/scrcpy"

TAG=$(curl -fsSL --connect-timeout 10 --retry 3 "${REPO}/releases.atom" \
    | grep -oE 'releases/tag/[^"]+' \
    | head -n1 | cut -d/ -f3 || true)

if [ -z "$TAG" ]; then
    echo "Error: Could not resolve the latest release."
    exit 1
fi

fetch() {
    curl -fL --connect-timeout 10 --retry 3 --retry-delay 2 "$1" -o "$2"
}

case "$(uname -m)" in
    x86_64|amd64)
        fetch "${REPO}/releases/download/${TAG}/scrcpy-linux-x86_64-${TAG}.tar.gz" "$TARGET_DIR/scrcpy.tar.gz"
        rm -rf /usr/lib/scrcpy
        mkdir -p /usr/lib/scrcpy
        tar -xzf "$TARGET_DIR/scrcpy.tar.gz" -C /usr/lib/scrcpy --strip-components=1
        ln -sf /usr/lib/scrcpy/scrcpy /usr/bin/scrcpy
        ;;
    aarch64|arm64)
        dnf install -y android-tools gcc git pkgconf-pkg-config meson ninja-build \
            SDL3-devel libusb1-devel libv4l-devel libdrm-devel \
            'pkgconfig(libavcodec)' 'pkgconfig(libavdevice)' 'pkgconfig(libavformat)' \
            'pkgconfig(libavutil)' 'pkgconfig(libswresample)'
        git clone --depth 1 --branch "$TAG" "$REPO" "$TARGET_DIR/src"
        fetch "${REPO}/releases/download/${TAG}/scrcpy-server-${TAG}" "$TARGET_DIR/scrcpy-server"
        meson setup "$TARGET_DIR/build" "$TARGET_DIR/src" --prefix=/usr \
            --buildtype=release --strip -Db_lto=true \
            -Dprebuilt_server="$TARGET_DIR/scrcpy-server"
        ninja -C "$TARGET_DIR/build" install
        ;;
    *)
        echo "Error: Unsupported architecture: $(uname -m)"
        exit 1
        ;;
esac