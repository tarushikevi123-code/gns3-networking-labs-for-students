# GNS3 Networking Laboratories

## Project Overview

This repository contains practical networking laboratories implemented using GNS3, Linux-based network nodes and Docker environments.

The laboratories focus on routing protocols, IPv6 networking, Ethernet frame analysis, DNS services, network security and packet inspection.

Each laboratory includes its own network topology, configurations, practical implementation, testing procedures and technical documentation.

## Laboratories

### Lab 01 – IPv6 Static Routing

**Platform:** GNS3, Linux

- IPv6 addressing and interface configuration.
- IPv6 forwarding on Linux routers.
- Static IPv6 route configuration.
- Neighbor Discovery Protocol (NDP).
- End-to-end connectivity testing.
- Route failure simulation and troubleshooting.
- External IPv6 connectivity through an ISP router.

### Lab 02 – Dynamic IPv6 Routing with OSPFv3

**Platform:** GNS3, Docker, Linux, FRRouting (FRR)

- OSPFv3 configuration and implementation.
- IPv6 dynamic routing using Area 0.
- Router IDs and passive interfaces.
- OSPF neighbor and routing table verification.
- Link-state database analysis.
- Default route origination and withdrawal.
- Routing failure experiments and troubleshooting.

### Lab 03 – Ethernet Frames, IPv4, ICMP, TTL and Spoofing

**Platform:** GNS3, Linux, Python, Scapy, Wireshark

- Ethernet II frame structure and analysis.
- Layer 2 MAC addressing and Layer 3 IPv4 addressing.
- Custom Ethernet frame generation using Scapy.
- Ethernet/IP/ICMP encapsulation.
- ICMP Echo Request and Reply analysis.
- TTL behaviour during packet forwarding.
- Controlled source-IP spoofing in an isolated laboratory network.
- Packet inspection using Wireshark and tcpdump.

### Lab 04 – IPv6 Stateless Address Autoconfiguration (SLAAC)

**Platform:** GNS3, QEMU, Debian 12, FRRouting (FRR), Wireshark

- IPv6 Stateless Address Autoconfiguration (SLAAC).
- Router Advertisement configuration and analysis.
- Prefix Information Option, L/A flags and lifetimes.
- Default-router discovery through Router Lifetime.
- Debian 12 QEMU client configuration.
- End-to-end IPv6 connectivity verification through the existing OSPFv3 network.

### Lab 05 – DHCPv6 Address Reservations

**Platform:** GNS3, QEMU, Debian 12, Kea DHCPv6 Server, FRRouting (FRR), Wireshark

- Managed DHCPv6 alongside the existing SLAAC configuration.
- DHCPv6 client identification using DUID and IAID.
- Kea DHCPv6 server configuration.
- DUID-based IPv6 address reservation.
- Verification of the first allocation and reboot persistence.
- DHCPv6 packet inspection using Wireshark.

**University manual:** Communication Systems – Laboratory 03, “DHCPv6: Address Reservations”. The repository uses Lab 05 to maintain its existing project numbering.

### Lab 06 – DNS Validation, Email and Domain Control

**Platform:** GNS3, QEMU, Debian 12, BIND9, Unbound, ldns, OpenSSL, Python

- Authoritative DNS configuration with BIND9.
- DNSSEC zone signing and validation with Unbound.
- DNSSEC negative tests using modified zone data and an incorrect trust anchor.
- SPF sender-IP evaluation and DKIM message-integrity verification.
- Offline ACME DNS-01 challenge demonstration.
- DNS hosting migration from NS to NS2 while preserving DNSSEC validation.

**University manual:** Communication Systems – Laboratory 05, “DNS: Validation, Email and Domain Control”. The repository uses Lab 06 to keep its portfolio numbering consistent.

### Lab 07 – File Access: WebDAV, SFTP and SMB

**Platform:** GNS3, QEMU, Debian 12, Apache2, OpenSSH and Samba

- WebDAV file access over HTTPS with certificate validation.
- SFTP file transfer using SSH public-key authentication.
- Encrypted SMBv3 read-only file sharing.
- Authentication and denied-write verification.
- SHA-256 comparison of files downloaded through all three protocols.

**University manual:** Communication Systems – Laboratory 06, “File Access: WebDAV, SFTP and SMB”. The repository uses Lab 07 because Lab 06 is already assigned to the DNS laboratory.

### Lab 08 – Load Balancing and High Availability

**Platform:** GNS3, QEMU, Debian 12, HAProxy, Keepalived and FRRouting (FRR)

- IPv6 Layer-7 load balancing with HAProxy.
- Two HTTP backends with distinct response markers.
- Round-robin scheduling and backend health checks.
- Shared virtual IPv6 address managed by VRRPv3.
- Backend outage and recovery testing.
- High-availability frontend configuration using Keepalived.

**University manual:** Communication Systems – Laboratory 07, “Load Balancing and High Availability”. The repository uses Lab 08 because Lab 06 and Lab 07 are already assigned to DNS and File Access.

### Lab 09 – VPN: WireGuard and Managed Peers

**Platform:** GNS3, Linux, WireGuard, tcpdump

- IPv6 point-to-point encrypted overlay tunnel between Host-1 and ISP-LAB.
- Curve25519 public/private key generation and peer authentication.
- WireGuard AllowedIPs and host-route configuration.
- Underlay and overlay packet inspection with tcpdump.
- Controlled tunnel failure with fail-closed routing.
- Persistent tunnel startup and key preservation after restart.

**University manual:** Communication Systems – Laboratory 08, Elective 1, “VPN: WireGuard and Managed Peers”. The repository uses Lab 09 because Lab 08 is already assigned to Load Balancing and High Availability.

### Lab 10 – IPv6 Observability and Service Health Monitoring (Zabbix 8.0.0)

**Platform:** GNS3, Ubuntu VM, Zabbix 8.0.0, HAProxy, IPv6 and split DNS

- Server-side ICMPv6 monitoring of the HAProxy virtual IP.
- HTTP monitoring through the DNS name `web.campus.test:8080`.
- Independent Layer-3 and Layer-7 triggers with three-failure evaluation.
- Four-stage testing: baseline, one backend down, both backends down and recovery.
- Root-cause troubleshooting for GNS3 Cloud bridging, split DNS, HTTP port and backend marker service.
- Timestamped Zabbix problem and recovery evidence.

**University manual:** Communication Systems – Laboratory 09, Elective 2, “Observability: Icinga 2, Grafana and Netdata”. This portfolio implementation uses the instructor-approved Zabbix 8.0.0 alternative for active service monitoring.

## Technologies and Tools

- GNS3, Docker and QEMU
- Linux (Ubuntu / Debian)
- IPv4 and IPv6
- Static Routing and OSPFv3
- FRRouting (FRR)
- BIND9 and Unbound
- DNSSEC, SPF and DKIM
- HAProxy, Keepalived and VRRPv3
- WireGuard and VPN overlays
- Zabbix 8.0.0
- Python and Scapy
- Wireshark and tcpdump

## Repository Structure

Each laboratory has a separate directory containing its topology information, configurations, screenshots, results and documentation.

## Project Status

Labs 01–10 are organized in this repository. Lab 10 covers IPv6 Observability and Service Health Monitoring using Zabbix 8.0.0.

---

**Project Area:** Network Engineering / Routing & Switching / Network Services and Security

**Platform:** GNS3
