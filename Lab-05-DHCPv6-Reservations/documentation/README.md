# Lab 05 – Implementation and Verification: DHCPv6 Address Reservations

> **University manual:** Communication Systems, Laboratory 03 – *DHCPv6: Address Reservations*, Hochschule Anhalt.  
> **Repository numbering:** Lab 05, following the existing Lab 01–04 directories.

## 1. Objective

This laboratory extends the IPv6 network from [Lab 04 – IPv6 SLAAC](../../Lab-04-IPv6-SLAAC/README.md). The objective is to check whether a client can return after a reboot and receive the same IPv6 address without configuring that address statically on the client.

The experiment combines two address-configuration mechanisms on the same client interface:

- **SLAAC:** CL forms a global IPv6 address from the prefix advertised by R2.
- **Stateful DHCPv6:** Kea reserves a second IPv6 address for CL using its DHCP Unique Identifier (DUID).

R2 continues to advertise the default router through Router Advertisements. DHCPv6 supplies the reserved address; it does not replace the RA default-router function.

## 2. Starting Point and Topology

The starting point is the completed SLAAC checkpoint (C1). The existing R1–R2–R4–ISP-LAB routed network is reused. A Debian 12 QEMU guest named **DHCP6** is added to the existing client LAN.

The GNS3 switch is named **Switch1** in this project. The university manual refers to the client-LAN switch as **SW2**.

| Link | Interface connection |
|---|---|
| R2 – Switch1 | R2 `eth1` – Switch1 `e0` |
| H2 – Switch1 | H2 `eth0` – Switch1 `e1` |
| CL – Switch1 | CL `ens3` – Switch1 `e2` |
| DHCP6 – Switch1 | DHCP6 `ens3` – an available switch port |
| R2 – R1 | R2 `eth0` – R1 `eth0` |
| R2 – R4 | R2 `eth2` – R4 `eth1` |

The DHCP6 server temporarily used a second interface, `ens4`, connected to a GNS3 NAT node to download Debian packages. The NAT interface was separate from the laboratory client LAN. During package installation it received IPv4 address `192.168.42.84/24` with gateway `192.168.42.1`.

See [topology/README.md](../topology/README.md) for the interface mapping.

## 3. IPv6 Addressing Plan

The client LAN is `2001:db8:10:2::/64`.

| Node | Interface | IPv6 address | Role |
|---|---|---|---|
| R2 | `eth1` | `2001:db8:10:2::1/64` | LAN router and RA sender |
| H2 | `eth0` | `2001:db8:10:2::10/64` | Static control host |
| DHCP6 | `ens3` | `2001:db8:10:2::20/64` | Kea DHCPv6 server |
| CL | `ens3` | `2001:db8:10:2::120/128` | Reserved DHCPv6 address |
| CL | `ens3` | `2001:db8:10:2:ea7:b4ff:fe2c:0/64` | SLAAC address observed in this run |
| DHCP6 dynamic pool | `ens3` | `2001:db8:10:2::200` – `2001:db8:10:2::2ff` | Dynamic pool |

CL's SLAAC address is the exact value observed during this run. The interface identifier can differ if the virtual NIC or MAC address changes.

## 4. DHCPv6 Client Identity

The reservation is associated with CL's DUID, not an assumed or manually entered MAC address.

| Item | Observed value |
|---|---|
| Client node | `CL-Debian-12-1` |
| Client interface | `ens3` |
| Client MAC address | `0c:a7:b4:2c:00:00` |
| Client DUID | `00:01:00:01:32:af:28:87:0c:a7:b4:2c:00:00` |
| DUID type | DUID-LLT (type 1) |
| IAID in the successful exchange | `b4:2c:00:00` |

The Wireshark packet list later displayed the Client Identifier as `0001000132af28870ca7b42c0000`, matching the DUID used in the Kea reservation.

The client's lease file `/var/lib/dhcp/dhclient6.leases` was preserved during the reboot test.

## 5. R2 Router Advertisement Configuration

R2 continues to advertise the prefix `2001:db8:10:2::/64` on its host-facing interface `eth1`.

The existing SLAAC configuration was retained and the DHCPv6 Managed flag was added:

```text
configure terminal
interface eth1
 ipv6 nd managed-config-flag
end
write memory
```

The existing prefix advertisement and RA transmission settings from Lab 04 remain in place. In particular, the Prefix Information Option's Autonomous (A) flag remains enabled so that CL can continue to configure its SLAAC address.

