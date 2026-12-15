# FILE – Netdata Agent (Optional Extension)

FILE remains the HTTP backend at `2001:db8:10:2::60/64`. The observability extension adds the Netdata agent on TCP port `19999`.

The manual specifies binding the agent only to the lab IPv6 address:

```ini
[web]
    bind to = [2001:db8:10:2::60]:19999
```

MON should query the endpoint directly before adding it as a Prometheus scrape target. Do not expose the metrics endpoint beyond the isolated lab.
