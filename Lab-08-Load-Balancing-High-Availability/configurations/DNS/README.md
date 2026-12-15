# DNS – Publish the Virtual Service Address

The authoritative `campus.test` zone on NS publishes:

```dns
web     IN AAAA     2001:db8:10:2::70
```

After updating the zone, increment its SOA serial, re-sign/reload the zone using the existing DNSSEC workflow, then refresh the Unbound cache on RES:

```bash
unbound-control flush_zone campus.test
```

Verify from Host-1 that `web.campus.test` resolves to the VIP and that the DNSSEC AD flag is present. The DNS record points to the VIP, not to LB1 or LB2 individually.