Relevant interface configuration:

```text
interface eth1
 ipv6 nd prefix 2001:db8:10:2::/64
 ipv6 nd ra-interval 10
 ipv6 nd managed-config-flag
 ipv6 ospf6 area 0.0.0.0
 ipv6 ospf6 passive
 no ipv6 nd suppress-ra
exit
```

The important distinction is that the **M flag** indicates managed address configuration is available through DHCPv6, while the **A flag** in the Prefix Information Option continues to permit SLAAC. The default router is still learned through the RA Router Lifetime.

R2 verification commands:

```text
show running-config
show ipv6 nd ra-interfaces
show ipv6 ospf6 neighbor
```

## 6. DHCP6 Server Preparation

The new DHCP6 node runs Debian 12 and Kea DHCPv6 Server 2.2.0.

### 6.1 Static IPv6 settings

The laboratory-facing server interface is `ens3`.

| Setting | Value |
|---|---|
| Interface | `ens3` |
| Static IPv6 address | `2001:db8:10:2::20/64` |
| Default gateway | `2001:db8:10:2::1` |
| Connected subnet | `2001:db8:10:2::/64` |

The server's network configuration was placed in `/etc/network/interfaces`. The global address was also restored at runtime with:

```bash
ip -6 addr replace 2001:db8:10:2::20/64 dev ens3
```

The server was verified by pinging R2 (`2001:db8:10:2::1`) and H2 (`2001:db8:10:2::10`); both tests returned 3 replies and 0% packet loss.

**Persistence note:** the initial ifupdown stanza used `allow-hotplug ens3`. Changing this to `auto ens3` was identified as a boot-persistence improvement, but a full DHCP6-server cold-boot test has not yet been recorded. Confirm the final `/etc/network/interfaces` file before submission.

### 6.2 Package installation

The isolated ISP-LAB network did not provide public Internet access. A temporary second interface connected to a GNS3 NAT node was therefore used to reach Debian repositories.

The package installed was:

```bash
apt update
apt install kea-dhcp6-server
```

The installed Kea version was verified with:

```bash
kea-dhcp6 -V
```

Observed version: `2.2.0`.

## 7. Kea DHCPv6 Configuration

The server configuration is stored in [configurations/DHCP6/kea-dhcp6.conf](../configurations/DHCP6/kea-dhcp6.conf).

Key settings:

| Parameter | Value |
|---|---|
| Listening interface | `ens3` |
| Subnet ID | `2` |
| Subnet | `2001:db8:10:2::/64` |
| Preferred lifetime | `900` seconds |
| Valid lifetime | `1800` seconds |
| Lease database | `memfile`, persistent |
| Reserved address | `2001:db8:10:2::120` |
| Dynamic pool | `2001:db8:10:2::200` – `2001:db8:10:2::2ff` |
| Reservation key | CL's DUID |

The reservation is outside the dynamic pool.

### 7.1 Validate and start Kea

The configuration was checked with:

```bash
kea-dhcp6 -t /etc/kea/kea-dhcp6.conf
```

The syntax check succeeded and Kea reported that the configured subnet had been added. The service was then restarted and checked:

```bash
systemctl restart kea-dhcp6-server
systemctl is-active kea-dhcp6-server
journalctl -u kea-dhcp6-server -n 15 --no-pager
```

The service started successfully and logged that it was listening on `ens3` with subnet `2001:db8:10:2::/64`.

Rapid Commit remained disabled (`rapid-commit=false`). The client therefore used the standard DHCPv6 message exchange rather than the optional two-message Rapid Commit exchange.

## 8. First DHCPv6 Allocation

On CL, the DHCPv6 client was run on its actual interface, `ens3`:

```bash
dhclient -6 -v -1 ens3
```

The successful exchange showed:

1. **Solicit** – CL requested DHCPv6 configuration.
2. **Advertise** – Kea offered IA Address `2001:db8:10:2::120`.
3. **Request** – CL requested the offered address.
4. **Reply** – Kea confirmed the address and the client bound the lease.

The client output showed the IA Address `2001:db8:10:2::120`, preferred lifetime 900 seconds and maximum/valid lifetime 1800 seconds.

Address verification:

```bash
ip -6 addr show dev ens3
```

The interface displayed both:

- DHCPv6 reserved address: `2001:db8:10:2::120/128`
- Existing SLAAC address: `2001:db8:10:2:ea7:b4ff:fe2c:0/64`

