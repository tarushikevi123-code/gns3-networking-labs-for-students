# Lab 06 – DNS Validation, Email and Domain Control

**University manual:** Laboratory 05 – DNS: Validation, Email and Domain Control  
**Platform:** GNS3, QEMU, Debian 12, BIND9 and Unbound  
**DNS zone:** `campus.test`  
**Checkpoint:** C4

## Overview

This laboratory extends the existing IPv6 network with DNS services. BIND9 provides authoritative DNS for the private `campus.test` zone, while Unbound validates DNSSEC responses for clients.

The lab also demonstrates SPF, DKIM, an offline DNS-01 challenge and migration of DNS hosting from NS to NS2.

## Network and addressing

All DNS servers are connected to the existing service LAN (`2001:db8:10:2::/64)).

| Node | IPv6 address | Role |
|---|---|---|
| NS | `2001:db8:10:2::53/64` | Authoritative DNS (BIND9) |
| RES | `2001:db8:10:2::54/64` | Validating resolver (Unbound) |
| NS2 | `2001:db8:10:2::55/64` | Secondary host for migration test |
| CL | Service LAN | SPF and DKIM tests |
| Host-1 | Service LAN | DNS client verification |
| R2 | `2001:db8:10:2::1/64` | Service LAN gateway |

The existing R1–R2–R4 OSPFv3 network is retained.

## Main exercises

1. Configure the `campus.test` zone on NS and sign it with DNSSEC.
2. Configure RES with the public KSK trust anchor and validate DNS answers.
3. Test rejection of modified zone data and an incorrect trust anchor.
4. Evaluate SPF sender IPs and verify DKIM message signatures.
5. Publish and remove an offline DNS-01 challenge record.
6. Move authoritative service to NS2 and confirm DNSSEC validation continues.
7. Restore RES to NS and verify client name resolution for Checkpoint C4.

## Results

The submitted evidence records successful DNSSEC validation, DNSSEC negative controls, SPF pass/fail results, DKIM verification of an original and modified message, DNS-01 publication and cleanup, and DNS hosting migration to NS2.

The DNS-01 exercise uses offline test values; it does not obtain a public certificate. Registrar transfer is discussed conceptually and is not performed.

## Repository contents

- [Documentation](documentation/README.md) – technical report and evidence appendix.
- [Configurations](configurations/README.md) – non-secret server and client configurations.
- [Evidence](evidence/README.md) – screenshots and evidence index.
- [Results](results/README.md) – test outcomes.
- [Topology](topology/README.md) – addressing and GNS3 project information.

## GNS3 project

The portable GNS3 export is large and will be shared separately. The download link and import notes will be added in [topology/GNS3-project.md](topology/GNS3-project.md) when the final export is ready.

## Security note

Do not commit DNSSEC private keys, DKIM private keys, passwords or transfer tokens. Only public keys and non-secret configuration material may be shared.
