#!/bin/sh
# Pakai, dari folder repo: sudo sh scripts/azure-setup.sh <domain-azure>
set -eu
DOMAIN="${1:?isi domain, mis. uas-xxx.southeastasia.cloudapp.azure.com}"

if ! swapon --show | grep -q /swapfile; then
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
fi
grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab

ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

mkdir -p certs auth
openssl req -x509 -newkey rsa:2048 -nodes -days 30 \
  -keyout certs/server.key -out certs/server.crt \
  -subj "/CN=$DOMAIN" -addext "subjectAltName=DNS:$DOMAIN"
chown 101:101 certs/server.key
chmod 400 certs/server.key

echo "Buat password untuk user 'admin':"
printf 'admin:%s\n' "$(openssl passwd -apr1)" > auth/htpasswd
chmod 644 auth/htpasswd
free -h
