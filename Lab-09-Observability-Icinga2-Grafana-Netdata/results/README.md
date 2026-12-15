# Results – Observability

Use this file to record measured results after running the lab. Do not fill in expected values as if they were measured.

## Core Icinga test record

| Event | Intervention time | Icinga state / time | HTTP result | Notes |
|---|---|---|---|---|
| Baseline | To record | To record | To record | Both backends healthy |
| One backend stopped | To record | To record | To record | HAProxy should continue using the healthy backend |
| Both backends stopped | To record | To record | Expected HTTP 503; verify | Record hard-failure time |
| Backends restored | To record | To record | To record | Record recovery time |

## Questions to answer

- Why can the host/VIP check stay healthy while the HTTP check is critical?
- Which failure does HAProxy intentionally mask from the HTTP service check?
- How do check interval, retry interval and maximum attempts affect the hard-state transition?
- How does a Netdata agent outage differ from a web-service outage?

## Optional extension

Record whether FILE's Netdata endpoint is reachable, whether Prometheus reports `up{job="file-netdata"} = 1`, and which Grafana metrics were visualized. If the extension was not performed, state that explicitly.
