# Lab 04 – IPv6 Stateless Address Autoconfiguration (SLAAC)

## 1. Overview

This laboratory extends the IPv6 network from [Lab 02 – Dynamic IPv6 Routing with OSPFv3](../Lab-02-IPv6-OSPFv3/README.md). It demonstrates how a Debian 12 client can configure its own IPv6 global address using **Stateless Address Autoconfiguration (SLAAC)** after receiving a Router Advertisement (RA) from R2.

The new client, **CL-Debian12-1 (CL)**, is connected to the existing R2 host LAN through a Layer 2 switch. R2 advertises the prefix `2001:db8:10:2::/64`. CL forms an IPv6 address from this prefix and learns R2 as a default router from the RA. DHCPv6 is not used to assign CL's global address.

**Platform:** GNS3, QEMU, Debian 12, Linux, FRRouting 10.5.1 and Wireshark.

## 2. Topology

<img width="1188" height="797" alt="image" src="https://github.com/user-attachments/assets/ee62e8e3-6c3b-4816-829f-a8e3d80d1c6f" />


The experiment retains the existing R1–R2–R4–ISP-LAB OSPFv3 topology. The host-facing R2 interface is connected to SW1; H2 and the new CL client use separate switch ports.

| Connection | Interfaces |
|---|---|
| R2 to SW1 | R2 eth1 – SW1 e0 |
| H2 to SW1 | H2 eth0 – SW1 e1 |
| CL to SW1 | CL ens3 (QEMU Ethernet0) – SW1 e2 |
| R2 to R1 | R2 eth0 – R1 eth0 |
| R2 to R4 | R2 eth2 – R4 eth1 |

**Interface naming:** The routers use Linux interfaces named `eth0`, `eth1` and `eth2`. The Debian 12 QEMU client named its network interface `ens3`. Use `ens3` for CL commands in this lab.

## 3. IPv6 Addressing Plan

| Node | Interface | IPv6 address | Configuration |
|---|---|---|---|
| R2 | eth1 | `2001:db8:10:2::1/64` | Static; advertises the LAN prefix |
| H2 | eth0 | `2001:db8:10:2::10/64` | Static |
| CL | ens3 | `2001:db8:10:2:ea7:b4ff:fe2c:0/64` | SLAAC; observed in this run |
| CL | ens3 | `fe80::ea7:b4ff:fe2c:0/64` | Link-local |
| R2 | eth0 | `2001:db8:10:1::2/64` | Transit toward R1 |
| R2 | eth2 | `2001:db8:20:1::2/64` | Transit toward R4 |
| H1 | eth0 | `2001:db8:10:3::2/64` | Static |

The CL global address is the exact address observed during this run. Its interface identifier can differ if the QEMU virtual NIC or MAC address changes.

## 4. Implementation Summary

### 4.1 Prepare the Debian 12 client

The initial check showed that `ens3` was DOWN, with no global IPv6 address and no IPv6 default route.

<img width="961" height="305" alt="image" src="https://github.com/user-attachments/assets/bc49a215-9033-4f7a-bdff-0c9d33b300ad" />


The client was prepared as a host and enabled to receive RAs and perform autoconfiguration:

```bash
ip link set ens3 up
sysctl -w net.ipv6.conf.all.forwarding=0
sysctl -w net.ipv6.conf.ens3.accept_ra=1
sysctl -w net.ipv6.conf.ens3.autoconf=1
```

- `forwarding=0` keeps CL in host mode rather than forwarding IPv6 traffic as a router.
- `accept_ra=1` allows CL to receive Router Advertisements.
- `autoconf=1` allows the kernel to create an address from an RA-advertised prefix whose Autonomous flag is enabled.

### 4.2 Configure R2 to advertise the prefix

The relevant R2 FRRouting configuration on eth1 is:

```text
interface eth1
 ipv6 nd prefix 2001:db8:10:2::/64
 ipv6 nd ra-interval 10
 ipv6 ospf6 area 0.0.0.0
 ipv6 ospf6 passive
 no ipv6 nd suppress-ra
```

The passive OSPFv3 setting is retained on the host-facing interface. The router continues to participate in OSPFv3 on its transit links.

The final router configuration and RA interface status are shown here:

![R2 final FRR configuration](screenshots/12-r2-final-ra-config.webp)

See [R2 FRR configuration](configurations/R2/frr.conf) and the [detailed implementation guide](documentation/implementation-guide.md).

**Troubleshooting note:** The prefix was initially mistyped as `2011:db8:10:2::/64`, then corrected to `2001:db8:10:2::/64`. The final address and successful tests use the correct `2001` prefix.

## 5. Router Advertisement – Wireshark Analysis

