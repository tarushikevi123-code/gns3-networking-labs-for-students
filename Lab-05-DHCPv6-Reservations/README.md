# Lab 05 – DHCPv6 Address Reservations

> **University manual title:** Communication Systems, Laboratory 03 – DHCPv6: Address Reservations (Hochschule Anhalt).

## 1. Objective

This laboratory extends the existing IPv6 network from [Lab 04 – IPv6 SLAAC](../Lab-04-IPv6-SLAAC/README.md). It demonstrates how a Debian 12 client can keep its SLAAC address and default router learned through Router Advertisements while also receiving a reserved DHCPv6 address from a Kea server.

The reservation is associated with the client's DHCP Unique Identifier (DUID), not simply its Ethernet MAC address. The experiment checks the first allocation and confirms the same reserved address after reboot.

**Platform:** GNS3, QEMU, Debian 12, Linux, FRRouting, Kea DHCPv6 Server 2.2.0, ISC DHCP client and Wireshark.

## 2. Topology
<img width="1205" height="785" alt="image" src="https://github.com/user-attachments/assets/722c787f-3485-4e20-b2ff-300ae9f0ba9f" />


The lab reuses the existing R1–R2–R4–ISP-LAB routed network and the R2 client LAN. The existing Layer 2 switch is named **Switch1** in the GNS3 project; the university manual refers to this LAN switch as **SW2**.

| Connection | Interfaces |
|---|---|
| R2 to Switch1 | R2 eth1 – Switch1 e0 |
| H2 to Switch1 | H2 eth0 – Switch1 e1 |
| CL to Switch1 | CL ens3 – Switch1 e2 |
| DHCP6 to Switch1 | DHCP6 ens3 – an available switch port |
| R2 to R1 | R2 eth0 – R1 eth0 |
| R2 to R4 | R2 eth2 – R4 eth1 |

The DHCP6 server also had a temporary second interface connected to a GNS3 NAT node while Debian packages were installed. This NAT connection is for package retrieval and is separate from the laboratory client LAN.

See [topology documentation](topology/README.md).

## 3. IPv6 Addressing Plan

All client-LAN addresses belong to `2001:db8:10:2::/64`.

| Node | Interface | IPv6 address | Purpose |
|---|---|---|---|
| R2 | eth1 | `2001:db8:10:2::1/64` | LAN router and RA sender |
| H2 | eth0 | `2001:db8:10:2::10/64` | Static control host |
| DHCP6 | ens3 | `2001:db8:10:2::20/64` | Kea DHCPv6 server |
| CL | ens3 | `2001:db8:10:2::120/128` | DUID-reserved DHCPv6 address |
| CL | ens3 | `2001:db8:10:2:ea7:b4ff:fe2c:0/64` | SLAAC address observed in this run |
| DHCP6 dynamic pool | ens3 | `2001:db8:10:2::200–::2ff` | Dynamic pool; reservation is outside this range |

The CL SLAAC address is the value observed in this experiment; it can change if the virtual NIC identity changes.

## 4. Client Identity and Reservation

Observed CL identity:

- Interface: `ens3`
- MAC address: `0c:a7:b4:2c:00:00`
- DUID: `00:01:00:01:32:af:28:87:0c:a7:b4:2c:00:00`
- IAID observed during the successful DHCPv6 exchange: `b4:2c:00:00`

Kea reserves `2001:db8:10:2::120` for this DUID. The exact server configuration is stored in [configurations/DHCP6/kea-dhcp6.conf](configurations/DHCP6/kea-dhcp6.conf).

## 5. Implementation Summary

1. Created a Debian 12 QEMU guest for DHCP6 and attached it to the R2 client LAN.
2. Configured DHCP6 with the static address `2001:db8:10:2::20/64` and gateway `2001:db8:10:2::1`.
3. Used a temporary GNS3 NAT connection to reach Debian repositories and install `kea-dhcp6-server` (Kea 2.2.0).
4. Retained the existing SLAAC configuration on R2 and enabled managed DHCPv6 on the client-facing interface.
5. Captured CL's DUID and configured a DUID-based reservation in Kea.
6. Validated the Kea configuration with `kea-dhcp6 -t`.
7. Successfully allocated `2001:db8:10:2::120` to CL.
8. Rebooted CL and successfully confirmed the same reserved address using the DHCPv6 Confirm exchange.

## 6. Verified Results

### 6.1 First allocation

The ISC DHCP client output showed the DHCPv6 exchange and a successful Reply containing IAADDR `2001:db8:10:2::120`. CL then displayed both the reserved DHCPv6 address and its original SLAAC address on `ens3`.

### 6.2 Reboot persistence

After reboot, CL used the existing DHCPv6 lease state and sent a Confirm for `2001:db8:10:2::120`. The server returned a successful Reply with status **“All addresses are on-link”**, and the client bound the lease again.

### 6.3 Packet capture

A Wireshark capture on the CL-to-Switch1 link, filtered with `udp.port == 546 || udp.port == 547`, showed DHCPv6 Renew and Reply packets. The packet list displayed the client DUID and IA Address `2001:db8:10:2::120`.

The packet capture and final expanded-packet screenshots are to be added under [wireshark/](wireshark/) and [screenshots/](screenshots/).

## 7. Remaining Evidence and Checks

- Add the saved `.pcapng` capture and the expanded Reply packet screenshot.
- Record the final baseline OSPFv3 and IPv6 connectivity checks.
- Add the exported native GNS3 project if it is required for submission.
- Confirm server and client configuration persistence after a complete project shutdown/start, not only a client reboot.

Do not describe any of these remaining items as completed until their evidence has been saved.

## 8. Repository Contents

- [configurations/](configurations/) – Kea, R2 and client identity/configuration notes.
- [documentation/](documentation/) – implementation and explanation.
- [environment/](environment/) – software and VM environment.
- [gns3-project/](gns3-project/) – native GNS3 project export.
- [topology/](topology/) – topology diagram and interface mapping.
- [wireshark/](wireshark/) – DHCPv6 packet capture.
- [screenshots/](screenshots/) – practical evidence.
- [results/](results/) – test records and conclusions.
- [docker/](docker/) – reuse notes for existing Docker nodes.
- [scripts/](scripts/) – helper scripts, if used.

## 9. Learning Outcomes

- Distinguish SLAAC address formation from managed DHCPv6 address assignment.
- Explain the role of RA Managed and Autonomous flags.
- Identify a DHCPv6 client using its DUID and IAID.
- Configure a DUID-based reservation in Kea.
- Inspect DHCPv6 messages and IA Address information in Wireshark.
- Verify lease confirmation and address persistence after reboot.

---

**Project Area:** IPv6 / DHCPv6 / Network Engineering  
**University Manual:** Communication Systems – Laboratory 03  
**Repository Sequence:** Lab 05  
**DHCPv6 Server:** Kea 2.2.0
