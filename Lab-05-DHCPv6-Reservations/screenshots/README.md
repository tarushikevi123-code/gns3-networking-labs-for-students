# Screenshots and Evidence Index

Visual verification for **Laboratory 03: DHCPv6 Address Reservations** (Checkpoint C1 → C2). All screenshots are stored in this directory and captured with sensitive credentials excluded.

---

## Recorded Lab Identifiers

| Parameter | Observed Value | Source |
| :--- | :--- | :--- |
| **Client (`CL`) Interface** | `ens3` (MAC `0c:a7:b4:2c:00:00`) | `ip -br link` / `ip -6 addr` |
| **Client DUID (DUID-LLT)** | `00:01:00:01:32:af:28:87:0c:a7:b4:2c:00:00` | `/var/lib/dhcp/dhclient6.leases` & Wireshark |
| **Client IAID** | `b4:2c:00:00` | `dhclient -6 -v -1 ens3` (`IA_NA`) |
| **Client SLAAC Address** | `2001:db8:10:2:ea7:b4ff:fe2c:0/64` | Router Advertisement from `R2` (`eth1`) |
| **Client Reserved DHCPv6 Address** | `2001:db8:10:2::120/128` | `kea-dhcp6-server` DUID reservation |
| **Dynamic DHCPv6 Pool** | `2001:db8:10:2::200` – `2001:db8:10:2::2ff` | `/etc/kea/kea-dhcp6.conf` (unused fallback) |
| **DHCPv6 Server (`DHCP6`)** | `2001:db8:10:2::20/64` (`ens3`) | Server ID `00:01:00:01:32:af:26:f5:0c:f0:b6:24:00:00` |
| **Default Router Source** | `R2` (`eth1`: `2001:db8:10:2::1/64`) | Learned via RA (`A=1`, `M=1`) |

---

## Evidence Index

