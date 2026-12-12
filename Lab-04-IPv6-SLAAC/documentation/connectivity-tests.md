# Lab 04 – Connectivity Tests and Results

## 1. Purpose of the Tests

Three IPv6 connectivity tests were recorded:

1. CL to R2's host-facing interface, `2001:db8:10:2::1`, to verify local-LAN reachability.
2. CL to H1, `2001:db8:10:3::2`, to verify access to a different IPv6 /64 using the RA-learned default router.
3. H2 to the ISP-LAB loopback, `2001:db8:ffff::1`, to confirm that the original statically addressed control host remains connected.

CL is the SLAAC client. H2 is a separate static control host; its test does not represent a second SLAAC client.

## 2. Understand the Ping Command

```bash
ping -6 -c 3 <destination-IPv6-address>
```

| Part | Explanation |
|---|---|
| `ping` | Sends ICMP Echo Request messages and waits for Echo Reply messages. |
| `-6` | Uses IPv6. |
| `-c 3` | Sends three requests, then stops. |
| Destination | The IPv6 address being tested. |

The summary reports the number of packets transmitted, received and lost, followed by round-trip time (RTT) statistics. Linux displays the IPv6 Hop Limit in the ping reply line using the field name `ttl`.

## 3. Test 1 – CL to R2 (Local LAN)

### Command

```bash
ping -6 -c 3 2001:db8:10:2::1
```

### Evidence

![CL-to-R2 local IPv6 ping](../screenshots/09-cl-to-r2-ping.png)

### Observed result

- Destination: `2001:db8:10:2::1` (R2 eth1).
- Three replies were received; each reply reported `64 bytes`.
- Sequence numbers: `icmp_seq=1`, `icmp_seq=2`, and `icmp_seq=3`.
- Reply Hop Limit shown by ping: `64`.
- Packet summary: 3 transmitted, 3 received, 0% packet loss.
- RTT min/average/max/mdev: `1.420 / 15.196 / 41.996 / 18.952 ms`.

R2's address is in the same `2001:db8:10:2::/64` as CL. The client reaches R2 directly through SW1. This test confirms local IPv6 reachability and Neighbor Discovery on the client LAN. It does not by itself prove that the default route or remote routing is operational.

The first response was slower than the later responses, which increased the average RTT. This is a measurement from the earlier virtual-machine run, not a fixed property of the local network.

## 4. Test 2 – CL to H1 (Routed Remote Network)

### Command

```bash
ping -6 -c 3 2001:db8:10:3::2
```

### Evidence

![New full-resolution CL-to-H1 ping output, captured 11 December 2026](../screenshots/13-cl-to-h1-ping-dec-11.webp)

### Observed result

- Destination: `2001:db8:10:3::2` (H1).
- Three replies were received; each reply reported `64 bytes`.
- Sequence numbers: `icmp_seq=1`, `icmp_seq=2`, and `icmp_seq=3`.
- Reply Hop Limit shown by ping: `62`.
- Packet summary: 3 transmitted, 3 received, 0% packet loss.
- RTT min/average/max/mdev: `2.512 / 7.718 / 17.583 / 6.978 ms`.

H1 belongs to `2001:db8:10:3::/64`, while CL belongs to `2001:db8:10:2::/64`. Since H1 is outside CL's directly connected network, CL sends the packet to its default router. The observed default route is:

```text
default via fe80::42:e9ff:feb0:6301 dev ens3 proto ra
```

The packet is then forwarded through the existing OSPFv3 network. The three successful replies confirm end-to-end IPv6 reachability to a remote prefix using the RA-learned default router.

The reply Hop Limit of 62 is consistent with the routed return path in this topology. It is an observed value, not a stand-alone route trace. RTT values are specific to this virtual-lab run and may vary.

## 5. Test 3 – H2 to ISP-LAB (Static Control Host)

H2 is not the SLAAC client. It remains configured statically with `2001:db8:10:2::10/64` on interface `eth0`.

### Command

```bash
ping -6 -c 3 2001:db8:ffff::1
```

### Evidence

![New H2 IPv6 interface and ISP-LAB ping output, captured 11 December 2026](../screenshots/14-h2-ipv6-and-isp-ping-dec-11.webp)

### Observed result

- H2 interface `eth0`: `2001:db8:10:2::10/64`.
- Destination: ISP-LAB loopback `2001:db8:ffff::1`.
- Three replies were received; each reply reported `64 bytes`.
- Sequence numbers: `icmp_seq=1`, `icmp_seq=2`, and `icmp_seq=3`.
- Reply Hop Limit shown by ping: `62`.
- Packet summary: 3 transmitted, 3 received, 0% packet loss.
- RTT min/average/max/mdev: `0.991 / 1.791 / 2.451 / 0.604 ms`.

This is a control-host verification. It shows that H2's static IPv6 configuration and external reachability remained functional after SW1 and the new SLAAC client were added. It does not test SLAAC on H2.

## 6. Comparison of the Three Tests

| Test | Destination | Replies | Packet loss | RTT min / avg / max / mdev |
|---|---|---:|---:|---|
| CL → R2 | `2001:db8:10:2::1` | 3/3 | 0% | 1.420 / 15.196 / 41.996 / 18.952 ms |
| CL → H1 | `2001:db8:10:3::2` | 3/3 | 0% | 2.512 / 7.718 / 17.583 / 6.978 ms |
| H2 → ISP-LAB | `2001:db8:ffff::1` | 3/3 | 0% | 0.991 / 1.791 / 2.451 / 0.604 ms |

The CL-to-R2 result comes from an earlier capture; the CL-to-H1 and H2-to-ISP-LAB results are from the 11 December 2026 captures. These RTT measurements were not recorded simultaneously and should not be compared as though they were measured under identical conditions.

## 7. Relation to the SLAAC and RA Evidence

The connectivity tests complement the protocol evidence captured in Wireshark:

- The RA capture shows that R2 advertised `2001:db8:10:2::/64`.
- The Prefix Information Option had the L and A flags set (`0xC0`).
- CL generated its global IPv6 address from the advertised prefix.
- CL's routing table showed a default route with `proto ra`.
- CL to R2 confirms local-LAN reachability.
- CL to H1 confirms reachability beyond the local LAN using the learned default router and existing OSPFv3 routing.
- H2 to ISP-LAB independently confirms that the static control host retained external IPv6 connectivity.

For the captured packet fields and lifetimes, see the [implementation guide](implementation-guide.md) and the original [Wireshark PCAPNG capture](../wireshark/SLAAC-Router-Advertisement.pcapng).

## 8. Conclusion

All three recorded connectivity tests succeeded with 0% packet loss. The CL-to-R2 test verifies local IPv6 reachability. The CL-to-H1 test provides the main end-to-end check that the SLAAC client can use the RA-learned default router to reach a remote IPv6 prefix through the existing OSPFv3 network. The H2-to-ISP-LAB test is an independent control-host check showing that static IPv6 connectivity remained operational.

These tests verify the normal SLAAC configuration used in this laboratory run. The separate Router Lifetime = 0 experiment and persistence validation remain pending.
