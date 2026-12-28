#!/usr/bin/env bash
set -euo pipefail

mapfile -t packages < <(
    rpm -qa --qf '%{NAME}\n' 'kmod-nvidia*'
)

if [ "${#packages[@]}" -eq 0 ]; then
    echo "No inherited NVIDIA kernel modules found."
    exit 0
fi

echo "Removing inherited NVIDIA kernel modules:"
printf '  %s\n' "${packages[@]}"

dnf5 remove -y --noautoremove "${packages[@]}"

echo "Inherited NVIDIA kernel modules removed."