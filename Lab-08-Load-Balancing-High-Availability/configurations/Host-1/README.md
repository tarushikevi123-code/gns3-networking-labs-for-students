#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Lab 08 / Checkpoint C6 — Client & Verification Script (Node: Host-1 / H1)
# Node:
#   Host-1 (2001:db8:10:3::2/64) : Docker client container (non-systemd)
# Role:
#   - Configures IPv6 underlay (2001:db8:10:3::2/64, gw 2001:db8:10:3::1)
#   - Points DNS resolver to RES (2001:db8:10:2::54) for DNSSEC validation
#   - Verifies web.campus.test -> VIP 2001:db8:10:2::70 round-robin delivery
#   - Supports continuous 1s VIP polling (--monitor) for VRRPv3 failover tests
# Usage:
#   bash configure-host1.sh            # Configure client & run C6 verification
#   bash configure-host1.sh --monitor  # Continuous 1s polling during LB failover
# ==============================================================================

IFACE="eth0"
HOST_IP="2001:db8:10:3::2/64"
GATEWAY="2001:db8:10:3::1"
RES_ADDR="2001:db8:10:2::54"
VIP_HOST="web.campus.test"
VIP_ADDR="2001:db8:10:2::70"

configure_network() {
    echo "[Host-1] Configuring IPv6 address ${HOST_IP} and gateway ${GATEWAY}..."
    sysctl -w net.ipv6.conf.all.disable_ipv6=0 >/dev/null
    sysctl -w net.ipv6.conf.default.disable_ipv6=0 >/dev/null
    ip link set dev "$IFACE" up
    ip -6 addr replace "$HOST_IP" dev "$IFACE"
    ip -6 route replace default via "$GATEWAY" dev "$IFACE"

    echo "[Host-1] Configuring DNS resolver (${RES_ADDR}) in /etc/resolv.conf..."
    printf "nameserver %s\n" "$RES_ADDR" > /etc/resolv.conf

    # Persist IPv6 setup in /root/configure-ipv6.sh for container restarts
    cat <<EOF > /root/configure-ipv6.sh
#!/bin/sh
sysctl -w net.ipv6.conf.all.disable_ipv6=0 >/dev/null
sysctl -w net.ipv6.conf.default.disable_ipv6=0 >/dev/null
ip link set dev ${IFACE} up
ip -6 addr replace ${HOST_IP} dev ${IFACE}
ip -6 route replace default via ${GATEWAY} dev ${IFACE}
printf "nameserver %s\n" "${RES_ADDR}" > /etc/resolv.conf
EOF
    chmod 755 /root/configure-ipv6.sh
    grep -q '/root/configure-ipv6.sh' /root/.bashrc 2>/dev/null || echo 'bash /root/configure-ipv6.sh' >> /root/.bashrc
}

verify_c6() {
    echo "[Host-1] 1. Checking DNSSEC resolution for ${VIP_HOST}..."
    dig -6 "@${RES_ADDR}" "${VIP_HOST}" AAAA +dnssec | grep -E 'status:|flags:|'"${VIP_ADDR}"

    echo "[Host-1] 2. Testing HAProxy round-robin distribution (10 requests to http://${VIP_HOST}/)..."
    for i in $(seq 1 10); do
        printf "Request %02d -> %s" "$i" "$(curl -fsS -m 2 "http://${VIP_HOST}/")"
    done

    echo "[Host-1] 3. Checking C5 HTTPS/WebDAV coexistence (https://file.campus.test/dav/proof.txt)..."
    if [[ -f "${HOME}/file.crt" ]]; then
        echo "Run manually when prompted for password: curl --cacert ~/file.crt -u reader --fail https://file.campus.test/dav/proof.txt"
    else
        echo "Note: ~/file.crt not found on Host-1; copy file.crt from FILE to run the C5 WebDAV check."
    fi
}

monitor_vip() {
    echo "[Host-1] Starting continuous 1s VIP polling on http://${VIP_HOST}/ (Ctrl+C to stop)..."
    while true; do
        printf '%s ' "$(date +%H:%M:%S)"
        curl -fsS -m 1 "http://${VIP_HOST}/" || echo "DOWN"
        sleep 1
    done
}

configure_network

if [[ "${1:-}" == "--monitor" ]]; then
    monitor_vip
else
    verify_c6
fi
