#!/usr/bin/env bash
# Remove the E9 PRO udev rule.
set -euo pipefail
sudo rm -f /etc/udev/rules.d/70-e9pro.rules
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=hidraw
echo "Removed."
