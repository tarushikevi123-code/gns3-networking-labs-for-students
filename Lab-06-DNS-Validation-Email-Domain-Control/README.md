# Lab 06 – DNS Validation, Email and Domain Control

**University manual:** Laboratory 05 – DNS: Validation, Email and Domain Control  
**Platform:** GNS3, QEMU, Debian 12, BIND9 and Unbound  
**DNS zone:** `campus.test`  
**Checkpoint:** C4

## 1. Overview

This laboratory extends the existing IPv6 network with DNS services. BIND9 is used as the authoritative DNS server, while Unbound performs DNSSEC validation for clients.

The laboratory also covers DNSSEC negative testing, SPF, DKIM, an offline DNS-01 challenge and DNS hosting migration.

## 2. Network Topology

The existing R1–R2–R4 IPv6 network and OSPFv3 routing are retained. The DNS servers are connected to the service LAN through Switch1, with R2 providing the default gateway.
<img width="1280" height="771" alt="image" src="https://github.com/user-attachments/assets/ec2d3af5-b570-4f95-9f1a-bef62fc34114" />


## 3. IPv6 Addressing Plan

| Node | IPv6 address | Role |
|---|---|---|
| R2 | `2001:db8:10:2::1/64` | Service LAN gateway |
| NS | `2001:db8:10:2::53/64` | Authoritative DNS (BIND9) |
| RES | `2001:db8:10:2::54/64` | DNSSEC-validating resolver (Unbound) |
| NS2 | `2001:db8:10:2::55/64` | Secondary DNS host for migration |
| CL | Service LAN | SPF and DKIM testing |
| Host-1 | Service LAN | DNS client verification |

## 4. Implementation

- Configured the `campus.test` DNS zone on NS.
- Generated DNSSEC keys and signed the zone.
- Configured the KSK trust anchor and DNSSEC validation on RES.
- Tested invalid signatures and an incorrect trust anchor.
- Published SPF and DKIM records and tested sender authorization and message integrity.
- Demonstrated an offline DNS-01 challenge.
- Migrated the signed zone to NS2 and tested DNSSEC validation after the change.

## 5. Verification

The tests demonstrated successful authoritative DNS responses, DNSSEC validation, rejection of invalid DNSSEC data, SPF pass/fail results, DKIM tamper detection and DNS hosting migration while preserving the AD flag.

The DNS-01 challenge used offline test values and did not issue a public certificate. Registrar transfer was discussed conceptually; no live transfer was performed.

## 6. Repository Contents

- [Documentation](documentation/README.md) – technical report and evidence appendix.
- [Configurations](configurations/README.md) – non-secret server and client configurations.
- [Evidence](evidence/README.md) – screenshots and evidence index.
- [Results](results/README.md) – test outcomes.
- [Topology](topology/README.md) – addressing and GNS3 project information.

## 7. GNS3 Project

The portable GNS3 project is shared separately because of its file size. The download link and import instructions will be added to [GNS3 Project Information](topology/GNS3-project.md).

## 8. Security Note

Do not upload DNSSEC private keys, DKIM private keys, passwords or transfer tokens. Only public keys and non-secret configuration files should be included.