The packet capture was taken on the CL-to-SW1 Ethernet link. The Wireshark display filter was:

```text
icmpv6.type == 134
```

The submitted [original PCAPNG capture](wireshark/SLAAC-Router-Advertisement.pcapng) contains **17 Router Advertisement packets**, each 110 bytes in this capture.

### 5.1 RA packet list

<img width="1917" height="530" alt="Screenshot 2026-12-11 171740" src="https://github.com/user-attachments/assets/b45f6a71-0d32-433b-a418-c71b148c9008" />


### 5.2 Router Advertisement header

<img width="1012" height="522" alt="Screenshot 2026-12-11 145028" src="https://github.com/user-attachments/assets/2cfb9617-963b-4bbc-81bb-e4d5bddc645b" />


| Field | Captured value | Explanation |
|---|---|---|
| IPv6 source | `fe80::42:e9ff:feb0:6301` | R2's link-local address on the client LAN |
| IPv6 destination | `ff02::1` | All IPv6 nodes on the local link |
| IPv6 Hop Limit | `255` | Neighbor Discovery packets are required to arrive with Hop Limit 255 |
| ICMPv6 Type | `134` | Router Advertisement |
| ICMPv6 Code | `0` | Standard RA code |
| Current Hop Limit | `64` | Suggested Hop Limit for outgoing packets from the receiving host |
| Router Lifetime | `30 seconds` | Time the advertising router is eligible to be used as a default router |
| Reachable Time | `0 ms` | No specific reachable-time value was advertised |
| Retrans Timer | `0 ms` | No specific retransmission timer was advertised |

### 5.3 Prefix Information Option

<img width="947" height="260" alt="Screenshot 2026-12-11 145228" src="https://github.com/user-attachments/assets/769544c2-1bb9-4a22-aeb3-9a829a8df69c" />


| Field | Captured value | Explanation |
|---|---|---|
| Option Type | `3` | Prefix Information Option |
| Option Length | `4` (32 bytes) | Length of the option |
| Prefix Length | `64` | Advertised prefix is a /64 |
| Flags | `0xC0` | L and A bits are set |
| Valid Lifetime | `2,592,000 seconds` (30 days) | Period the address remains valid, subject to later advertisements |
| Preferred Lifetime | `604,800 seconds` (7 days) | Period the address remains preferred for normal source-address selection |
| Prefix | `2001:db8:10:2::` | Prefix used by CL for SLAAC |

The Prefix Information flags value `0xC0` is binary `11000000`:

- **L = 1 (On-Link):** the advertised prefix is considered directly reachable on this LAN.
- **A = 1 (Autonomous):** the host may autonomously create an IPv6 address using the advertised prefix.

The A flag controls address autoconfiguration. It is separate from the RA header's Router Lifetime, which controls default-router eligibility.

### 5.4 CL's resulting address

![CL SLAAC address](screenshots/07-cl-slaac-address.png)

The observed global address is:

`2001:db8:10:2:ea7:b4ff:fe2c:0/64`

CL also retains its link-local address:

`fe80::ea7:b4ff:fe2c:0/64`

### 5.5 Default route learned through RA

![CL default route after SLAAC](screenshots/08-cl-default-route-after-cleanup.png)

The observed default route was:

```text
default via fe80::42:e9ff:feb0:6301 dev ens3 proto ra
```

The next hop is R2's link-local address on the client LAN. The `proto ra` marker identifies the route as learned through Router Advertisement processing.

**Router Lifetime and prefix lifetimes are not the same:**

- Router Lifetime (30 seconds in the captured RA) indicates how long R2 may be used as a default router.
- Preferred Lifetime (7 days) indicates how long the address remains preferred.
- Valid Lifetime (30 days) indicates how long the address remains valid.

The separate Router Lifetime = 0 experiment is still pending and is not reported as a completed result.

## 6. Connectivity Verification from CL

Two IPv6 ping tests were completed from CL. The commands and their output are explained in detail in [Connectivity Tests and Results](documentation/connectivity-tests.md).

### 6.1 CL to R2 – local LAN test

Command:

```bash
ping -6 -c 3 2001:db8:10:2::1
```

<img width="857" height="208" alt="Screenshot 2026-12-11 144440" src="https://github.com/user-attachments/assets/fbb33afe-5102-4400-b44e-6d15f71fa687" />


**Observed result:** 3 packets transmitted, 3 received, **0% packet loss**.

The destination `2001:db8:10:2::1` is R2's eth1 address on the same /64 as CL. This confirms local IPv6 reachability between the SLAAC client and its directly connected router.

