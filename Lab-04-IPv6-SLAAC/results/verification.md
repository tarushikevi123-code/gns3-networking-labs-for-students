# Lab 04 – Verification Record

## 1. Client and SLAAC Addressing

- Client OS: Debian GNU/Linux 12 (Bookworm).
- Client interface: `ens3`.
- CL observed global SLAAC address: `2001:db8:10:2:ea7:b4ff:fe2c:0/64`.
- CL observed link-local address: `fe80::ea7:b4ff:fe2c:0/64`.
- CL default route: `default via fe80::42:e9ff:feb0:6301 dev ens3 proto ra`.

## 2. Router Advertisement Capture

- File: `wireshark/SLAAC-Router-Advertisement.pcapng`.
- Captured Router Advertisement packets: 17.
- Captured packet size: 110 bytes each.
- Wireshark filter: `icmpv6.type == 134`.
- RA source: `fe80::42:e9ff:feb0:6301`.
- RA destination: `ff02::1`.
- IPv6 Hop Limit: `255`.
- ICMPv6 Type: `134` (Router Advertisement).
- ICMPv6 Code: `0`.
- Current Hop Limit advertised: `64`.
- Router Lifetime: `30 seconds`.
- Prefix: `2001:db8:10:2::/64`.
- Prefix Length: `64`.
- Prefix Information flags: `0xC0` (L=1, A=1).
- Valid Lifetime: `2592000 seconds` (30 days).
- Preferred Lifetime: `604800 seconds` (7 days).

## 3. CL Connectivity Tests

| Test | Result | RTT min / avg / max / mdev |
|---|---|---|
| CL → R2 `2001:db8:10:2::1` | 3/3 replies, 0% loss | 1.420 / 15.196 / 41.996 / 18.952 ms |
| CL → H1 `2001:db8:10:3::2` | 3/3 replies, 0% loss | 2.512 / 7.718 / 17.583 / 6.978 ms |

The CL-to-R2 test verifies local IPv6 reachability on the client LAN. The CL-to-H1 test verifies that CL can reach a different /64 using the default router learned through RA and the existing OSPFv3 network.

## 4. H2 Static Control-Host Test

- H2 static address: `2001:db8:10:2::10/64` on `eth0`.
- H2 gateway: `2001:db8:10:2::1`.
- H2 to ISP-LAB loopback `2001:db8:ffff::1`: 3/3 replies, 0% packet loss.

## 5. Pending Tests

- Router Lifetime = 0 while the Prefix Information Autonomous flag remains set.
- Controlled restart/persistence verification for R2 FRR and CL interface/sysctl configuration.
- Final GNS3 project export, if required for submission.
