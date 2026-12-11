# Lab 04 – Implementation Guide: IPv6 SLAAC

## 1. Purpose

This guide explains how the Debian 12 QEMU client (CL) was prepared to use IPv6 Stateless Address Autoconfiguration (SLAAC), how R2 advertises the host LAN prefix, and how the resulting Router Advertisement (RA) was inspected in Wireshark.

The lab extends the working OSPFv3 network from Lab 02. It does not replace OSPFv3: OSPFv3 continues to route between the routers, while SLAAC is used to configure the new host on R2's LAN.

## 2. Topology

![GNS3 SLAAC topology](../topology/01-slaac-topology.png)

The topology reuses R1, R2, R4 and ISP-LAB. A Layer 2 switch (SW1) is connected to R2's host-facing interface. H2 and the new Debian 12 client CL connect to separate switch ports.

| Connection | Interface at first end | Interface at second end |
|---|---|---|
| R2 to SW1 | R2 eth1 | SW1 e0 |
| H2 to SW1 | H2 eth0 | SW1 e1 |
| CL to SW1 | CL ens3 (QEMU Ethernet0) | SW1 e2 |
| R2 to R1 | R2 eth0 | R1 eth0 |
| R2 to R4 | R2 eth2 | R4 eth1 |

**Interface naming matters:** R2 is an FRR/Linux router whose interfaces are named `eth0`, `eth1` and `eth2`. Debian 12 inside the QEMU client identified its network adapter as `ens3`. All CL commands in this guide therefore use `ens3`, not `eth0`.

## 3. Addressing Plan

| Node | Interface | IPv6 address | How it is configured |
|---|---|---|---|
| R2 | eth1 | `2001:db8:10:2::1/64` | Static |
| H2 | eth0 | `2001:db8:10:2::10/64` | Static |
| CL | ens3 | `2001:db8:10:2:ea7:b4ff:fe2c:0/64` | SLAAC, observed in this run |
| CL | ens3 | `fe80::ea7:b4ff:fe2c:0/64` | Automatically created link-local address |
| R2 | eth0 | `2001:db8:10:1::2/64` | Static transit address to R1 |
| R2 | eth2 | `2001:db8:20:1::2/64` | Static transit address to R4 |
| H1 | eth0 | `2001:db8:10:3::2/64` | Static |

The CL global address is the exact address observed during this run. The interface identifier can differ if the QEMU virtual NIC or its MAC address is changed.

## 4. Prepare the Debian 12 Client

### 4.1 Identify the interface

Run the following as root:

```bash
ip -br link
ip -br -6 addr
```

The client showed an interface named `ens3`. Initially it was DOWN, had no global IPv6 address and had no IPv6 default route.

### 4.2 Bring the interface up

```bash
ip link set ens3 up
```

This enables the QEMU network interface so it can exchange Ethernet frames with SW1.

### 4.3 Set the client to host mode and enable RA autoconfiguration

```bash
sysctl -w net.ipv6.conf.all.forwarding=0
sysctl -w net.ipv6.conf.ens3.accept_ra=1
sysctl -w net.ipv6.conf.ens3.autoconf=1
```

| Setting | Value used | Purpose |
|---|---:|---|
| `net.ipv6.conf.all.forwarding` | `0` | Keeps CL operating as an end host rather than forwarding IPv6 traffic as a router. |
| `net.ipv6.conf.ens3.accept_ra` | `1` | Allows the interface to accept Router Advertisement messages. |
| `net.ipv6.conf.ens3.autoconf` | `1` | Allows the kernel to create an address from a prefix whose RA Prefix Information Option has the Autonomous flag set. |

The initial verification commands are:

```bash
ip -br link
ip -br -6 addr
ip -6 route
```

At the start, there was no global address and no default route. After enabling SLAAC, CL kept its link-local address and added the advertised global address.

## 5. Configure R2 to Send Router Advertisements

R2 is configured with FRRouting 10.5.1. From the Linux shell, enter the FRR CLI using `vtysh`. When the prompt already reads `R2-Core-Router#`, you are already inside vtysh: enter the FRR commands directly rather than typing `vtysh` again.

