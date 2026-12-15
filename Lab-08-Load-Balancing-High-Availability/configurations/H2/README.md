#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Lab 07 / Checkpoint C6 — Backend Server Configuration Script (Node: H2)
# Node:
#   H2 (2001:db8:10:2::10/64) : Docker container (non-systemd)
# Role:
#   - Serves backend marker "H2" on [2001:db8:10:2::10]:8081 for HAProxy
#   - Persists background startup via nohup and /etc/rc.local
# Usage:
#   bash configure-h2.sh
# ==============================================================================

BIND_ADDR="2001:db8:10:2::10"
PORT="8081"
DOCROOT="/srv/c6-marker"
LOG_FILE="/var/log/c6-marker.log"
START_CMD="nohup python3 -m http.server ${PORT} --bind ${BIND_ADDR} --directory ${DOCROOT} >${LOG_FILE} 2>&1 &"

echo "[H2] Creating backend marker directory and payload in ${DOCROOT}..."
install -d -m 755 "$DOCROOT"
printf '%s\n' 'H2' > "${DOCROOT}/index.html"
chmod 644 "${DOCROOT}/index.html"

echo "[H2] Starting background HTTP marker server on [${BIND_ADDR}]:${PORT}..."
pkill -f "http.server ${PORT}" 2>/dev/null || true
nohup python3 -m http.server "${PORT}" --bind "${BIND_ADDR}" --directory "${DOCROOT}" >"${LOG_FILE}" 2>&1 &
sleep 1

echo "[H2] Persisting startup in /etc/rc.local..."
if [[ ! -f /etc/rc.local ]]; then
    cat <<'EOF' > /etc/rc.local
#!/bin/sh -e
exit 0
EOF
    chmod 755 /etc/rc.local
fi

if ! grep -q "http.server ${PORT}" /etc/rc.local; then
    sed -i "/^exit 0/i ${START_CMD}" /etc/rc.local
fi
chmod 755 /etc/rc.local

# Shell-entry guard for Docker containers that do not invoke /etc/rc.local on boot
if ! grep -q "http.server ${PORT}" /root/.bashrc 2>/dev/null; then
    cat <<EOF >> /root/.bashrc
pgrep -f "http.server ${PORT}" >/dev/null 2>&1 || ${START_CMD}
EOF
fi

echo "[H2] Verifying listener socket on [${BIND_ADDR}]:${PORT}..."
ss -tlnp | grep ":${PORT}"

echo "[H2] Verifying local HTTP response:"
curl -fsS "http://[${BIND_ADDR}]:${PORT}/"
