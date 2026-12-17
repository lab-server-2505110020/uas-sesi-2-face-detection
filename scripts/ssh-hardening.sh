#!/bin/sh
# Jetson: sudo sh scripts/ssh-hardening.sh 99-uas.conf
# Azure : sudo sh scripts/ssh-hardening.sh 00-uas.conf
set -eu
F="/etc/ssh/sshd_config.d/${1:?nama file}"
printf 'PasswordAuthentication no\nKbdInteractiveAuthentication no\nChallengeResponseAuthentication no\nPermitRootLogin no\nPubkeyAuthentication yes\n' > "$F"
sshd -t
systemctl reload ssh
sshd -T | grep -Ei '^(passwordauthentication|permitrootlogin|kbdinteractive|challengeresponse)'
