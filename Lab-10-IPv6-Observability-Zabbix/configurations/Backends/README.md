# Backend Marker Services

Both backend markers listen on TCP port `8081`. HAProxy exposes the service to clients through the virtual IP on TCP port `8080`.

| Backend | Address | Service implementation in the appendix |
|---|---|---|
| H2 / Host-2 | `2001:db8:10:2::10` | `socat` TCP6 listener using `/usr/local/bin/h2-marker.sh` |
| FILE | `2001:db8:10:2::60` | `c6-marker.service` |

The H2 Python HTTP server attempt failed because Python was not installed on the Ubuntu guest. The working implementation uses `socat`. The FILE backend uses the existing C6 marker service.

For the four-stage test, stop H2 first, then stop FILE while keeping both load balancers running. This produces the full-backend outage without taking down the HAProxy/Keepalived frontend.
