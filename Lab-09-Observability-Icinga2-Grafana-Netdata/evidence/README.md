# Evidence

Capture screenshots and command output for the tests actually completed.

## Core Icinga exercise

1. MON IPv6 address, default route and DNS resolver.
2. `dig` result showing `web.campus.test` resolves to the VIP.
3. Successful manual HTTP request and direct monitoring-plugin check.
4. Validated Icinga configuration and enabled checker/mainlog features.
5. Baseline Icinga host and HTTP service states.
6. Timestamped test with one backend stopped.
7. Timestamped test with both backends stopped and HTTP 503 / hard failure.
8. Backend restart and Icinga recovery.

## Optional metrics extension

9. Netdata endpoint responding from MON.
10. Prometheus target `file-netdata` showing UP.
11. Grafana Prometheus data source and selected metric panel.
12. Netdata-only outage compared with Icinga HTTP state and a manual file download.

Avoid screenshots containing passwords, API tokens or private keys.
