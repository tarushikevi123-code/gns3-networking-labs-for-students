# Lab 04 – Verification Record

## 1. Client and SLAAC Addressing

- Client OS: Debian GNU/Linux 12 (Bookworm).
- Client interface: `ens3`.
- Observed global SLAAC address: `2001:db8:10:2:ea7:b4ff:fe2c:0/64`.
- Observed link-local address: `fe80::ea7:b4ff:fe2c:0/64`.
- Observed default route: `default via fe80::42:e9ff:feb0:6301 dev ens3 proto ra`.
- DHCPv6 was not used to assign CL's global address.

## 2. Router Advertisement Capture

- File: `wireshark/SLAAC-Router-Advertisement.pcapng`.
- Captured Router Advertisement packets: 17.
- Captured packet size: 110 bytes each.
- Wireshark filter: `icmpv6.type == 134`.
- RA source: `fe80::42:e9ff:feb0:6301`.
- RA destination: `ff02::1`.
- IPv6 Hop Limit: `255`.
- ICMPv6 Type / Code: `134 / 0`.
- Current Hop Limit advertised: `64`.
- Router Lifetime: `30 seconds`.
- Prefix: `2001:db8:10:2::/64`.
- Prefix Information flags: `0xC0` (L=1, A=1).
- Valid Lifetime: `2,592,000 seconds` (30 days).
- Preferred Lifetime: `604,800 seconds` (7 days).

## 3. Connectivity Tests

| Test | Observed result | RTT min / avg / max / mdev |
|---|---|---|
| CL → R2 `2001:db8:10:2::1` | 3/3 replies, 0% loss | Earlier capture: 1.420 / 15.196 / 41.996 / 18.952 ms |
| CL → H1 `2001:db8:10:3::2` | 3/3 replies, 0% loss | 11 Dec 2026 capture: 2.512 / 7.718 / 17.583 / 6.978 ms |
| H2 → ISP-LAB `2001:db8:ffff::1` | 3/3 replies, 0% loss | 11 Dec 2026 capture: 0.991 / 1.791 / 2.451 / 0.604 ms |

### H2 Control-Host Evidence

- H2 interface: `eth0`.
- H2 static IPv6 address: `2001:db8:10:2::10/64`.
- Test target: ISP-LAB loopback `2001:db8:ffff::1`.
- Result: 3 packets transmitted, 3 received, 0% packet loss.
- Screenshot: `screenshots/14-h2-ipv6-and-isp-ping-dec-11.webp`.

The CL-to-R2 result belongs to an earlier run. The CL-to-H1 and H2-to-ISP-LAB results were captured on 11 December 2026. Their RTT figures are observations from separate virtual-lab runs, not directly comparable measurements.

## 4. Configuration Evidence

- R2 FRRouting configuration: `configurations/R2/frr.conf`.
- CL preparation script: `configurations/CL/slaac-client.sh`.
- Wireshark PCAPNG: `wireshark/SLAAC-Router-Advertisement.pcapng`.
- New full-resolution CL-to-H1 evidence: `screenshots/13-cl-to-h1-ping-dec-11.webp`.
- New full-resolution H2 control-host evidence: `screenshots/14-h2-ipv6-and-isp-ping-dec-11.webp`.

## 5. Pending Validation

These tasks have not been verified by the supplied evidence and must not be reported as completed:

- Router Lifetime = 0 test while keeping the PIO Autonomous flag enabled; capture the RA and verify the client's address/default-route behaviour.
- Controlled restart/persistence verification for R2 FRR and CL interface/sysctl configuration.
- Native GNS3 project export and re-open test, if required for submission.
