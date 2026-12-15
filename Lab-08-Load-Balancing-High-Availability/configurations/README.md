# Configurations

This folder contains the non-secret configuration snippets and notes used in C6.

- `LB1/` and `LB2/` – HAProxy and Keepalived.
- `H2/` and `FILE/` – backend marker service setup.
- `DNS/` – the `web.campus.test` AAAA record and resolver refresh.
- `Host-1/` – client-side verification commands.

The examples are based on the final C6 appendix. Check interface names with `ip -br link` before applying network-facing configuration.