The R2 eth1 configuration used in the lab is:

```text
configure terminal
interface eth1
 ipv6 nd prefix 2001:db8:10:2::/64
 ipv6 nd ra-interval 10
 ipv6 ospf6 area 0.0.0.0
 ipv6 ospf6 passive
 no ipv6 nd suppress-ra
end
write memory
```

| Command | Explanation |
|---|---|
| `interface eth1` | Selects the R2 interface connected to SW1 and the client LAN. |
| `ipv6 nd prefix 2001:db8:10:2::/64` | Advertises the client LAN prefix in the Prefix Information Option. |
| `ipv6 nd ra-interval 10` | Sets the intended periodic Router Advertisement interval to 10 seconds. |
| `ipv6 ospf6 area 0.0.0.0` | Keeps the interface associated with OSPFv3 Area 0. |
| `ipv6 ospf6 passive` | Prevents OSPFv3 neighbor formation on the host-facing LAN while allowing the network prefix to participate in routing. |
| `no ipv6 nd suppress-ra` | Enables Router Advertisement transmission on eth1. |
| `write memory` | Saves the FRR configuration. |

Check the saved configuration and RA interface status:

```text
show running-config
show ipv6 nd ra-interfaces
```

The final R2 configuration screenshot is [available here](../screenshots/12-r2-final-ra-config.webp), and the complete configuration is in [configurations/R2/frr.conf](../configurations/R2/frr.conf).

**Troubleshooting note:** During setup, the prefix was initially typed as `2011:db8:10:2::/64`. It was corrected to `2001:db8:10:2::/64`. CL briefly learned an address from the incorrect prefix as well as the correct prefix while the previously advertised information was still valid. The final successful tests used the correct `2001:db8:10:2::/64` network.

## 6. What Happens When CL Receives the RA?

R2 periodically sends an ICMPv6 Router Advertisement on the LAN. The RA carries two kinds of information that are important to this experiment:

1. **Prefix Information:** tells the host which IPv6 prefix is available and whether it can be used for autonomous address configuration.
2. **Default-router information:** the RA header's Router Lifetime indicates how long the sender can be considered a default router.

The client uses the advertised /64 prefix and its interface identifier to form a global address. It also learns R2 as a default router from the RA. No DHCPv6 server was used to assign CL's global address.

The observed result on CL was:

```text
ens3  UP  2001:db8:10:2:ea7:b4ff:fe2c:0/64
           fe80::ea7:b4ff:fe2c:0/64
```

Check the default route with:

```bash
ip -6 route show default
```

The observed route was:

```text
default via fe80::42:e9ff:feb0:6301 dev ens3 proto ra
```

This is a link-local next hop. IPv6 routers are normally identified on a directly connected link by their link-local address. The `proto ra` route marker indicates that the default route was learned from Router Advertisement processing.

## 7. Wireshark: Inspect the Router Advertisement

The capture was taken on the CL-to-SW1 Ethernet link. The display filter was:

```text
icmpv6.type == 134
```

This selects ICMPv6 Router Advertisement packets. The submitted PCAPNG contains 17 RA packets, each 110 bytes in the captured run.

### 7.1 RA packet list

![Wireshark Router Advertisement packet list](../screenshots/04-wireshark-ra-list.png)

Two packets are visible in the screenshot. The original PCAPNG contains the complete 17-packet capture.

### 7.2 RA header

![Expanded Router Advertisement header](../screenshots/05-wireshark-ra-header.png)

| Field | Captured value | Meaning |
|---|---|---|
| IPv6 source | `fe80::42:e9ff:feb0:6301` | R2's link-local address on the client LAN |
| IPv6 destination | `ff02::1` | All IPv6 nodes on the local link |
| IPv6 Hop Limit | `255` | Neighbor Discovery packets are required to arrive with Hop Limit 255 |
| ICMPv6 Type | `134` | Router Advertisement |
| ICMPv6 Code | `0` | Standard RA code |
| Current Hop Limit | `64` | Value suggested for the client's outgoing IPv6 packets |
| Router Lifetime | `30 seconds` | Time the sender is eligible to remain a default router |
| Reachable Time | `0 ms` | No specific reachable-time value was advertised |
| Retrans Timer | `0 ms` | No specific retransmission timer was advertised |

