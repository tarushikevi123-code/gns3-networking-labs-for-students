# Lab 04 – GNS3 Topology

![Full GNS3 SLAAC topology](01-slaac-topology.png)

The topology extends the existing IPv6 OSPFv3 network with a Layer 2 switch on R2's host-facing LAN. H2 remains a static IPv6 control host; CL is the Debian 12 SLAAC client.

## CL – Debian 12 SLAAC Client

- Interface: `ens3`
- Global IPv6 address: `2001:db8:10:2:ea7:b4ff:fe2c:0/64` (observed in this run)
- Link-local address: `fe80::ea7:b4ff:fe2c:0/64`
- Default gateway learned through RA: `fe80::42:e9ff:feb0:6301`
- Address configuration: SLAAC
- DHCPv6 address assignment: not used

These details are shown in text rather than Linux commands so the topology remains readable. The commands used for verification are documented in the [implementation guide](../documentation/implementation-guide.md).
