# Lab 04 – IPv6 Stateless Address Autoconfiguration (SLAAC)

## 1. Project Overview

This laboratory extends the IPv6 network from [Lab 02 – Dynamic IPv6 Routing with OSPFv3](../Lab-02-IPv6-OSPFv3/README.md).

The experiment demonstrates IPv6 Stateless Address Autoconfiguration (SLAAC). A Debian 12 client (CL) receives a Router Advertisement (RA) from the core router (R2), learns the advertised IPv6 prefix and forms its own global IPv6 address. CL also learns a default router from the RA; no DHCP server is used for this address configuration.

The host-facing LAN is extended with a Layer 2 Ethernet switch. The existing H2 host remains statically addressed as a control host, while CL is the new SLAAC client.

**Platform:** GNS3, QEMU, Debian 12, Linux, FRRouting 10.5.1 and Wireshark.

## 2. Objectives

- Understand the purpose of SLAAC and IPv6 Neighbor Discovery.
- Prepare a Debian 12 Linux client to receive Router Advertisements.
- Configure R2 to advertise the host-facing IPv6 prefix.
- Observe Router Solicitation and Router Advertisement messages.
- Inspect the Prefix Information Option, including the L and A flags.
- Distinguish prefix lifetimes from Router Lifetime.
- Verify that CL generates a global IPv6 address without DHCP.
- Verify that CL learns a default router through an RA.
- Confirm connectivity from CL to R2 and to H1 through the existing OSPFv3 network.
- Analyse the special case where Router Lifetime is zero while autonomous address configuration remains enabled (to be completed and documented).

## 3. Topology and Relationship to the Previous Lab

The experiment reuses the existing R1–R2–R4–ISP-LAB OSPFv3 network. The direct R2–H2 connection is replaced by a Layer 2 switch. H2 and CL are both connected to that switch.

- R2 eth1 connects to SW1 e0.
- H2 eth0 connects to SW1 e1.
- CL's QEMU network interface connects to SW1 e2.
- R2 eth0 and eth2 remain connected to R1 and R4 respectively.
- OSPFv3 remains in Area 0 on the router transit links. R2 eth1 remains passive in OSPFv3.

> **Interface naming:** The GNS3/Docker router uses `eth1` for the host-facing interface. The Debian 12 QEMU client in this implementation names its Ethernet interface `ens3`. Use the names reported by each device; do not assume the client interface is called `eth0`.

### Topology diagram

Add the final GNS3 topology screenshot here:

`topology/slaac-topology.png`

## 4. IPv6 Addressing Plan

| Node | Interface | Address | Purpose |
|---|---|---|---|
| R2 | eth1 | `2001:db8:10:2::1/64` | Advertises the client LAN prefix |
| H2 | eth0 | `2001:db8:10:2::10/64` | Static control host |
| CL | ens3 | `2001:db8:10:2:ea7:b4ff:fe2c:0/64` | Observed SLAAC address during this run |
| CL | ens3 | `fe80::ea7:b4ff:fe2c:0/64` | Observed link-local address |
| R2 | eth0 | `2001:db8:10:1::2/64` | R1 transit |
| R2 | eth2 | `2001:db8:20:1::2/64` | R4 transit |

The observed CL interface identifier/address above is specific to the captured run. A different QEMU virtual NIC or regenerated MAC address can result in a different interface identifier.

## 5. Implementation

### 5.1 Debian 12 QEMU Client

CL was installed as a minimal Debian GNU/Linux 12 (Bookworm) x86_64 QEMU VM with a single e1000 network adapter. Its Linux interface name was observed as `ens3`.

Initial state before enabling the laboratory RA configuration:

- `ens3` existed but was initially DOWN.
- No global IPv6 address was present.
- No IPv6 default route was present.
- The loopback interface had `::1/128`.

### 5.2 Prepare CL to Receive Router Advertisements

Commands executed as root on CL:

```bash
ip link set ens3 up
sysctl -w net.ipv6.conf.all.forwarding=0
sysctl -w net.ipv6.conf.ens3.accept_ra=1
sysctl -w net.ipv6.conf.ens3.autoconf=1
```

Explanation:

- `forwarding=0` keeps CL in host mode rather than enabling IPv6 packet forwarding.
- `accept_ra=1` allows CL to accept Router Advertisements.
- `autoconf=1` enables address autoconfiguration from an advertised prefix.
- `ip link set ens3 up` activates the client interface.

Verification commands:

```bash
ip -br link
ip -br -6 addr
ip -6 route
```

### 5.3 Configure Router Advertisements on R2

On R2, enter the FRRouting CLI with `vtysh` from the Linux shell. At an existing `R2-Core-Router#` prompt, enter the FRR commands directly (do not run `vtysh` again from inside vtysh).

The intended interface configuration is:

```text
configure terminal
interface eth1
 ipv6 nd prefix 2001:db8:10:2::/64
 ipv6 nd ra-interval 10
 no ipv6 nd suppress-ra
end
write memory
```

The existing OSPFv3 passive-interface configuration on R2 eth1 is retained.

Verification:

```text
show running-config
show ipv6 nd ra-interfaces
```