The RA header also showed `Flags: 0x00` and Router Preference: Medium. These header flags are not the same as the L and A flags in the Prefix Information Option.

### 7.3 Prefix Information Option

![Expanded Prefix Information Option](../screenshots/06-wireshark-prefix-option.png)

| Field | Captured value | Meaning |
|---|---|---|
| Option Type | `3` | Prefix Information Option |
| Option Length | `4` (32 bytes) | Length of this option |
| Prefix Length | `64` | Advertised network is a /64 |
| Flags | `0xC0` | L and A bits are set |
| Valid Lifetime | `2,592,000 seconds` (30 days) | Maximum time the address may remain valid, unless refreshed or changed by a later RA |
| Preferred Lifetime | `604,800 seconds` (7 days) | Time the address remains preferred for normal new communications |
| Prefix | `2001:db8:10:2::` | Prefix used by CL for SLAAC |

The flags value `0xC0` is binary `11000000`:

- **L = 1 (On-Link):** the advertised prefix is considered directly reachable on this LAN.
- **A = 1 (Autonomous):** hosts may autonomously create an address using this prefix.

The A flag permits address autoconfiguration. It does not by itself make R2 the default router; that is controlled separately by Router Lifetime.

### 7.4 Router Lifetime and Prefix Lifetimes Are Different

The captured RA has a Router Lifetime of 30 seconds, while the Prefix Information Option has a Preferred Lifetime of 7 days and a Valid Lifetime of 30 days.

- Router Lifetime controls whether R2 is installed/retained as a default router from this RA.
- Preferred Lifetime controls whether the address is preferred for normal source-address selection.
- Valid Lifetime controls how long the address remains valid.

The lab's separate Router Lifetime = 0 test has not yet been performed. It is listed as pending; do not treat it as a completed result.

## 8. H2 Static Control-Host Check

H2 remained configured statically with `2001:db8:10:2::10/64` on its `eth0` interface and used `2001:db8:10:2::1` as its gateway. It successfully pinged the ISP-LAB loopback `2001:db8:ffff::1`: 3 packets transmitted, 3 received, 0% packet loss.

This check confirms that inserting SW1 and adding the SLAAC client did not prevent the original statically addressed H2 from reaching the external test target.

See the [H2 verification screenshot](../screenshots/11-h2-static-address-and-isp-ping.webp).

## 9. Reproducibility and Verification Commands

### CL – Debian 12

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

### R2 – FRRouting CLI

```text
show running-config
show ipv6 nd ra-interfaces
show ipv6 ospf6 neighbor
```

### Wireshark

```text
icmpv6.type == 134
```

## 10. Remaining Work

The central SLAAC mechanism, packet analysis, H2 control-host check and both CL connectivity tests have been completed. The following items remain before calling the entire laboratory fully complete:

1. Perform the Router Lifetime = 0 experiment while keeping the Autonomous flag enabled; capture the RA and verify the address/default-route behaviour.
2. Perform a controlled restart/persistence test for R2's FRR configuration and CL's interface/sysctl settings.
3. Export the final GNS3 project if it is required for the professor's submission.

## 11. Learning Outcomes

This laboratory demonstrates the difference between IPv6 host address autoconfiguration and router discovery. It shows how ICMPv6 Router Advertisements carry Prefix Information and default-router information, and how the L and A flags, Router Lifetime and prefix lifetimes influence client behaviour.

It also provides practical experience with Debian Linux networking, FRRouting Neighbor Discovery configuration, Wireshark packet inspection, and end-to-end IPv6 verification across an existing OSPFv3 network.

---

**Course:** Computer Networks – IPv6 SLAAC  
**Portfolio:** Lab 04  
**Platform:** GNS3 / QEMU / Debian 12 / FRRouting 10.5.1  
**Protocol:** IPv6 / ICMPv6 Neighbor Discovery / SLAAC  
**Status:** Main SLAAC mechanism, H2 control-host connectivity, packet capture and CL connectivity tests verified; Router Lifetime zero case and persistence check pending.
