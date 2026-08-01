#!/usr/bin/env bash
#
# Optional one-shot setup for nginx on Debian/Ubuntu.
# Serves index.html + your audio files from a web root, behind HTTP Basic Auth.
#
# Usage:
#   1. Put index.html and your audio files in the same folder as this script.
#   2. sudo bash deploy.sh
#   3. Enter a password when prompted.
#   4. Open port 80 (and 443 for HTTPS) on your firewall / cloud console.
#
# Set DOMAIN below to a hostname pointed at this server to also request a
# free Let's Encrypt certificate. Leave it blank to serve over the IP on port 80.

set -euo pipefail

WEBROOT="/var/www/ceremony"
AUTHFILE="/etc/nginx/.ceremony_htpasswd"
AUTHUSER="host"
DOMAIN=""          # e.g. "ceremony.example.org"  (blank = IP-only, HTTP)

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "==> Installing nginx + password tools"
apt update
apt install -y nginx apache2-utils

echo "==> Deploying files from ${SRC_DIR}"
mkdir -p "$WEBROOT"
cp "$SRC_DIR/index.html" "$WEBROOT/"
# copy any audio files that are present next to the script
shopt -s nullglob
for f in "$SRC_DIR"/*.mp4 "$SRC_DIR"/*.m4a "$SRC_DIR"/*.webm "$SRC_DIR"/*.opus "$SRC_DIR"/*.mp3; do
    cp "$f" "$WEBROOT/"
done
shopt -u nullglob
chown -R www-data:www-data "$WEBROOT"

echo "==> Set the access password (username: ${AUTHUSER})"
htpasswd -c "$AUTHFILE" "$AUTHUSER"

echo "==> Writing nginx site config"
SERVER_NAME="${DOMAIN:-_}"
tee /etc/nginx/sites-available/ceremony >/dev/null <<NGINX
server {
    listen 80;
    server_name ${SERVER_NAME};

    root ${WEBROOT};
    index index.html;

    auth_basic "Ceremony Access";
    auth_basic_user_file ${AUTHFILE};

    location / { try_files \$uri \$uri/ =404; }
}
NGINX

ln -sf /etc/nginx/sites-available/ceremony /etc/nginx/sites-enabled/ceremony
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl reload nginx

if [ -n "$DOMAIN" ]; then
    echo "==> Requesting Let's Encrypt certificate for ${DOMAIN}"
    apt install -y certbot python3-certbot-nginx
    certbot --nginx -d "$DOMAIN" --redirect
fi

echo
echo "Done. Files served from: ${WEBROOT}"
echo "Remember to open port 80 (and 443 for HTTPS) on your firewall."
if [ -n "$DOMAIN" ]; then
    echo "Visit: https://${DOMAIN}/"
else
    echo "Visit: http://<your-server-ip>/   (username: ${AUTHUSER})"
fi
