#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Lab 09 / Checkpoint C7 — WireGuard Initiator Configuration (Node: Host-1)
# Underlay : 2001:db8:10:3::2/64 (Gateway: 2001:db8:10:3::1)
# Overlay  : fd42:73:7::1/128 on wg-lab (MTU 1420)
# Endpoint : [2001:db8:ffff::1]:51820 (ISP-LAB)
# Usage    : bash configure-host1.sh
# ==============================================================================

WG_DIR="/etc/wireguard/c7"
WG_IFACE="wg-lab"
LOCAL_TUN_IP="fd42:73:7::1/128"
PEER_TUN_IP="fd42:73:7::2/128"
PEER_ENDPOINT="[2001:db8:ffff::1]:51820"
ISPLAB_PUBKEY="IT7lOd11c5Olot51SYTvgdJes1pVuxMNsmtg2A9dc18="

echo "[Host-1] Preparing ${WG_DIR} and local Curve25519 keypair..."
install -d -m 700 "$WG_DIR"
umask 077

if [[ ! -s "${WG_DIR}/private" ]]; then
    wg genkey | tee "${WG_DIR}/private" | wg pubkey > "${WG_DIR}/public"
else
    wg pubkey < "${WG_DIR}/private" > "${WG_DIR}/public"
fi
chmod 600 "${WG_DIR}/private"

# Store ISP-LAB's public key (replace if regenerating keys from scratch)
if [[ ! -s "${WG_DIR}/peer.pub" ]]; then
    printf '%s\n' "$ISPLAB_PUBKEY" > "${WG_DIR}/peer.pub"
fi
chmod 644 "${WG_DIR}/peer.pub"

echo "[Host-1] Writing non-systemd startup script ${WG_DIR}/up.sh..."
cat <<EOF > "${WG_DIR}/up.sh"
#!/bin/sh
[ -f /root/configure-ipv6.sh ] && bash /root/configure-ipv6.sh >/dev/null 2>&1
ip link del ${WG_IFACE} >/dev/null 2>&1 || true
ip link add ${WG_IFACE} type wireguard
ip -6 addr add ${LOCAL_TUN_IP} dev ${WG_IFACE}
wg set ${WG_IFACE} \\
    private-key ${WG_DIR}/private \\
    peer "\$(cat ${WG_DIR}/peer.pub)" \\
    allowed-ips ${PEER_TUN_IP} \\
    endpoint '${PEER_ENDPOINT}'
ip link set ${WG_IFACE} mtu 1420 up
ip -6 route replace ${PEER_TUN_IP} dev ${WG_IFACE} metric 1024
ip -6 route replace unreachable fd42:73:7::/64 metric 2048
EOF
chmod 700 "${WG_DIR}/up.sh"

grep -q "${WG_DIR}/up.sh" /root/.bashrc 2>/dev/null || echo "${WG_DIR}/up.sh" >> /root/.bashrc

echo "[Host-1] Bringing up ${WG_IFACE} and verifying overlay connectivity..."
"${WG_DIR}/up.sh"
wg show "$WG_IFACE"
ping -6 -c 3 fd42:73:7::2
