# Lab 04 – Connectivity Tests and Results

## 1. Purpose of the Tests

Two IPv6 ping tests were performed from the Debian 12 SLAAC client (CL):

1. CL to R2's host-facing interface, `2001:db8:10:2::1`.
2. CL to H1, `2001:db8:10:3::2`, which is in a different IPv6 /64 network.

The tests are deliberately different. The first confirms local IPv6 communication on the SLAAC LAN. The second confirms that CL can use the default router learned through Router Advertisement to reach a remote network routed by the existing OSPFv3 topology.

## 2. Understand the Ping Command

The command used in both tests is:

```bash
ping -6 -c 3 <destination-IPv6-address>
```

| Part | Explanation |
|---|---|
| `ping` | Sends ICMP Echo Request messages and waits for ICMP Echo Reply messages. |
| `-6` | Uses IPv6. |
| `-c 3` | Sends three Echo Requests, then stops. |
| Destination | The IPv6 address being tested. |

For a successful test, the reply lines show that each Echo Request received an Echo Reply. The summary reports the number transmitted, received and lost, followed by round-trip time statistics.

## 3. Test 1 – CL to R2

### Command

```bash
ping -6 -c 3 2001:db8:10:2::1
```

### Screenshot

![Successful IPv6 ping from CL to R2](../screenshots/09-cl-to-r2-ping.png)

### Observed output

- Destination: `2001:db8:10:2::1` (R2 eth1).
- Three replies were received.
- Each reply contained `64 bytes`.
- Sequence numbers: `icmp_seq=1`, `icmp_seq=2`, `icmp_seq=3`.
- Reported TTL/Hop Limit values: `64` for all three replies.
- Packet summary: 3 transmitted, 3 received, 0% packet loss.
- Reported RTT: min `1.420 ms`, average `15.196 ms`, max `41.996 ms`, mdev `18.952 ms`.

### Explain each part of the output

**Destination address:** `2001:db8:10:2::1` is R2's interface on the same /64 LAN as CL. CL reaches R2 directly through SW1. This test checks the local link, IPv6 Neighbor Discovery and IP-layer reachability.

**64 bytes:** This is the data size reported by the Linux ping utility for each Echo Reply. It is not the complete Ethernet frame size.

**icmp_seq:** The sequence number identifies each probe/reply pair. Since `-c 3` was used, the test sends three probes numbered 1 to 3.

**ttl=64:** The Linux ping output labels the field `ttl`; for an IPv6 packet this corresponds to the IPv6 Hop Limit. The reply is from the directly connected R2 interface, so no additional IP router hop is expected between CL and R2.

**3 packets transmitted, 3 received:** All three probes got replies.

**0% packet loss:** None of the three test probes were lost.

**RTT min/avg/max/mdev:** These are the minimum, average and maximum round-trip times, plus the mean deviation reported by ping. The first response was much slower than the next two, which is why the average (`15.196 ms`) is higher than the later response times. Initial address resolution or virtual-machine scheduling can contribute to a slower first sample.

### What this test proves

The client can reach R2 on the local host LAN using its SLAAC-configured IPv6 interface. It is a local-link test; by itself, it does not prove that the default route or OSPFv3 path is working.

## 4. Test 2 – CL to H1 Through the Routed Network

### Command

```bash
ping -6 -c 3 2001:db8:10:3::2
```

### Screenshot

![Successful IPv6 ping from CL to H1](../screenshots/10-cl-to-h1-ping.png)

### Observed output

- Destination: `2001:db8:10:3::2` (H1).
- Three replies were received.
- Each reply contained `64 bytes`.
- Sequence numbers: `icmp_seq=1`, `icmp_seq=2`, `icmp_seq=3`.
- Reported TTL/Hop Limit values: `62` for all three replies.
- Packet summary: 3 transmitted, 3 received, 0% packet loss.
- Reported RTT: min `2.512 ms`, average `7.718 ms`, max `17.583 ms`, mdev `6.978 ms`.

### Why this test is more significant

H1 is not on CL's local network:

- CL belongs to `2001:db8:10:2::/64`.
- H1 belongs to `2001:db8:10:3::/64`.

Because the destination is outside CL's local /64, CL sends the packet to its default router. The default route was learned from R2's Router Advertisement:

```text
default via fe80::42:e9ff:feb0:6301 dev ens3 proto ra
```

The packet is then forwarded through the existing routed network (R2 to R1) to reach H1. The successful reply is consistent with the SLAAC client using the learned default router and with the existing OSPFv3 routing between the routers.

### Explain the output

**Destination address:** `2001:db8:10:3::2` is H1's IPv6 address on the R1-side host LAN.

**ttl=62:** The reply reached CL with a Hop Limit of 62. This is consistent with an initial Hop Limit of 64 being decremented by two router hops on the return path (H1 → R1 → R2 → CL, with the local CL segment not decrementing it). The reply's Hop Limit is evidence consistent with that path; the topology and routing configuration establish the expected path.

**3 transmitted, 3 received, 0% loss:** All three end-to-end test probes succeeded. This is evidence that CL can reach a remote IPv6 prefix, not just its directly connected router.

**RTT min/avg/max/mdev:** The minimum was `2.512 ms`, average `7.718 ms`, maximum `17.583 ms`, and reported mean deviation `6.978 ms`. These values describe round-trip latency in this particular virtual lab run; they are not fixed characteristics of IPv6 or OSPFv3.

### What this test proves

This is the end-to-end test of the SLAAC client. It demonstrates that:

1. CL has a usable global IPv6 address on its local /64.
2. CL has learned a default router through RA.
3. CL can send traffic to a destination outside its local /64.
4. The existing routed network can forward the traffic to H1 and return the replies.

## 5. Comparison of the Two CL Tests

| Measurement | CL → R2 | CL → H1 |
|---|---:|---:|
| Destination | `2001:db8:10:2::1` | `2001:db8:10:3::2` |
| Destination type | Local R2 interface | Remote host on another /64 |
| Replies | 3 of 3 | 3 of 3 |
| Packet loss | 0% | 0% |
| Reply Hop Limit shown by ping | 64 | 62 |
| Average RTT | 15.196 ms | 7.718 ms |
| Main purpose | Local IPv6/ND reachability | Default-router and routed reachability |

The average RTT in the first test is higher because its first response took 42.0 ms. This can happen in a virtualized environment and should not be interpreted as evidence that the local path is inherently slower than the routed path.

## 6. Relation to the SLAAC and RA Evidence

The successful pings complement, but do not replace, the protocol evidence captured in Wireshark.

- The RA capture shows that R2 advertised `2001:db8:10:2::/64`.
- The Prefix Information Option had the L and A flags set (`0xC0`).
- CL generated its global IPv6 address from the advertised prefix.
- CL's routing table showed a default route with `proto ra`.
- CL to R2 confirms local LAN reachability.
- CL to H1 confirms reachability beyond the local LAN using the learned default router and the existing OSPFv3 network.

For the actual packet fields and lifetimes, see [the implementation guide](implementation-guide.md) and the [original Wireshark capture](../wireshark/SLAAC-Router-Advertisement.pcapng).

## 7. Conclusion

Both CL connectivity tests succeeded with 0% packet loss. The first test verified communication between the SLAAC client and R2 on their shared LAN. The second verified communication from CL to H1 in a different IPv6 prefix, demonstrating that the client could use its RA-learned default route and the existing routed IPv6 network.

These results provide end-to-end evidence that the main SLAAC configuration was operational in this laboratory run.
