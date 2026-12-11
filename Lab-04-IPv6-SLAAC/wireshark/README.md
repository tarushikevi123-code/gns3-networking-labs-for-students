# Wireshark Captures

The original capture is committed here as `SLAAC-Router-Advertisement.pcapng`.

- Captured packets: 17.
- All captured packets are ICMPv6 Router Advertisements (Type 134).
- Capture display filter: `icmpv6.type == 134`.
- RA source: R2 eth1 link-local address `fe80::42:e9ff:feb0:6301`.
- RA destination: `ff02::1`.
- Advertised prefix: `2001:db8:10:2::/64`.
- Prefix flags: `0xC0` (L=1, A=1).
- Router Lifetime: 30 seconds.

A separate Router Lifetime = 0 capture will be added after that experiment is performed.
