# Host-1 – Client Verification

Host-1 is on the client LAN at `2001:db8:10:3::2/64` and uses RES (`2001:db8:10:2::54`) for DNS resolution.

Check the DNS answer and then query the virtual service:

```bash
dig -6 web.campus.test AAAA +dnssec
curl -fsS http://web.campus.test:8080/
for n in 1 2 3 4; do curl -fsS http://web.campus.test:8080/; done
```

The expected backend markers are `H2` and `FILE`. During the H2 backend outage, successful requests should return only `FILE`; after H2 is restored, both markers should reappear.
