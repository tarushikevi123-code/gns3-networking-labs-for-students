#!/bin/sh
# CL Debian 12 SLAAC client preparation.
# Run as root. The QEMU interface name observed in this lab is ens3.
set -eu

ip link set ens3 up

sysctl -w net.ipv6.conf.all.forwarding=0
sysctl -w net.ipv6.conf.ens3.accept_ra=1
sysctl -w net.ipv6.conf.ens3.autoconf=1

# Verification (run manually after the RA is received):
# ip -br -6 addr
# ip -6 route
# ip -6 route show default
