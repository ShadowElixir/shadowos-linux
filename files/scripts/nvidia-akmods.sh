#!/usr/bin/env bash
# Swap in Universal Blue NVIDIA modules on x86_64. Other arches keep the base image's.
set -euo pipefail

[ "$(uname -m)" = "x86_64" ] || exit 0

# remove the inherited NVIDIA kernel modules
mapfile -t packages < <(rpm -qa --qf '%{NAME}\n' 'kmod-nvidia*')
if [ "${#packages[@]}" -gt 0 ]; then
  echo "Removing: ${packages[*]}"
  dnf5 remove -y --noautoremove "${packages[@]}"
fi

# helper that BlueBuild normally provides to modules
get_json_array() {
  local -n arr="$1"
  readarray -t arr < <(echo "$3" | jq -cr "$2")
}
export -f get_json_array

curl -fsSL --retry 3 -o /tmp/akmods.sh \
  https://raw.githubusercontent.com/blue-build/modules/main/modules/akmods/akmods.sh
bash /tmp/akmods.sh "{\"base\":\"main\",\"nvidia-driver\":\"${DRIVER}\"}"