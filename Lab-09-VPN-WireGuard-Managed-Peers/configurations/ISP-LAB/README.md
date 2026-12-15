# ISP-LAB – Responder Peer
#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Lab 09 / Checkpoint C7 — WireGuard Responder Configuration (Node: ISP-LAB)
# Underlay : 2001:db8:30:1::1/64 | Loopback: 2001:db8:ffff::1/128
# Overlay  : fd42:73:7::2/128 on wg-lab (MTU 1420, UDP Listen Port 51820)
# Usage    : bash configure-isplab.sh
# ==============================================================================

WG_DIR="/etc/wireguard/c7"
WG_IFACE="wg-lab"
LISTEN_PORT="51820"
LOCAL_TUN_IP="fd42:73:7::2/128"
PEER_TUN_IP="fd42:73:7::1/128"
HOST1_PUBKEY="J3BUlbn7CF4uUzf9PkO3FKcm8Tfy0SibDpRzVIuWalc="

echo "[ISP-LAB] Preparing ${WG_DIR} and local Curve25519 keypair..."
install -d -m 700 "$WG_DIR"
umask 077

if [[ ! -s "${WG_DIR}/private" ]]; then
    wg genkey | tee "${WG_DIR}/private" | wg pubkey > "${WG_DIR}/public"
else
    wg pubkey < "${WG_DIR}/private" > "${WG_DIR}/public"
fi
chmod 600 "${WG_DIR}/private"

# Store Host-1's public key (replace if regenerating keys from scratch)
if [[ ! -s "${WG_DIR}/peer.pub" ]]; then
    printf '%s\n' "$HOST1_PUBKEY" > "${WG_DIR}/peer.pub"
fi
chmod 644 "${WG_DIR}/peer.pub"

echo "[ISP-LAB] Writing non-systemd startup script ${WG_DIR}/up.sh..."
cat <<EOF > "${WG_DIR}/up.sh"
#!/bin/sh
[ -f /root/configure-ipv6.sh ] && bash /root/configure-ipv6.sh >/dev/null 2>&1
ip link del ${WG_IFACE} >/dev/null 2>&1 || true
ip link add ${WG_IFACE} type wireguard
ip -6 addr add ${LOCAL_TUN_IP} dev ${WG_IFACE}
wg set ${WG_IFACE} \\
    listen-port ${LISTEN_PORT} \\
    private-key ${WG_DIR}/private \\
    peer "\$(cat ${WG_DIR}/peer.pub)" \\
    allowed-ips ${PEER_TUN_IP}
ip link set ${WG_IFACE} mtu 1420 up
ip -6 route replace ${PEER_TUN_IP} dev ${WG_IFACE}
EOF
chmod 700 "${WG_DIR}/up.sh"

grep -q "${WG_DIR}/up.sh" /root/.bashrc 2>/dev/null || echo "${WG_DIR}/up.sh" >> /root/.bashrc

echo "[ISP-LAB] Bringing up ${WG_IFACE} on UDP port ${LISTEN_PORT}..."
"${WG_DIR}/up.sh"
wg show "$WG_IFACE"
