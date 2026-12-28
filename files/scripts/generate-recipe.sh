#!/bin/bash
set -euo pipefail

DES=("cosmic" "kde" "gnome" "xfce" "cutefish")
GPUS=("base" "nvidia" "nvidia-legacy")
STEAMS=("steam" "nosteam")
CHANNELS=("stable" "beta")

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="recipes/variants"
mkdir -p "$OUT"

# ---------- shared helpers ----------
nvidia_pad() {
  case "$1" in
    nvidia)        echo "-nvidia-open" ;;
    nvidia-legacy) echo "-nvidia" ;;
    *)             echo "" ;;
  esac
}

gpu_desc() {
  case "$1" in
    nvidia)        echo "Nvidia " ;;
    nvidia-legacy) echo "Nvidia Legacy " ;;
    *)             echo "" ;;
  esac
}

gpu_suffix() {
  [ "$1" = "base" ] && echo "" || echo "-$1"
}

os_release() {
  echo
  echo "  - type: os-release"
  echo "    properties:"
  echo "      VARIANT_ID: $1"
}

# Flatpaks come from files/flatpaks (shared with the ISO workflow).
# $1 = variant name, $2 = also set up the user-scope Flathub repo (true/false)
flatpak_module() {
  echo
  echo "  - type: default-flatpaks"
  echo "    configurations:"
  echo "      - notify: false"
  echo "        scope: system"
  echo "        repo:"
  echo "          title: Flathub (system)"
  echo "        install:"
  bash "${SCRIPT_DIR}/flatpak-list.sh" "$1" | sed 's/^/          - /'
  if [ "$2" = "true" ]; then
    echo "      - notify: false"
    echo "        scope: user"
    echo "        repo:"
    echo "          title: Flathub (user)"
  fi
}

# ---------- bazzite ----------
make_bazzite() {
  local de=$1 gpu=$2 steam=$3 channel=$4

  local de_name="$de"
  [ "$de" = "cosmic" ] && de_name="linux"

  local gnome_pad=""
  [ "$de" != "kde" ] && gnome_pad="-gnome"

  local name="shadowos-${de_name}$(gpu_suffix "$gpu")"
  [ "$steam" = "steam" ] && name="${name}-steam"

  local file="$name" version="stable"
  if [ "$channel" = "beta" ]; then
    file="${name}-beta"
    version="testing"
  fi

  {
    echo "name: ${name}"
    echo "description: Custom Bazzite $(gpu_desc "$gpu")image with ${de^^} (${channel})."
    echo "base-image: ghcr.io/ublue-os/bazzite${gnome_pad}$(nvidia_pad "$gpu")"
    echo "image-version: ${version}"

    if [ "$channel" = "beta" ]; then
      echo "alt-tags:"
      echo "  - beta"
      echo "  - testing"
      echo "  - unstable"
    fi

    echo
    echo "modules:"
    echo "  - from-file: common-${de}.yml"
    [ "$steam" = "nosteam" ] && echo "  - from-file: common-nosteam.yml"
    flatpak_module "$file" true
    os_release "$name"

    if [ "$channel" = "beta" ]; then
      echo "      RELEASE_TYPE: beta"
    fi
  } > "${OUT}/${file}.yml"
}

# ---------- fedora (lite) ----------
make_fedora() {
  local gpu=$1
  local name="shadowos-lite$(gpu_suffix "$gpu")"

  for arch in amd64 arm64; do
    local file="${name}-${arch}"

    {
      echo "name: ${name}"
      echo "description: Custom Fedora $(gpu_desc "$gpu")lite image."
      echo "base-image: ghcr.io/blue-build/base-images/fedora-base$(nvidia_pad "$gpu")"
      echo "image-version: latest"
      echo
      echo "platforms:"
      echo "  - linux/${arch}"
      echo
      echo "modules:"
      echo "  - from-file: common-lite.yml"

      if [ "$arch" = "amd64" ]; then
        if [ "$gpu" != "base" ]; then
          echo "  - type: script"
          echo "    scripts:"
          echo "      - remove-nvidia.sh"
        fi

        echo "  - type: akmods"
        if [ "$gpu" != "base" ]; then
          echo "    env:"
          echo "      MULTILIB: '0'"
        fi
        echo "    base: main"

        case "$gpu" in
          nvidia)
            echo "    nvidia-driver: nvidia-open"
            ;;
          nvidia-legacy)
            echo "    nvidia-driver: nvidia"
            ;;
        esac
      fi

      flatpak_module "$name" false
      os_release "$name"
    } > "${OUT}/${file}.yml"
  done
}

# ---------- generate ----------
for de in "${DES[@]}"; do
  for gpu in "${GPUS[@]}"; do
    for steam in "${STEAMS[@]}"; do
      for channel in "${CHANNELS[@]}"; do
        make_bazzite "$de" "$gpu" "$steam" "$channel"
      done
    done
  done
done

for gpu in "${GPUS[@]}"; do
  make_fedora "$gpu"
done