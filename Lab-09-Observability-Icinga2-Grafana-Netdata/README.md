# Lab 09 – Observability: Icinga 2, Grafana and Netdata

**University manual:** Laboratory 09 – Elective 2  
**Platform:** GNS3, Debian 12, Icinga 2, Netdata, Prometheus and Grafana  
**Starting checkpoint:** C6 (C7 is optional)  
**Monitoring node:** MON – `2001:db8:10:2::80/64`

## 1. Overview

This laboratory adds monitoring to the existing IPv6 campus network. Icinga 2 performs active host and HTTP checks, allowing network reachability to be distinguished from actual application availability.

The optional extension adds Netdata on FILE, Prometheus for metrics collection and Grafana for visualization. The WireGuard VPN from C7 is not required.

## 2. Network Topology

Start from a copy of the saved C6 GNS3 project. Connect the new Debian 12 QEMU monitoring guest (MON) to SW2 and use RES for DNS resolution.

![Lab 09 observability topology](topology/topology.png)

The monitoring node checks the virtual web service at `web.campus.test:8080`. FILE remains the second HTTP backend and also provides system metrics in the optional extension.

## 3. IPv6 Addressing Plan

All short addresses below belong to the service LAN `2001:db8:10:2::/64), unless stated otherwise.

| Node | IPv6 address | Role |
|---|---|---|
| R2 | `2001:db8:10:2::1/64` | Service LAN gateway |
| MON | `2001:db8:10:2::80/64` | Monitoring server |
| RES | `2001:db8:10:2::54/64` | DNSSEC-validating resolver |
| FILE | `2001:db8:10:2::60/64` | HTTP backend and optional Netdata agent |
| H2 | `2001:db8:10:2::10/64` | HTTP backend |
| Web VIP | `2001:db8:10:2::70/64` | Virtual HTTP service |
| Host-1 | `2001:db8:10:3::2/64` | Existing client LAN test host |

MON uses RES (`2001:db8:10:2::54`) for DNS. New static servers on SW2 use prefix length /64 and gateway `2001:db8:10:2::1`.

## 4. Core Implementation – Icinga 2

- Install `icinga2`, `monitoring-plugins`, `dnsutils` and `curl` on MON.
- Verify that `web.campus.test` resolves to the VIP and that HTTP returns a backend marker.
- Configure a host check for the numeric VIP and a separate HTTP service check using the hostname.
- Validate the Icinga configuration before restarting the service.
- Measure the transition to a hard failure and subsequent recovery.

The two probes are intentionally separate: the host check tests VIP reachability, while the HTTP check tests name resolution and the application response.

## 5. Failure and Recovery Tests

1. **Baseline:** both backend markers are available and the HTTP service is healthy.
2. **One backend stopped:** HAProxy should continue serving requests through the remaining backend, so the HTTP service should remain available.
3. **Both backends stopped:** the VIP may still answer, but HAProxy should return HTTP 503. Icinga should report a hard failure after the configured failed attempts.
4. **Recovery:** restart both marker services and record the time until the HTTP service returns to OK.

Record the intervention time, Icinga state transition and recovery time. Do not treat a healthy ping to the VIP as proof that the HTTP application is available.

## 6. Optional Extension – Netdata, Prometheus and Grafana

- Install and run the Netdata agent locally on FILE, bound to its lab IPv6 address.
- Install Prometheus and Grafana OSS as services on MON.
- Add FILE's Netdata endpoint as a Prometheus scrape target.
- Check the target using `up{job="file-netdata"}` and display selected CPU or network metrics in Grafana.
- Stop Netdata only and compare metrics availability with the Icinga HTTP check and a manual file download.

This extension is optional; the core Icinga exercise can be completed independently.

## 7. Repository Contents

- [Documentation](documentation/README.md) – lab manual notes and final report.
- [Configurations](configurations/README.md) – Icinga, Netdata and Prometheus examples.
- [Evidence](evidence/README.md) – screenshots and measured state transitions.
- [Results](results/README.md) – failure/recovery measurements and observations.
- [Topology](topology/README.md) – addressing and GNS3 project information.

## 8. GNS3 Project and Security

Work in a copy of C6 (or optionally C7); do not overwrite the baseline. Prepare packages before disconnecting MON from NAT because ISP-LAB does not provide public Internet access. Bind monitoring services to the lab address or MON loopback only. Do not upload passwords, private keys or transfer tokens.