The ping output reported:
- `64 bytes` per reply.
- Sequence numbers `icmp_seq=1`, `icmp_seq=2` and `icmp_seq=3`.
- `ttl=64` for the replies (Linux ping labels the IPv6 Hop Limit as `ttl`).
- RTT min/average/max/mdev: `1.420/15.196/41.996/18.952 ms`.

The first response took 42.0 ms and increased the average. The average is a measurement from this VM run, not a fixed network characteristic.

### 6.2 CL to H1 – routed end-to-end test

Command:

```bash
ping -6 -c 3 2001:db8:10:3::2
```

<img width="702" height="208" alt="Screenshot 2026-12-11 144534" src="https://github.com/user-attachments/assets/8a79cdb6-a000-44d1-9c3e-65cf910b938f" />


**Observed result:** 3 packets transmitted, 3 received, **0% packet loss**.

H1 is in a different IPv6 network (`2001:db8:10:3::/64`). CL therefore uses its RA-learned default route via R2. The existing OSPFv3 network forwards the traffic through R2 and R1 to H1.

The ping output reported:
- `64 bytes` per reply.
- Sequence numbers `icmp_seq=1`, `icmp_seq=2` and `icmp_seq=3`.
- `ttl=62` for the replies, consistent with two router hops on the return path from H1 to CL.
- RTT min/average/max/mdev: `2.512/7.718/17.583/6.978 ms`.

The 3 successful replies confirm that CL can reach a remote IPv6 prefix using the default router learned through RA and the existing OSPFv3 routed network.

### 6.3 Compare the two tests

| Measurement | CL → R2 | CL → H1 |
|---|---|---|
| Destination | `2001:db8:10:2::1` | `2001:db8:10:3::2` |
| Destination type | R2 interface on the local LAN | Host in a different /64 |
| Replies | 3 of 3 | 3 of 3 |
| Packet loss | 0% | 0% |
| Reply Hop Limit shown by ping | 64 | 62 |
| Average RTT | 15.196 ms | 7.718 ms |
| What it verifies | Local IPv6/Neighbor Discovery reachability | Use of the RA-learned default router and routed end-to-end connectivity |

The CL-to-R2 test checks local-link reachability. The CL-to-H1 test is the stronger end-to-end check because H1 is outside CL's directly connected /64.

## 7. H2 Static Control-Host Verification

H2 remained configured statically with `2001:db8:10:2::10/64` on `eth0` and gateway `2001:db8:10:2::1`. It successfully pinged the ISP-LAB loopback `2001:db8:ffff::1`: 3 packets transmitted, 3 received, 0% packet loss.

![H2 static IPv6 address and ISP-LAB ping](screenshots/11-h2-static-address-and-isp-ping.webp)

This confirms that adding SW1 and the new SLAAC client did not prevent the original statically addressed H2 from reaching the external test target.

## 8. Configuration and Detailed Documentation

- [Detailed implementation guide](documentation/implementation-guide.md) – Debian preparation, R2 RA configuration, Wireshark fields, prefix flags and lifetimes.
- [Connectivity tests and results](documentation/connectivity-tests.md) – explanation of both successful CL ping tests, including the individual output fields and RTT measurements.
- [R2 FRR configuration](configurations/R2/frr.conf).
- [CL Debian preparation script](configurations/CL/slaac-client.sh).
- [Wireshark PCAPNG capture](wireshark/SLAAC-Router-Advertisement.pcapng).

## 9. Remaining Work

The main SLAAC mechanism, Router Advertisement packet analysis, H2 control-host check and both CL connectivity tests have been completed. The following remain before the entire laboratory can be marked fully complete:

1. Perform the Router Lifetime = 0 experiment while leaving the Autonomous flag enabled; capture the RA and verify the address/default-route behaviour.
2. Perform a controlled restart/persistence test for R2's FRR configuration and CL's interface/sysctl settings.
3. Export the final GNS3 project if it is required for the professor's submission.

## 10. Learning Outcomes

This laboratory demonstrates the difference between IPv6 host address autoconfiguration and router discovery. It shows how ICMPv6 Router Advertisements carry Prefix Information and default-router information, and how the L and A flags, Router Lifetime and prefix lifetimes influence client behaviour.

It also provides practical experience with Debian Linux networking, FRRouting Neighbor Discovery configuration, Wireshark packet inspection, and end-to-end IPv6 verification across an existing OSPFv3 network.

---

**Course:** Computer Networks – IPv6 SLAAC  
**Portfolio:** Lab 04  
**Platform:** GNS3 / QEMU / Debian 12 / FRRouting 10.5.1  
**Protocol:** IPv6 / ICMPv6 Neighbor Discovery / SLAAC  
**Status:** Main SLAAC mechanism, H2 control-host connectivity, packet capture and CL connectivity tests verified; Router Lifetime zero case and persistence check pending.