This demonstrates that the client retained its SLAAC address while also obtaining the reserved DHCPv6 address.

## 9. Reboot Persistence Test

CL was rebooted. After logging in again, the interface was brought up and the DHCPv6 client was run without deleting the lease file:

```bash
ip link set ens3 up
dhclient -6 -v -1 ens3
ip -6 addr show dev ens3
ip -6 route
```

The client entered `INIT-REBOOT` and sent a DHCPv6 **Confirm** for `2001:db8:10:2::120`. Kea returned a **Reply** with status:

```text
Success: All addresses are on-link
```

The client then reported that it was bound to the lease again. The address output after reboot showed:

- `2001:db8:10:2::120/128` – DHCPv6 reservation
- `2001:db8:10:2:ea7:b4ff:fe2c:0/64` – SLAAC address
- `fe80::ea7:b4ff:fe2c:0/64` – link-local address

The IPv6 route table continued to show the RA-learned default route via R2:

```text
default via fe80::42:e9ff:feb0:6301 dev ens3 proto ra
```

**Result:** the same reserved address was successfully confirmed after reboot. The client's DUID and DHCP lease file were preserved.

## 10. Wireshark Packet Analysis

The packet capture was started on the GNS3 link between CL's `ens3` interface and Switch1 Ethernet2.

Display filter:

```text
udp.port == 546 || udp.port == 547
```

The packet list screenshot showed two DHCPv6 packets:

| Packet | DHCPv6 message | Observation |
|---|---|---|
| No. 2 | Renew | CL renews the reserved address |
| No. 3 | Reply | Server responds with the reserved IA Address |

The packet list displayed:

- Client Identifier: `0001000132af28870ca7b42c0000`
- IA Address: `2001:db8:10:2::120`
- Client UDP port: `546`
- Server UDP port: `547`

The displayed Client Identifier matches the DUID configured in Kea.

**Capture limitation:** the screenshot currently available shows Renew and Reply packets. It does not show the complete initial Solicit/Advertise/Request/Reply exchange. The initial exchange is documented from the ISC DHCP client terminal output. Save the native `.pcapng` file and an expanded Reply packet screenshot before final submission.

## 11. Connectivity Verification

The following practical checks were observed during the lab:

| Test | Result | Interpretation |
|---|---|---|
| DHCP6 → R2 `2001:db8:10:2::1` | 3/3 replies, 0% loss | DHCP6 reaches its LAN router |
| DHCP6 → H2 `2001:db8:10:2::10` | 3/3 replies, 0% loss | DHCP6 reaches the static control host |
| H1 → H2 `2001:db8:10:2::10` | 3/3 replies, 0% loss; average RTT 2.602 ms | Existing routed IPv6 connectivity remains functional |
| CL → R2 | Previously verified in Lab 04 | Local SLAAC LAN reachability |
| CL → H1 | Previously verified in Lab 04 | Remote-prefix IPv6 connectivity |

Repeat the baseline checks before final submission, especially the R2 OSPFv3 neighbor check and H1-to-ISP-LAB ping. Add the final screenshots to the evidence directory.

## 12. Conclusion

The experiment demonstrated a DUID-based DHCPv6 address reservation using Kea 2.2.0. CL retained its SLAAC address and RA-learned default router while receiving the additional reserved address `2001:db8:10:2::120/128`.

The first DHCPv6 allocation completed successfully. After reboot, CL used its preserved DHCPv6 client identity and lease state to confirm the same reserved address. The Wireshark packet list also displayed the client DUID and reserved IA Address in DHCPv6 Renew and Reply messages.

The central result is that a client can receive a consistent DHCPv6 address reservation based on its DUID without manually configuring that global address on the client interface.

## 13. Remaining Submission Items

Before treating the laboratory as fully packaged for submission:

- [ ] Save `DHCPv6-Reservation.pcapng` in [wireshark/](../wireshark/).
- [ ] Add the expanded Wireshark Reply screenshot showing Client Identifier and IA Address.
- [ ] Add full-resolution screenshots to [screenshots/](../screenshots/).
- [ ] Repeat and capture the final R2 OSPFv3 neighbor and H1-to-ISP-LAB baseline checks.
- [ ] Verify DHCP6's static `ens3` address survives a complete server reboot.
- [ ] Export and reopen the native GNS3 project if required by the professor.

Do not mark these remaining packaging checks as complete until the corresponding files and results are present.
