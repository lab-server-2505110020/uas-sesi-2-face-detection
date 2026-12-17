#!/bin/sh
# Pakai: sudo sh scripts/install-watchdog.sh
set -eu
install -m 755 "$(dirname "$0")/watchdog.sh" /usr/local/bin/uas-watchdog
cat > /etc/systemd/system/uas-watchdog.service <<UNIT
[Unit]
Description=Nyalakan ulang worker edge-ai UAS
After=docker.service
Requires=docker.service

[Service]
ExecStart=/usr/local/bin/uas-watchdog
Restart=always

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable --now uas-watchdog
