# Lab 06 – DNS Validation, Email and Domain Control

**University manual:** Laboratory 05 – DNS: Validation, Email and Domain Control  
**Platform:** GNS3, QEMU, Debian 12, BIND9, Unbound and FRRouting  
**DNS zone:** `campus.test`  
**Checkpoint:** C4

## 1. Overview

This laboratory extends the existing IPv6 network with DNS services. BIND9 provides authoritative DNS for the private `campus.test` zone, while Unbound validates DNSSEC responses for clients.

The lab also covers DNSSEC negative testing, SPF, DKIM, an offline DNS-01 challenge and DNS hosting migration from NS to NS2.

## 2. Network Topology

The original R1–R2–R4 IPv6 network and OSPFv3 routing are retained. The DNS servers and client machines use the service LAN `2001:db8:10:2::/64`, with R2 as the default gateway.

<!-- Add the topology screenshot as topology/topology.png, then uncomment the image below. -->
<!-- ![Lab 06 DNS topology](topology/topology.png) -->

## 3. IPv6 Addressing Plan

| Node | IPv6 address | Role |
|---|---|---|
| R2 | `2001:db8:10:2::1/64` | Service LAN gateway |
| NS | `2001:db8:10:2::53/64` | Authoritative DNS – BIND9 |
| RES | `2001:db8:10:2::54/64` | Validating resolver – Unbound |
| NS2 | `2001:db8:10:2::55/64` | Secondary DNS host for migration test |
| CL | Service LAN | SPF and DKIM testing |
| Host-1 | Service LAN | DNS client verification |

## 4. Implementation

1. Configure the `campus.test` zone on NS.
2. Generate DNSSEC KSK/ZSK keys and sign the zone.
3. Configure RES with the public KSK trust anchor.
4. Verify DNSSEC validation and negative tests.
5. Publish the SPF record and test sender IP results.
6. Publish the DKIM public key and verify message integrity.
7. Demonstrate an offline DNS-01 challenge.
8. Migrate the signed zone to NS2 and verify that DNSSEC validation continues.

## 5. Verification and Results

The lab evidence includes:

- Authoritative DNS answers from NS and validated answers from RES.
- DNSSEC rejection of modified zone data and an incorrect trust anchor.
- SPF pass/fail evaluation for two sender IP addresses.
- DKIM verification returning `True` for the original message and `False` after modification.
- DNS-01 TXT publication and authenticated removal.
- NS-to-NS2 DNS hosting migration, with the AD flag preserved.
- Final client name-resolution checks through RES.

The DNS-01 exercise uses offline test values and does not issue a public certificate. Registrar transfer is discussed conceptually; no live registrar transfer is performed.

## 6. Repository Contents

- [Documentation](documentation/README.md) – technical report and evidence appendix.
- [Configurations](configurations/README.md) – non-secret server and client configurations.
- [Evidence](evidence/README.md) – screenshots and evidence index.
- [Results](results/README.md) – test outcomes.
- [Topology](topology/README.md) – addressing and GNS3 project information.

## 7. GNS3 Project

The portable GNS3 export is too large for a normal GitHub upload and will be shared separately. The download link and import notes will be added to [GNS3 Project Information](topology/GNS3-project.md).

## 8. Security Note

Do not upload DNSSEC private keys, DKIM private keys, passwords or transfer tokens. Only public keys and non-secret configuration files should be included in this repository.
