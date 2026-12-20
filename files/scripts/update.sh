#!/usr/bin/env bash
# Appends mozilla-gnome-theme-update to systemUpdateCommand in the bazzite-updater config.
# Prefers /usr/share (new package layout), falls back to /etc (old layout). Skips if neither exists.

set -euo pipefail

APPEND=" \&\& /usr/libexec/topgrade/mozilla-gnome-theme-update"

CONFIG=""
for f in /usr/share/bazzite-updater/config.ini /etc/bazzite-updater/config.ini; do
    [[ -f "$f" ]] && CONFIG="$f" && break
done

if [[ -z "$CONFIG" ]]; then
    echo "WARNING: bazzite-updater config.ini not found, skipping." >&2
    exit 0
fi

# Check if already patched
if grep -qP "^systemUpdateCommand=.*mozilla-gnome-theme-update" "$CONFIG"; then
    echo "Already patched, skipping."
    exit 0
fi

# Append to the systemUpdateCommand line
if grep -qP "^systemUpdateCommand=" "$CONFIG"; then
    sed -i "s#^\(systemUpdateCommand=.*\)#\1${APPEND}#" "$CONFIG"
    echo "Patched systemUpdateCommand in $CONFIG"
else
    echo "WARNING: systemUpdateCommand not found in $CONFIG, skipping." >&2
fi
