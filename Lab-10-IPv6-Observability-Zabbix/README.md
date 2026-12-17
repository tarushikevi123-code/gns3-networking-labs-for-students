# Lab 10 – IPv6 Observability and Service Health Monitoring (Zabbix 8.0.0)

**University manual:** Laboratory 09 – Elective 2, Observability  
**Monitoring platform:** Zabbix 8.0.0  
**Monitoring node:** Ubuntu VMware VM – `2001:db8:10:2::80`  
**Starting checkpoint:** C6  
**Monitored service:** `web.campus.test:8080`  
**Service VIP:** `2001:db8:10:2::70`

## 1. Overview

This laboratory adds IPv6 service monitoring to the existing GNS3 campus network. Zabbix 8.0.0 performs two independent server-side checks against the HAProxy virtual service:

- ICMPv6 Simple check for Layer-3 VIP reachability.
- HTTP Agent check through `web.campus.test:8080` for Layer-7 application availability.

The project demonstrates why a reachable virtual IP does not necessarily mean that the application behind it is healthy. The monitoring platform was implemented with Zabbix 8.0.0 as the instructor-approved alternative to the Icinga 2 core exercise in the university manual.

## 2. Network Topology

The C6 GNS3 topology is retained. The Ubuntu monitoring VM is connected to the service LAN through a VMware host-only network (VMnet2) and the GNS3 VM Cloud node. The Cloud node uses the GNS3 VM's `eth1` interface connected to SW2.

![Lab 10 IPv6 observability topology](topology/topology.png)

MON uses the internal DNS resolver RES for `campus.test` while retaining its normal Internet DNS on the separate management interface. The monitored service name resolves to the shared HAProxy VIP, not to an individual backend.

## 3. IPv6 Addressing and Service Inventory

All short addresses below belong to `2001:db8:10:2::/64`.

| Node / service | IPv6 address | Role |
|---|---|---|
| R2 | `2001:db8:10:2::1` | Service LAN gateway |
| H2 / Host-2 | `2001:db8:10:2::10` | HTTP backend 1 |
| RES | `2001:db8:10:2::54` | Internal DNSSEC-validating resolver |
| FILE | `2001:db8:10:2::60` | HTTP backend 2 |
| HAProxy VIP | `2001:db8:10:2::70` | Shared web service address |
| LB-1 | `2001:db8:10:2::71` | Load balancer 1 |
| LB-2 | `2001:db8:10:2::72` | Load balancer 2 |
| MON | `2001:db8:10:2::80` | Ubuntu VM running Zabbix 8.0.0 |

**DNS:** `web.campus.test AAAA 2001:db8:10:2::70`  
**HTTP service:** TCP port `8080`  
**Backend marker services:** TCP port `8081`

## 4. Zabbix Configuration

A host named `campus-web` was added to the `Linux servers` host group and monitored by the Zabbix server.

| Item | Type | Key / target | Purpose |
|---|---|---|---|
| VIP ICMPv6 Ping | Simple check | `icmpping[,3,200,,1000]` | Tests the numeric VIP |
| HTTP-via-DNS | HTTP agent | `http://web.campus.test:8080/` | Tests DNS resolution and HTTP response |

The ICMP item uses three packets, a 200 ms packet interval and a 1000 ms timeout. The HTTP item retrieves response headers as text, follows redirects and polls every 10 seconds. Required status codes are intentionally left blank so an HTTP 503 response is stored and can be evaluated by a trigger rather than making the item unsupported.

Two High-severity triggers evaluate the last three values:

- VIP unreachable: three consecutive ICMPv6 results equal to zero.
- HTTP outage: the last three HTTP responses contain no `200 OK`.

The exact item and trigger settings are documented in [Zabbix configuration](configurations/Zabbix/README.md).

## 5. Controlled Failure and Recovery Test

The four-stage experiment separates backend availability from virtual-IP reachability.

| Stage | Action | HTTP result | ICMPv6 VIP | Zabbix state |
|---|---|---|---|---|
| 1. Baseline | H2 and FILE markers running | HTTP 200 | 1 (OK) | Both checks OK |
| 2. One backend down | Stop H2 marker | HTTP 200 via FILE | 1 (OK) | Both checks OK |
| 3. Both backends down | Stop FILE marker; keep both load balancers running | HTTP 503 | 1 (OK) | HTTP PROBLEM; ICMP OK |
| 4. Recovery | Restart FILE marker and H2 socat service | HTTP 200; H2/FILE alternate | 1 (OK) | HTTP RESOLVED |

During the complete backend outage, the VIP remained reachable while HAProxy returned HTTP 503. Zabbix raised the HTTP trigger without raising the ICMPv6 trigger. This confirms that the checks distinguish Layer-3 reachability from Layer-7 service availability.

The recorded Zabbix event opened at `11:58:45` and resolved at `12:01:55`, giving a total trigger-active duration of `3 minutes 10 seconds`. The appendix also contains an intermediate event screenshot showing the problem after 1 minute 7 seconds; this was captured while the event was still active.

The exact time from the backend stop command to the first hard trigger was not recorded separately, so the 3m10s value is the event duration, not a measured detection latency.

## 6. Troubleshooting and Remediation

The implementation required several corrections:

- Reconnected the GNS3 Cloud node to the correct VMnet2-facing GNS3 VM interface (`eth1`) so MON could reach the service LAN.
- Configured split DNS on the Ubuntu lab interface using RES (`2001:db8:10:2::54`) and the routing domain `~campus.test`.
- Corrected the monitored URL to use HAProxy's actual TCP port `8080`, not port `80`.
- Replaced the failed Host-2 Python marker approach with a `socat`-based HTTP marker listener on `[2001:db8:10:2::10]:8081`.
- Changed the HTTP Agent item's information type to Text and removed Markdown brackets from the URL so Zabbix could store the HTTP response headers, including 503.

## 7. Repository Contents

- [Documentation](documentation/README.md) – final 10-page Zabbix 8.0.0 appendix.
- [Configurations](configurations/README.md) – Ubuntu split DNS, Zabbix items/triggers and backend marker notes.
- [Evidence](evidence/README.md) – screenshots from the appendix.
- [Results](results/README.md) – four-stage test matrix and event timeline.
- [Topology](topology/README.md) – GNS3/VMware connection and addressing.

## 8. Scope and Notes

The university manual presents Icinga 2 as its core active-check implementation and Netdata/Prometheus/Grafana as an extension. This submission uses Zabbix 8.0.0 for the active host and HTTP monitoring checks, with instructor approval. The appendix does not claim that the separate Netdata/Prometheus/Grafana extension was deployed.

The monitoring VM is an Ubuntu VMware guest connected through VMnet2 and a GNS3 Cloud node, rather than a Debian 12 QEMU guest as described in the manual. This implementation difference is documented for reproducibility.

Do not upload passwords, API tokens, private keys or Zabbix database credentials.
