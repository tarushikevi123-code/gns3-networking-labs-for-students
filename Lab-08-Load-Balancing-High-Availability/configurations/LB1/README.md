#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Lab 08 / Checkpoint C6 — Primary Load Balancer Configuration (Node: LB-1)
# Node:
#   LB-1 (2001:db8:10:2::71/64) : Debian 12 QEMU guest (systemd)
# Role:
#   - HAProxy Layer-7 reverse proxy on VIP [2001:db8:10:2::70]:80 (roundrobin)
#   - Keepalived VRRPv3 MASTER (VRID 70, priority 150) holding VIP ::70/64
#   - Tracks HAProxy process health (weight -60) for automatic failover to LB-2
# Usage:
#   bash configure-lb1.sh
# ==============================================================================

IFACE="$(ip -o link show | awk -F': ' '$2 != "lo" && $2 !~ /^wg/ {print $2; exit}')"
NODE_IP="2001:db8:10:2::71/64"
GATEWAY="2001:db8:10:2::1"
RES_ADDR="2001:db8:10:2::54"
VIP_GLOBAL="2001:db8:10:2::70"
VIP_LL="fe80::66"
H2_BACKEND="2001:db8:10:2::10"
FILE_BACKEND="2001:db8:10:2::60"

echo "[LB-1] Configuring static IPv6 ${NODE_IP} on ${IFACE} (gw ${GATEWAY})..."
ip link set dev "$IFACE" up
ip -6 addr replace "$NODE_IP" dev "$IFACE"
ip -6 route replace default via "$GATEWAY" dev "$IFACE"
printf "nameserver %s\n" "$RES_ADDR" > /etc/resolv.conf

install -d -m 755 /etc/network/interfaces.d
grep -q 'interfaces.d' /etc/network/interfaces 2>/dev/null || echo 'source /etc/network/interfaces.d/*' >> /etc/network/interfaces
cat <<EOF > /etc/network/interfaces.d/60-lab-ipv6
auto ${IFACE}
iface ${IFACE} inet6 static
    address ${NODE_IP}
    gateway ${GATEWAY}
    dns-nameservers ${RES_ADDR}
EOF

echo "[LB-1] Enabling nonlocal IPv6 bind so HAProxy can bind the VRRP VIP..."
cat <<'EOF' > /etc/sysctl.d/99-haproxy-vip.conf
net.ipv6.conf.all.disable_ipv6 = 0
net.ipv6.conf.default.disable_ipv6 = 0
net.ipv6.ip_nonlocal_bind = 1
EOF
sysctl --system >/dev/null

echo "[LB-1] Writing /etc/haproxy/haproxy.cfg..."
cat <<EOF > /etc/haproxy/haproxy.cfg
global
    log /dev/log local0
    log /dev/log local1 notice
    chroot /var/lib/haproxy
    stats socket /run/haproxy/admin.sock mode 660 level admin
    stats timeout 30s
    user haproxy
    group haproxy
    daemon

defaults
    log     global
    mode    http
    option  httplog
    option  dontlognull
    timeout connect 3s
    timeout client  30s
    timeout server  30s

frontend http_vip
    bind [${VIP_GLOBAL}]:80
    default_backend web_backends

backend web_backends
    balance roundrobin
    option httpchk GET /
    http-check expect status 200
    server h2   [${H2_BACKEND}]:8081   check inter 2s fall 2 rise 2
    server file [${FILE_BACKEND}]:8081 check inter 2s fall 2 rise 2
EOF

haproxy -c -f /etc/haproxy/haproxy.cfg
systemctl enable --now haproxy
systemctl reload haproxy

echo "[LB-1] Writing /etc/keepalived/keepalived.conf (VRRPv3 MASTER, priority 150)..."
install -d -m 755 /etc/keepalived
cat <<EOF > /etc/keepalived/keepalived.conf
global_defs {
    router_id LB1_C6
    vrrp_skip_check_adv_addr
    script_user root
    enable_script_security
}

vrrp_script chk_haproxy {
    script "/usr/bin/pidof haproxy"
    interval 2
    weight -60
    fall 2
    rise 2
}

vrrp_instance VI_WEB {
    state MASTER
    interface ${IFACE}
    virtual_router_id 70
    priority 150
    advert_int 1
    version 3

    virtual_ipaddress {
        ${VIP_LL}/64
        ${VIP_GLOBAL}/64
    }

    track_script {
        chk_haproxy
    }
}
EOF

keepalived -t -f /etc/keepalived/keepalived.conf
systemctl enable --now keepalived
systemctl restart keepalived
sleep 2

echo "[LB-1] Verifying VIP ownership and service status:"
ip -6 addr show dev "$IFACE" | grep -E '2001:db8:10:2::70|2001:db8:10:2::71|fe80::66'
systemctl is-active haproxy keepalived
