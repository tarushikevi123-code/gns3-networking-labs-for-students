#!/bin/sh
# Host-1 WireGuard C7 startup.
# Generate /etc/wireguard/c7/private locally and keep it root-only.
# Store ISP-LAB's public key in /etc/wireguard/c7/peer.pub.

[ -f /root/configure-ipv6.sh ] && bash /root/configure-ipv6.sh >/dev/null 2>&1

ip link del wg-lab >/dev/null 2>&1 || true
ip link add wg-lab type wireguard
ip -6 addr add fd42:73:7::1/128 dev wg-lab

wg set wg-lab private-key /etc/wireguard/c7/private \
    peer "$(cat /etc/wireguard/c7/peer.pub)" \
    allowed-ips fd42:73:7::2/128 \
    endpoint '[2001:db8:ffff::1]:51820'

ip link set wg-lab mtu 1420 up
ip -6 route replace fd42:73:7::2/128 dev wg-lab metric 1024
ip -6 route replace unreachable fd42:73:7::/64 metric 2048
