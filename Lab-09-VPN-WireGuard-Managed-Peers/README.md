# Lab 09 – VPN: WireGuard and Managed Peers

**University manual:** Laboratory 08 – Elective 1  
**Platform:** GNS3, Linux, WireGuard and tcpdump  
**Starting checkpoint:** C6  
**Completed checkpoint:** C7  
**Tunnel interface:** `wg-lab`  
**Tunnel transport:** IPv6 underlay, UDP port `51820`

## 1. Overview

This laboratory extends a copy of the existing C6 network with a point-to-point encrypted IPv6 overlay between Host-1 and ISP-LAB using WireGuard.

The original OSPFv3 network remains unchanged and carries only the encrypted UDP traffic between the two peers. The overlay addresses are not redistributed into OSPF, and no NAT is used.

The main objective is to prove that traffic actually traverses the encrypted tunnel rather than the ordinary routed IPv6 path.

## 2. Network Topology

The C6 topology is retained. Host-1 is the initiator peer inside the campus network, while ISP-LAB is the responder peer. The tunnel runs over the existing routed IPv6 underlay.

<img width="1247" height="775" alt="image" src="https://github.com/user-attachments/assets/3f6e6b69-9393-4f6a-92f4-c29f44357d42" />


The outer IPv6 path connects Host-1 to the ISP-LAB loopback. WireGuard carries the inner overlay traffic through the virtual interface `wg-lab`.

## 3. Addressing Plan

| Endpoint | Interface | IPv6 address | Purpose |
|---|---|---|---|
| Host-1 | `eth0` | `2001:db8:10:3::2/64` | Underlay |
| Host-1 | `wg-lab` | `fd42:73:7::1/128` | Overlay initiator |
| ISP-LAB | `eth0` | `2001:db8:30:1::1/64` | Underlay |
| ISP-LAB | `lo` | `2001:db8:ffff::1/128` | WireGuard endpoint |
| ISP-LAB | `wg-lab` | `fd42:73:7::2/128` | Overlay responder |

**Tunnel parameters:** MTU `1420`, ISP-LAB listening port UDP `51820`, Host-1 endpoint `[2001:db8:ffff::1]:51820`.

## 4. Implementation

- Verified the original OSPFv3 adjacencies and IPv6 underlay reachability before creating the tunnel.
- Installed `wireguard-tools` and generated one Curve25519 key pair on each peer.
- Exchanged only the public keys; each private key remained on its originating endpoint.
- Created the `wg-lab` interface and configured the peer-specific `AllowedIPs`.
- Added /128 host routes for the remote overlay address.
- Added an unreachable `fd42:73:7::/64` route on Host-1 with a higher metric to prevent unencrypted fallback when the tunnel is down.
- Added startup scripts to restore the tunnel and preserve the original keys after guest restart.

The configuration does not add the overlay prefix to OSPF and does not create a default route through WireGuard.

## 5. Verification and Results

Checkpoint C7 evidence demonstrates:

- Successful baseline underlay connectivity from Host-1 to ISP-LAB.
- A valid WireGuard handshake and non-zero encrypted transfer counters.
- Three successful overlay ICMPv6 replies with 0% packet loss.
- Simultaneous packet captures showing encrypted UDP/51820 traffic on `eth0` and inner ICMPv6 traffic on `wg-lab`.
- Controlled failure: overlay traffic is blocked when `wg-lab` is down, while the ordinary underlay and FILE connectivity remain available.
- Recovery and persistence after restarting the guest, without generating new key pairs.

The packet comparison recorded 144-byte UDP datagrams on the physical interface and 64-byte ICMPv6 packets on the tunnel interface. The inner overlay addresses and ICMP headers were not visible in the outer capture.

## 6. Repository Contents

- [Documentation](documentation/README.md) – C7 technical appendix and implementation notes.
- [Configurations](configurations/README.md) – peer scripts and public-key references.
- [Evidence](evidence/README.md) – screenshots and packet-capture evidence.
- [Results](results/README.md) – handshake, reachability, failure and persistence results.
- [Topology](topology/README.md) – underlay/overlay design and GNS3 project notes.

## 7. Optional Managed-Peer Comparison

The Tailscale/Headscale comparison from the university manual was not performed because no instructor-hosted coordination server or relay infrastructure was available in the isolated lab. The completed core exercise uses WireGuard directly with manually exchanged public keys.

## 8. GNS3 Project and Security

The project starts from a copy of C6 and is saved as Checkpoint C7. Keep each private key only on its originating peer. Do not upload private keys, `wg showconf` output, registration URLs, passwords or tokens. Public keys and the non-secret startup scripts may be shared.
