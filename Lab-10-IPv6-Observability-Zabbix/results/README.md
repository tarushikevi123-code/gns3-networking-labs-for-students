# Results – Zabbix 8.0.0 Observability

## Four-stage controlled test

| Stage | Action | HAProxy / HTTP | ICMPv6 VIP | Zabbix trigger outcome |
|---|---|---|---|---|
| 1. Baseline | H2 socat and FILE `c6-marker.service` running | Alternating H2 / FILE; HTTP 200 | 1 (OK) | Both OK |
| 2. One backend down | Stop H2 TCP6 listener | FILE serves HTTP 200 | 1 (OK) | Both OK; load balancing masks single-backend failure |
| 3. Both backends down | Stop FILE marker while LBs stay running | HTTP 503 | 1 (OK) | HTTP PROBLEM; ICMP stays OK |
| 4. Recovery | Restart FILE marker and H2 socat | H2 / FILE alternate; HTTP 200 | 1 (OK) | HTTP RESOLVED |

## Recorded event timeline

- HTTP trigger entered PROBLEM: **11:58:45 AM**.
- HTTP trigger returned to RESOLVED: **12:01:55 PM**.
- Recorded problem duration: **3 minutes 10 seconds**.

Figure 12 captures the event while it was still active, at a displayed duration of 1 minute 7 seconds. Figure 14 captures the later resolved event and its final 3 minute 10 second duration. These are different snapshots of the same event, not conflicting final durations.

The appendix does not record the exact timestamp of the backend stop command, so the interval from intervention to initial trigger activation cannot be calculated from the supplied evidence. The 3m10s result is the time the Zabbix trigger remained in PROBLEM.

## Main finding

During the full backend outage, HAProxy returned HTTP 503 while the VIP remained reachable over ICMPv6. Only the HTTP-via-DNS trigger entered PROBLEM. This confirms that the monitoring design distinguishes Layer-3 reachability from Layer-7 application health.
