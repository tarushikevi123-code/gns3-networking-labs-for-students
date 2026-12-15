# Topology

Start from a copy of the saved C6 GNS3 project. C7 may also be used, but the WireGuard tunnel is not required for this elective. Connect the new Debian 12 QEMU guest MON to SW2 and use RES for DNS.

![Lab 09 observability topology](topology.png)

## Important service-LAN addresses

- R2 gateway: `2001:db8:10:2::1/64`
- RES: `2001:db8:10:2::54/64`
- FILE: `2001:db8:10:2::60/64`
- Web VIP: `2001:db8:10:2::70/64`
- MON: `2001:db8:10:2::80/64`

The service LAN is `2001:db8:10:2::/64`. New static servers on SW2 use /64 and gateway `2001:db8:10:2::1`.
