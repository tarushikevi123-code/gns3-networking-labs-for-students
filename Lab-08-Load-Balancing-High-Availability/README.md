# Lab 08 – Load Balancing and High Availability

**University manual:** Laboratory 07 – Load Balancing and High Availability  
**Platform:** GNS3, Debian 12, Docker, HAProxy, Keepalived and FRRouting  
**Starting checkpoint:** C5  
**Target checkpoint:** C6  
**Virtual service:** `web.campus.test` – `2001:db8:10:2::70`

## 1. Overview

This laboratory extends the existing IPv6 campus network with a highly available HTTP service. Two load balancers (LB1 and LB2) provide the same service address, while HAProxy distributes requests between two backends: H2 and FILE.

Keepalived uses VRRPv3 to manage ownership of the shared virtual IPv6 address (VIP). The client continues to use `web.campus.test` when the active load-balancer node changes.

## 2. Network Topology

The C5 topology is extended with a second Ethernet switch. Switch2 is connected to Switch1, and both load balancers are attached to the service LAN. The existing routers, DNSSEC resolver and FILE services remain in place.

<img width="1242" height="867" alt="image" src="https://github.com/user-attachments/assets/6ab92177-6a14-4b16-bf7f-33510acd20ac" />


Host-1 sends requests to `http://web.campus.test:8080/`. HAProxy forwards them to H2 or FILE on TCP port `8081`.

## 3. IPv6 Addressing Plan

All short addresses below belong to the service LAN `2001:db8:10:2::/64`, unless otherwise stated.

| Node | IPv6 address | Role |
|---|---|---|
| Host-1 | `2001:db8:10:3::2/64` | HTTP test client |
| R1 | `2001:db8:10:3::1/64` | Client LAN gateway |
| R2 | `2001:db8:10:2::1/64` | Service LAN gateway |
| H2 | `2001:db8:10:2::10/64` | Backend 1 – HTTP marker |
| NS | `2001:db8:10:2::53/64` | Authoritative DNS |
| RES | `2001:db8:10:2::54/64` | DNSSEC-validating resolver |
| FILE | `2001:db8:10:2::60/64` | Backend 2 – HTTP marker; retains C5 services |
| VIP | `2001:db8:10:2::70/64` | Shared virtual service address |
| LB1 | `2001:db8:10:2::71/64` | Primary load balancer; VRRP priority 150 |
| LB2 | `2001:db8:10:2::72/64` | Backup load balancer; VRRP priority 100 |

The VRRP instance also uses the link-local virtual address `fe80::66/64` and VRID `66`.

## 4. Implementation

- Added Switch2 to extend the existing service LAN for LB1 and LB2.
- Published `web.campus.test` as an AAAA record pointing to the VIP and refreshed the DNSSEC-signed zone.
- Configured H2 and FILE to serve different text markers on TCP port `8081`.
- Configured HAProxy on both load balancers to listen on TCP port `8080`, use round-robin scheduling and check backend health.
- Configured Keepalived with native IPv6 VRRPv3 to manage the shared VIP.

## 5. Verification

The supplied C6 evidence records:

- Round-robin responses from H2 and FILE through `web.campus.test:8080`.
- Backend failure testing: after the H2 marker service was stopped, requests were served by FILE.
- Backend recovery: after H2 was restored, responses alternated between H2 and FILE again.
- C5 regression testing: authenticated HTTPS/WebDAV access to FILE still returned the reference content.

The appendix describes the VRRPv3 frontend failover procedure. It does not report a measured VIP recovery time because a before-and-after VIP-owner capture was not included in the supplied terminal evidence. Add direct LB1/LB2 ownership screenshots if a measured takeover result is required.

## 6. Repository Contents

- [Documentation](documentation/README.md) – enhanced C6 technical appendix.
- [Configurations](configurations/README.md) – HAProxy, Keepalived, backend, DNS and client notes.
- [Evidence](evidence/README.md) – topology and test screenshots.
- [Results](results/README.md) – round-robin, failure and regression test outcomes.
- [Topology](topology/README.md) – switch expansion, addressing and GNS3 project information.

## 7. GNS3 Project

The lab starts from a copy of the saved C5 project. The portable C6 export and its import notes will be linked in [GNS3 Project Information](topology/GNS3-project.md).

## 8. Security and Project Notes

Keep VRRP on the isolated service LAN; do not bridge its multicast traffic onto the wider campus network. Do not upload passwords, private keys or transfer tokens. The existing FILE WebDAV, SFTP and SMB services must remain unchanged.
