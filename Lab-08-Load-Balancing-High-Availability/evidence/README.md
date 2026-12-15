# Evidence

Use the figure numbering from the C6 technical appendix.

| Figure | Evidence |
|---|---|
| A.1 | GNS3 topology expansion with Switch2, LB1 and LB2 |
| A.2 | Host-1 round-robin requests alternating between H2 and FILE |
| A.3 | H2 backend stop and restoration |
| A.4 | Requests during backend outage and timestamped polling after recovery |
| A.5 | C5 HTTPS/WebDAV regression check against FILE |

Add any additional screenshots showing VIP ownership before and after stopping the active load-balancer VM. These are useful to evidence the exact VRRPv3 takeover independently of backend health-check behaviour.
