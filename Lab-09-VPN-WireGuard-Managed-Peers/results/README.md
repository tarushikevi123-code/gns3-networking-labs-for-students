# Results – Checkpoint C7

## Verified results

| Test | Result |
|---|---|
| OSPFv3 baseline | R2 adjacencies to R1 and R4 were verified Full |
| Underlay reachability | Host-1 reached ISP-LAB loopback `2001:db8:ffff::1` |
| WireGuard handshake | Authenticated peer handshake verified |
| Overlay reachability | 3/3 ICMPv6 replies, 0% packet loss |
| Overlay reply TTL | 64 |
| Encrypted transfer counters | Non-zero sent and received bytes |
| Outer capture | UDP/51820 datagrams, 144 bytes |
| Inner capture | ICMPv6 packets, 64 bytes |
| Controlled failure | Overlay blocked when `wg-lab` was down |
| Underlay independence | ISP-LAB and FILE remained reachable |
| Restart persistence | Original public key and tunnel were restored |

## Interpretation

The physical interface capture showed encrypted UDP traffic between the underlay endpoints. The tunnel-interface capture showed the corresponding inner ICMPv6 packets between `fd42:73:7::1` and `fd42:73:7::2`.

The unreachable overlay-prefix route prevented traffic from falling back to the ordinary IPv6 default route while the tunnel was down. The startup script restored the tunnel without regenerating the peer key pair.

## Optional comparison

The Tailscale/Headscale managed-peer comparison was not run because no instructor-hosted coordination server or relay infrastructure was provided.
