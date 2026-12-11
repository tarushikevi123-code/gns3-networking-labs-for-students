# Lab Environment

| Component | Software / setting |
|---|---|
| Network simulator | GNS3 |
| Virtualization | QEMU |
| Server OS | Debian 12 |
| Client OS | Debian 12 |
| DHCPv6 server | Kea 2.2.0 |
| DHCPv6 client | ISC DHCP client 4.4.3-P1 |
| Router software | FRRouting (existing Lab 02/04 nodes) |
| Packet analyzer | Wireshark |
| Server LAN interface | `ens3` |
| Client LAN interface | `ens3` |

A temporary GNS3 NAT connection was used on the DHCP6 server to obtain Debian packages because the isolated ISP-LAB network does not provide public Internet access. The DHCPv6 service itself uses the client-LAN interface `ens3`.