| # | File | Node | Verification Scope | Status |
| :-: | :--- | :--- | :--- | :--- |
| 01 | [`01-baseline-c1-and-r2-ra.webp`](#01--baseline-c1-ospfv3--r2-managed-ra-configuration) | `R2` | OSPFv3 `Full` adjacencies (`R1`, `R4`) and `eth1` `managed-config-flag` | Uploaded |
| 02 | [`02-dhcp6-static-address.webp`](#02--dhcp6-static-ipv6-address--default-route) | `DHCP6` | `ens3` configured with `2001:db8:10:2::20/64` and gateway `::1` | Uploaded |
| 03 | [`03-kea-service-running.webp`](#03--kea-dhcpv6-service-startup) | `DHCP6` | Kea 2.2.0 active, listening on `ens3` for `2001:db8:10:2::/64` | Uploaded |
| 04 | [`04-kea-config-validation.webp`](#04--kea-configuration-syntax-validation) | `DHCP6` | `kea-dhcp6 -t` validation of subnet, pool, lifetimes, and DUID reservation | Uploaded |
| 05 | [`05-cl-first-reservation.webp`](#05--initial-dhcpv6-reservation-on-cl) | `CL` | Initial Solicit/Advertise/Request/Reply; `::120` bound alongside SLAAC | Uploaded |
| 06 | [`06-cl-after-reboot.webp`](#06--post-reboot-dhcpv6-persistence-on-cl) | `CL` | Post-reboot Confirm/Reply retaining `::120` with preserved DUID lease file | Uploaded |
| 07 | [`07-wireshark-renew-reply.webp`](#07--wireshark-dhcpv6-packet-capture) | `CL` | Packet capture showing Client Identifier (DUID) and `IA Address ::120` | Uploaded |
| 08 | [`08-h1-to-isp-connectivity.webp`](#08--end-to-end-reachability-to-isp-target) | `H1` | Baseline/C2 reachability check to `2001:db8:ffff::1` (`0%` loss) | Uploaded |
| 09 | [`09-h1-to-h2-connectivity.webp`](#09--inter-vlan-reachability-h1-to-h2) | `H1` | Baseline/C2 reachability check to `H2` (`2001:db8:10:2::10`, `0%` loss) | Uploaded |

---

## Visual Evidence

### 01 — Baseline C1 OSPFv3 & R2 Managed RA Configuration
![Baseline C1 and R2 RA](./01-baseline-c1-and-r2-ra.webp)
* **Node / Interface:** `R2` (`eth0`, `eth1`, `eth2`)
* **Command:** `vtysh -c 'show ipv6 ospf6 neighbor'` and `vtysh -c 'show running-config'`
* **Verified Result:** `R1` (`eth0`) and `R4` (`eth2`) are in `Full` OSPFv3 state; `eth1` advertises `2001:db8:10:2::/64` with both Autonomous (`A`) and Managed (`M`) flags enabled.

### 02 — DHCP6 Static IPv6 Address & Default Route
![DHCP6 Static Address](./02-dhcp6-static-address.webp)
* **Node / Interface:** `DHCP6` (`ens3`)
* **Command:** `ip -6 addr show dev ens3` and `ip -6 route`
* **Verified Result:** `ens3` is `UP` with static global address `2001:db8:10:2::20/64` and default route via `2001:db8:10:2::1`.

### 03 — Kea DHCPv6 Service Startup
![Kea Service Running](./03-kea-service-running.webp)
* **Node / Interface:** `DHCP6` (`ens3`)
* **Command:** `journalctl -u kea-dhcp6-server -n 15 --no-pager`
* **Verified Result:** `kea-dhcp6-server` (v2.2.0) started cleanly, opened `memfile` lease persistence, and bound to `ens3` for `2001:db8:10:2::/64`.

### 04 — Kea Configuration Syntax Validation
![Kea Config Validation](./04-kea-config-validation.webp)
* **Node / Interface:** `DHCP6` (`/etc/kea/kea-dhcp6.conf`)
* **Command:** `kea-dhcp6 -t /etc/kea/kea-dhcp6.conf`
* **Verified Result:** Configuration parsed with zero errors (`valid-lifetime: 1800`, `preferred-lifetime: 900`, pool `::200-::2ff`, reservation `::120`).

### 05 — Initial DHCPv6 Reservation on CL
![Initial DHCPv6 Reservation](./05-cl-first-reservation.webp)
* **Node / Interface:** `CL` (`ens3`)
* **Command:** `dhclient -6 -v -1 ens3` and `ip -6 addr show dev ens3`
* **Verified Result:** Server matched DUID `00:01:00:01:32:af:28:87:0c:a7:b4:2c:00:00` (`IAID b4:2c:00:00`) and assigned `2001:db8:10:2::120/128` alongside SLAAC address `2001:db8:10:2:ea7:b4ff:fe2c:0/64`.

### 06 — Post-Reboot DHCPv6 Persistence on CL
![Post-Reboot DHCPv6 Lease](./06-cl-after-reboot.webp)
* **Node / Interface:** `CL` (`ens3`)
* **Command:** `reboot` → `dhclient -6 -v -1 ens3` → `ip -6 addr show dev ens3`
* **Verified Result:** With `/var/lib/dhcp/dhclient6.leases` preserved across reboot, `CL` sent the same DUID and received `2001:db8:10:2::120/128` again rather than an address from the dynamic `::200-::2ff` pool.

### 07 — Wireshark DHCPv6 Packet Capture
![Wireshark Renew and Reply](./07-wireshark-renew-reply.webp)
* **Node / Interface:** `CL` (`ens3`, UDP ports `546`/`547`)
* **Filter:** `dhcpv6`
* **Verified Result:** `Renew` and `Reply` frames confirm Client Identifier `00:01:00:01:32:af:28:87:0c:a7:b4:2c:00:00` and `IA Address: 2001:db8:10:2::120`.

### 08 — End-to-End Reachability to ISP Target
![H1 to ISP Ping](./08-h1-to-isp-connectivity.webp)
* **Node / Interface:** `H1`
* **Command:** `ping -6 -c 3 2001:db8:ffff::1`
* **Verified Result:** `3 packets transmitted, 3 received, 0% packet loss`, confirming OSPFv3 default routing to `ISP-LAB` remains intact at Checkpoint C2.

### 09 — Inter-VLAN Reachability (H1 to H2)
![H1 to H2 Ping](./09-h1-to-h2-connectivity.webp)
* **Node / Interface:** `H1`
* **Command:** `ping -6 -c 3 2001:db8:10:2::10`
* **Verified Result:** `3 packets transmitted, 3 received, 0% packet loss`, confirming end-to-end connectivity across `R1` and `R2` into the `2001:db8:10:2::/64` service LAN.

---

## Checkpoint C2 Verification Question

**Why does a working SLAAC address not prove the reservation works?**  
SLAAC is stateless: `CL` derives `2001:db8:10:2:ea7:b4ff:fe2c:0/64` locally from `R2`'s Router Advertisement prefix (`A=1`) without communicating with `DHCP6`. A valid SLAAC address only confirms Layer 2 connectivity and RA reception; it does not verify that `kea-dhcp6-server` is running, that `R2` sets the Managed (`M=1`) flag, or that Kea matched `CL`'s DUID to allocate `2001:db8:10:2::120` instead of a dynamic pool address.