**Important correction made during the experiment:** An initial prefix typo used `2011:db8:10:2::/64`. It was corrected to `2001:db8:10:2::/64`. CL temporarily learned both prefixes while the old RA information was still valid. The obsolete address was removed after the correction. The final observed global address and route must use the `2001:db8:10:2::/64` prefix.

### 5.4 Router Advertisement Packet Capture

Wireshark capture was started on the GNS3 link between CL Ethernet0 (QEMU interface `ens3`) and SW1 Ethernet2.

Display filter:

```text
icmpv6.type == 134
```

The submitted PCAPNG contains 17 captured Router Advertisement packets (110 bytes each). The decoded RA fields below were checked directly from the complete capture. A representative packet showed:

| Field | Observed value |
|---|---|
| Ethernet source MAC | `02:42:e9:b0:63:01` |
| IPv6 source | `fe80::42:e9ff:feb0:6301` |
| IPv6 destination | `ff02::1` |
| IPv6 Hop Limit | `255` |
| ICMPv6 Type | `134` (Router Advertisement) |
| ICMPv6 Code | `0` |
| Current Hop Limit advertised | `64` |
| Router Lifetime | `30 seconds` |
| Prefix | `2001:db8:10:2::/64` |
| Prefix Length | `64` |
| Prefix Information flags | `0xC0` |
| Valid Lifetime | `2,592,000 seconds (30 days)` |
| Preferred Lifetime | `604,800 seconds (7 days)` |

The Prefix Information flags value `0xC0` has the L (On-Link) and A (Autonomous) bits set.

### 5.5 Address and Default-Route Verification on CL

Commands:

```bash
ip -6 addr show dev ens3
ip -6 route
ip -6 route show default
```

The captured client state showed:

- Global address: `2001:db8:10:2:ea7:b4ff:fe2c:0/64`.
- Link-local address: `fe80::ea7:b4ff:fe2c:0/64`.
- Default route learned through RA: `default via fe80::42:e9ff:feb0:6301 dev ens3 proto ra`.

The default route's next-hop link-local address is R2's address on the client LAN. The `proto ra` route attribute identifies the route as learned from a Router Advertisement.

### 5.6 Connectivity Tests

The following tests were completed from CL:

**CL to R2 eth1**

```bash
ping -6 -c 3 2001:db8:10:2::1
```

Observed result: 3 packets transmitted, 3 received, 0% packet loss.

**CL to H1**

```bash
ping -6 -c 3 2001:db8:10:3::2
```

Observed result: 3 packets transmitted, 3 received, 0% packet loss. The path traversed R2 and R1 before reaching H1.

The earlier OSPFv3 baseline was recovered before this lab: R2 showed R1 and R4 as FULL neighbors, and R4 showed R2 as FULL. H1 also successfully reached the ISP-LAB loopback `2001:db8:ffff::1` with 0% packet loss.\n\n### 5.7 H2 Static Control-Host Verification\n\nH2 was restored on the shared Layer 2 switch and its saved startup script was executed. The observed interface address remained static: `2001:db8:10:2::10/64` on `eth0`. H2 successfully pinged the ISP-LAB loopback `2001:db8:ffff::1`: 3 packets transmitted, 3 received, 0% packet loss. This confirms that the original static control host remains functional alongside the new SLAAC client.

## 6. Protocol Analysis and Key Concepts

### 6.1 Router Advertisement (RA)

An RA is an ICMPv6 Neighbor Discovery message with type 134. In this experiment, R2 sourced the RA from its link-local address and sent it to `ff02::1` (all IPv6 nodes on the local link).

### 6.2 Prefix Information Option

The Prefix Information Option (option type 3) advertised `2001:db8:10:2::/64`.

- **L (On-Link) flag:** indicates that the prefix is on-link for this LAN.
- **A (Autonomous) flag:** allows hosts to use this prefix for SLAAC address generation.
- **Preferred Lifetime:** how long an address remains preferred for normal use.
- **Valid Lifetime:** how long the address remains valid.

For the captured RA, the Preferred Lifetime was 7 days and the Valid Lifetime was 30 days.

### 6.3 Router Lifetime Is Not the Prefix Lifetime

The Router Lifetime is in the RA header, not the Prefix Information Option. It determines how long the advertising router can be considered a default router.

In the captured packet, Router Lifetime was 30 seconds. The client learned a default route through R2's link-local address.

The A flag and Router Lifetime control different things:

- A = 1 can allow the client to configure a global address from the advertised prefix.
- Router Lifetime = 0 means the advertising router is not added/retained as a default router on the basis of that RA.
- Therefore, address autoconfiguration can still occur even when the RA does not make the sender a default router.

**The Router Lifetime = 0 case remains to be demonstrated and captured as a separate experiment before this report is marked fully complete.**

## 7. Verification Commands

### CL (Debian 12)

```bash
ip -br link
ip -br -6 addr
ip -6 route
ip -6 route show default
sysctl net.ipv6.conf.all.forwarding
sysctl net.ipv6.conf.ens3.accept_ra
sysctl net.ipv6.conf.ens3.autoconf
ping -6 -c 3 2001:db8:10:2::1
ping -6 -c 3 2001:db8:10:3::2
```

