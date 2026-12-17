#!/bin/sh
# Pakai: sudo sh scripts/jetson-firewall.sh <IP_TAILSCALE_AZURE>
set -eu
AZ="${1:?isi IP Tailscale VM Azure}"
ufw allow 22/tcp
ufw allow from "$AZ" to any port 80 proto tcp
# Port Docker melewati UFW, jadi port 80 disaring di tabel mangle
sed -i '/# BEGIN UAS/,/# END UAS/d' /etc/ufw/before.rules
cat >> /etc/ufw/before.rules <<RULES
# BEGIN UAS
*mangle
:PREROUTING ACCEPT [0:0]
-A PREROUTING -p tcp --dport 80 -m addrtype --dst-type LOCAL ! -s $AZ -j DROP
COMMIT
# END UAS
RULES
ufw --force enable
ufw reload
ufw status numbered
iptables -t mangle -L PREROUTING -n -v
