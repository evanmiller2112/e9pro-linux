#!/usr/bin/env bash
# Install the udev rule that lets your browser (WebHID) talk to the E9 PRO mouse.
set -euo pipefail
cd "$(dirname "$0")"
sudo install -m 0644 70-e9pro.rules /etc/udev/rules.d/70-e9pro.rules
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=hidraw
echo "Installed. Unplug and replug the mouse/dongle, then open the web driver in a Chromium-based browser."