### R2 (FRRouting CLI)

```text
show running-config
show ipv6 nd ra-interfaces
show ipv6 ospf6 neighbor
```

### Wireshark

```text
icmpv6.type == 134
```

## 8. Evidence and Screenshots

The actual Router Advertisement capture and the two latest configuration/control-host screenshots are committed directly to this directory. The earlier nine screenshots are supplied in the separate `Lab-04-SLAAC-screenshots.zip` bundle; extract that bundle at the local repository root, then commit and push the extracted files.

| File | Evidence | Status |
|---|---|---|
| `topology/01-slaac-topology.webp` | Final GNS3 topology showing R2, SW1, H2 and CL | In full-evidence ZIP bundle |
| `screenshots/02-cl-initial-state.webp` | CL initial state before RA: no global address and no default route | In full-evidence ZIP bundle |
| `screenshots/04-wireshark-ra-list.webp` | Wireshark RA packets filtered with `icmpv6.type == 134` | In full-evidence ZIP bundle |
| `screenshots/05-wireshark-ra-header.webp` | RA header: source, destination, Hop Limit and Router Lifetime | In full-evidence ZIP bundle |
| `screenshots/06-wireshark-prefix-option.webp` | Expanded Prefix Information Option: prefix, L/A flags and lifetimes | In full-evidence ZIP bundle |
| `screenshots/07-cl-slaac-address.webp` | CL global SLAAC address | In full-evidence ZIP bundle |
| `screenshots/08-cl-default-route-after-cleanup.webp` | CL default route learned from RA after removal of the obsolete route | In full-evidence ZIP bundle |
| `screenshots/09-cl-to-r2-ping.webp` | Successful CL-to-R2 ping | In full-evidence ZIP bundle |
| `screenshots/10-cl-to-h1-ping.webp` | Successful CL-to-H1 ping | In full-evidence ZIP bundle |
| `screenshots/11-h2-static-address-and-isp-ping.webp` | H2 static IPv6 address and successful H2-to-ISP-LAB ping | Committed |
| `screenshots/12-r2-final-ra-config.webp` | R2 final FRR configuration and RA interface status | Committed |
| `wireshark/SLAAC-Router-Advertisement.pcapng` | Original packet capture containing 17 Router Advertisements | Committed |
| `screenshots/13-router-lifetime-zero.webp` | Router Lifetime = 0 while A remains set; address remains configured and no default route is learned from that RA | Not yet performed |

## 9. Limitations and Remaining Work

The main SLAAC mechanism has been demonstrated: CL generated a global IPv6 address from the R2-advertised prefix, learned a default route through RA, and reached R2 and H1 successfully. H2 was also verified as a static control host and successfully reached ISP-LAB.

Before this laboratory can be considered fully complete, the following remain:

1. Perform the Router Lifetime = 0 experiment while leaving the Autonomous flag enabled. Capture the RA and verify the address/default-route behaviour.
2. Verify persistence after a controlled restart: R2 FRR configuration, CL sysctl/interface settings, and the resulting RA/SLAAC state.
3. Extract `Lab-04-SLAAC-full-evidence.zip` into the local repository and push the earlier nine screenshot files to GitHub.
4. Export the final GNS3 project/topology for this lab if required for submission.



The main SLAAC mechanism has been demonstrated: CL generated a global IPv6 address from the R2-advertised prefix, learned a default route through RA, and reached R2 and H1 successfully.

Before this laboratory can be considered fully complete, the following remain:

1. Perform the Router Lifetime = 0 experiment while leaving the Autonomous flag enabled. Capture the RA and verify the address/default-route behaviour.
2. Confirm H2 remains statically configured and operational on the shared switch.
3. Verify persistence after a controlled restart: R2 FRR configuration, CL sysctl/interface settings, and the resulting RA/SLAAC state.
4. Save the Wireshark capture as `wireshark/SLAAC-Router-Advertisement.pcapng` and commit it to this directory. The numbered screenshots already captured in the conversation are supplied in a separate importable ZIP bundle; extract that bundle at the repository root.
5. Export the final GNS3 project/topology for this lab if required for submission.

## 10. Learning Outcomes

This laboratory demonstrates the difference between IPv6 host address autoconfiguration and router discovery. It shows how ICMPv6 Router Advertisements carry both Prefix Information and default-router information, and how the L and A flags and their lifetimes influence client behaviour.

It also provides practical experience with Debian Linux networking, FRRouting Neighbor Discovery configuration, Wireshark packet inspection, and end-to-end IPv6 verification across an existing OSPFv3 network.

---

**Course:** Computer Networks – IPv6 SLAAC  
**Portfolio:** Lab 04  
**Platform:** GNS3 / QEMU / Debian 12 / FRRouting 10.5.1  
**Protocol:** IPv6 / ICMPv6 Neighbor Discovery / SLAAC  
**Status:** Main SLAAC mechanism, H2 control-host connectivity and RA packet capture verified; Router Lifetime zero case and persistence check pending.
