# Screenshots and Evidence Index

This index distinguishes evidence already captured during the practical session from evidence that still needs to be captured. The image files themselves must be added to this directory before final submission.

## Evidence captured

| File to upload | Evidence visible in the conversation | Status |
|---|---|---|
| `02-dhcp6-static-address.webp` | DHCP6 `ens3` UP with `2001:db8:10:2::20/64` and the RA-learned/default route in the IPv6 route table | Captured; file upload pending |
| `03-kea-service-running.webp` | Kea 2.2.0 startup log showing it listening on `ens3`, loading `2001:db8:10:2::/64`, and starting successfully | Captured; file upload pending |
| `04-kea-config-validation.webp` | Successful `kea-dhcp6 -t /etc/kea/kea-dhcp6.conf` output with the configured subnet and lifetimes | Captured; file upload pending |
| `05-cl-first-reservation.webp` | Initial Solicit/Advertise/Request/Reply client output; IA Address `2001:db8:10:2::120`; both DHCPv6 and SLAAC addresses shown on CL | Captured; file upload pending |
| `06-cl-after-reboot.webp` | Post-reboot Confirm/Reply; Kea returns Success and CL binds the same `::120` reservation while retaining SLAAC | Captured; file upload pending |
| `07-wireshark-renew-reply.webp` | Wireshark packet list with DHCPv6 Renew and Reply; Client Identifier and IA Address `2001:db8:10:2::120` visible in the Info column | Captured; file upload pending |
| `09-h1-to-h2-connectivity.webp` | Host-1 to H2 ping: 3 packets received, 0% packet loss | Captured; file upload pending |

## Evidence still needed

| File to capture | Required evidence |
|---|---|
| `01-topology-dhcpv6.webp` | Final GNS3 topology showing DHCP6 connected to the same client-LAN switch as R2, H2 and CL |
| `08-wireshark-duid-iaaddr.webp` | Wireshark Reply packet selected, with DHCPv6 expanded to show Client Identifier (DUID), IA_NA and IA Address `2001:db8:10:2::120` |
| `../wireshark/DHCPv6-Reservation.pcapng` | Native Wireshark capture file saved from the CL-to-Switch1 link |

## Notes

- The currently available screenshots were shared in the conversation, but have **not yet been uploaded as image files to this GitHub directory**.
- The existing Wireshark screenshot shows Renew and Reply packets. It is valid packet-list evidence, but it does not replace the expanded protocol-tree screenshot or the native `.pcapng` capture.
- Use the exact filenames above when adding the images so the documentation and evidence index remain consistent.
