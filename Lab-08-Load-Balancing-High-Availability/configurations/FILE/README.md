#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Lab 07 / Checkpoint C6 — Backend Server Configuration Script (Node: FILE)
# Node:
#   FILE (2001:db8:10:2::60/64) : Debian 12 QEMU guest (systemd)
# Role:
#   - Serves backend marker "FILE" on [2001:db8:10:2::60]:8081 for HAProxy
#   - Preserves existing C5 Apache HTTPS/WebDAV service on port 443
# Usage:
#   bash configure-file.sh
# ==============================================================================

BIND_ADDR="2001:db8:10:2::60"
PORT="8081"
DOCROOT="/srv/c6-marker"
SERVICE_NAME="c6-marker.service"

echo "[FILE] Creating backend marker directory and payload in ${DOCROOT}..."
install -d -m 755 "$DOCROOT"
printf "FILE\n" > "${DOCROOT}/index.html"
chmod 644 "${DOCROOT}/index.html"

echo "[FILE] Writing systemd unit /etc/systemd/system/${SERVICE_NAME}..."
cat <<EOF > "/etc/systemd/system/${SERVICE_NAME}"
[Unit]
Description=C6 Load-Balancer Backend Marker Server (FILE)
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 -m http.server ${PORT} --bind ${BIND_ADDR} --directory ${DOCROOT}
Restart=always
RestartSec=2

[Install]
WantedBy=multi-user.target
EOF

echo "[FILE] Enabling and starting ${SERVICE_NAME}..."
systemctl daemon-reload
systemctl enable --now "$SERVICE_NAME"

# If nftables firewall is active, ensure TCP 8081 is permitted from the LAN
if systemctl is-active --quiet nftables 2>/dev/null; then
    nft add rule inet filter input ip6 saddr 2001:db8:10:2::/64 tcp dport ${PORT} accept 2>/dev/null || true
fi

echo "[FILE] Verifying listener socket on [${BIND_ADDR}]:${PORT}..."
ss -tlnp | grep ":${PORT}"

echo "[FILE] Verifying local HTTP response:"
curl -fsS "http://[${BIND_ADDR}]:${PORT}/"

echo "[FILE] Checking existing C5 HTTPS/WebDAV service status (apache2):"
systemctl is-active apache2 || true
