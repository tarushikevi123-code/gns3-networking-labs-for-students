# Wireshark Captures

## Capture point

The DHCPv6 capture was taken on the Ethernet link between CL-Debian-12-1 (`ens3`) and Switch1 (Ethernet2).

## Display filter

```text
udp.port == 546 || udp.port == 547
```

## Observed packet evidence

The saved live capture screenshot showed DHCPv6 Renew and Reply packets. The packet list displayed:

- Client Identifier (DUID): `0001000132af28870ca7b42c0000`
- IA Address: `2001:db8:10:2::120`
- Client-to-server UDP port: 546
- Server-to-client UDP port: 547

The initial allocation and post-reboot Confirm/Reply were also verified in the ISC DHCP client terminal output.

Save the native capture as `DHCPv6-Reservation.pcapng` in this directory. The capture file itself has not yet been committed.
