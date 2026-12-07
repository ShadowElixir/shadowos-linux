#!/bin/bash
set -euo pipefail

# Only enable oo7 if the base image actually ships it
for dir in /usr/lib/systemd/user /etc/systemd/user; do
  if [ -f "$dir/oo7-daemon.service" ]; then
    systemctl --global enable oo7-daemon.service
    break
  fi
done
