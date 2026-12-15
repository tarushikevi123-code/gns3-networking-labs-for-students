#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Lab 07 / Checkpoint C6 — Unified IPv6 DNS & DNSSEC Configuration Script
# Nodes:
#   NS     (2001:db8:10:2::53) : Authoritative BIND9 primary + DNSSEC signing
#   RES    (2001:db8:10:2::54) : Validating Unbound recursive resolver
#   Host-1 (2001:db8:10:3::2)  : Client resolver & DNSSEC verification
# Usage:
#   bash configure-dns.sh [ns|res|client]
# ==============================================================================

VIP_ADDR="2001:db8:10:2::70"
NS_ADDR="2001:db8:10:2::53"
RES_ADDR="2001:db8:10:2::54"
DOMAIN="campus.test"

detect_role() {
    if [[ $# -ge 1 ]]; then
        echo "${1,,}"
        return
    fi

    local host ip_list
    host="$(hostname | tr '[:upper:]' '[:lower:]')"
    ip_list="$(ip -6 addr show scope global 2>/dev/null || true)"

    if [[ "$host" == "ns" ]] || grep -q "$NS_ADDR" <<<"$ip_list"; then
        echo "ns"
    elif [[ "$host" == "res" ]] || grep -q "$RES_ADDR" <<<"$ip_list"; then
        echo "res"
    else
        echo "client"
    fi
}

configure_ns() {
    echo "[NS] Configuring authoritative zone ${DOMAIN} on ${NS_ADDR}..."
    cd /etc/bind

    # Ensure primary signed zone declaration exists in named.conf.local
    if ! grep -q "zone \"${DOMAIN}\"" /etc/bind/named.conf.local 2>/dev/null; then
        cat <<EOF >> /etc/bind/named.conf.local

zone "${DOMAIN}" {
    type primary;
    file "/etc/bind/campus.signed";
};
EOF
    fi

    # Locate existing unsigned zone file or create baseline zone
    local zfile
    if [[ -f /etc/bind/campus ]]; then
        zfile="/etc/bind/campus"
    else
        zfile="$(ls -1 /etc/bind/*campus* 2>/dev/null | grep -vE '\.(signed|jbk|jnl)$' | head -n1 || true)"
    fi

    if [[ -z "$zfile" ]]; then
        zfile="/etc/bind/campus"
        cat <<EOF > "$zfile"
\$TTL 300
@       IN  SOA ns.${DOMAIN}. admin.${DOMAIN}. (
                2026121501  ; Serial
                3600        ; Refresh
                900         ; Retry
                604800      ; Expire
                300 )       ; Negative Cache TTL

@       IN  NS      ns.${DOMAIN}.

ns      IN  AAAA    ${NS_ADDR}
res     IN  AAAA    ${RES_ADDR}
file    IN  AAAA    2001:db8:10:2::60
h2      IN  AAAA    2001:db8:10:2::10
h1      IN  AAAA    2001:db8:10:3::2
EOF
    fi

    # Publish the HAProxy/Keepalived Virtual IP (web.campus.test)
    if ! grep -qE '^web[[:space:]]+IN[[:space:]]+AAAA' "$zfile"; then
        printf "web     IN  AAAA    %s\n" "$VIP_ADDR" >> "$zfile"
    fi

    # Increment SOA serial, re-sign with DNSSEC, and reload BIND9
    dnssec-signzone -A -N INCREMENT -o "$DOMAIN" -f /etc/bind/campus.signed -t "$zfile"
    rndc reload

    echo "[NS] Verifying local authoritative resolution:"
    dig -6 @"$NS_ADDR" "web.${DOMAIN}" AAAA +short
}

configure_res() {
    echo "[RES] Configuring Unbound stub/DNSSEC validation on ${RES_ADDR}..."

    if [[ -d /etc/unbound/unbound.conf.d ]]; then
        cat <<EOF > /etc/unbound/unbound.conf.d/campus.conf
server:
    interface: ::0
    access-control: 2001:db8:10::/48 allow
    do-ip6: yes
    do-ip4: no
    trust-anchor-file: "/var/lib/unbound/${DOMAIN}.key"

remote-control:
    control-enable: yes

stub-zone:
    name: "${DOMAIN}"
    stub-addr: ${NS_ADDR}
EOF
    fi

    # Flush cached NXDOMAIN records for campus.test and validate DNSSEC chain
    unbound-control reload 2>/dev/null || true
    unbound-control flush_zone "$DOMAIN"

    echo "[RES] Verifying DNSSEC AD flag and VIP record:"
    dig -6 @"$RES_ADDR" "web.${DOMAIN}" AAAA +dnssec | grep -E 'status:|flags:|'"$VIP_ADDR"
}

configure_client() {
    echo "[Client] Pointing /etc/resolv.conf to ${RES_ADDR}..."
    printf "nameserver %s\n" "$RES_ADDR" > /etc/resolv.conf

    echo "[Client] Verifying end-to-end DNSSEC resolution for web.${DOMAIN}:"
    dig -6 @"$RES_ADDR" "web.${DOMAIN}" AAAA +dnssec | grep -E 'status:|flags:|'"$VIP_ADDR"
}

ROLE="$(detect_role "$@")"
case "$ROLE" in
    ns)     configure_ns ;;
    res)    configure_res ;;
    client) configure_client ;;
    *)
        echo "Usage: $0 [ns|res|client]" >&2
        exit 1
        ;;
esac
