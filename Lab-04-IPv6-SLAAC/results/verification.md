# SLAAC verification record

## Verified in the observed run

- R2 sent ICMPv6 Router Advertisements on eth1.
- RA filter: `icmpv6.type == 134`.
- PCAPNG capture contains 17 Router Advertisement packets, 110 bytes each.
- RA source: `fe80::42:e9ff:feb0:6301`.
- RA destination: `ff02::1`.
- IPv6 Hop Limit: `255`.
- Router Lifetime: `30 seconds`.
- Prefix: `2001:db8:10:2::/64`.
- Prefix Length: `64`.
- Prefix flags: `0xC0` (L=1, A=1).
- Valid Lifetime: `2592000 seconds` (30 days).
- Preferred Lifetime: `604800 seconds` (7 days).
- CL observed SLAAC address: `2001:db8:10:2:ea7:b4ff:fe2c:0/64`.
- CL default route learned from RA: `default via fe80::42:e9ff:feb0:6301 dev ens3 proto ra` (R2's link-local next hop).
- CL ping to R2: 3/3 replies, 0% loss.
- CL ping to H1: 3/3 replies, 0% loss.
- H2 static address: `2001:db8:10:2::10/64` on `eth0`.
- H2 ping to ISP-LAB loopback `2001:db8:ffff::1`: 3/3 replies, 0% loss.

## Pending evidence and tests

- Router Lifetime = 0 experiment while A remains 1.
- Restart/persistence verification for R2 FRR, CL interface/sysctl settings, and SLAAC operation after reboot.
- Earlier nine screenshot files from the full-evidence ZIP still need to be extracted into the local repository and pushed.
- Final GNS3 project export, if required by the professor.
