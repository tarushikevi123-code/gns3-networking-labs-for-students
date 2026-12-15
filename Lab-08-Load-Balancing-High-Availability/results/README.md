# Results – Checkpoint C6

## Verified behaviour

- Four consecutive requests through `web.campus.test:8080` alternated between H2 and FILE.
- When the H2 Python marker process was stopped, HAProxy removed H2 from rotation and the requests were served by FILE.
- The evidence records six consecutive FILE responses during the H2 outage.
- After H2 was restored, timestamped polling showed H2 and FILE responses alternating again.
- The C5 regression check succeeded: authenticated HTTPS/WebDAV access to FILE still returned `C5 reference`.

## VRRPv3 evidence

LB1 and LB2 are configured with VRID 66, the shared VIP `2001:db8:10:2::70/64` and priorities 150/100. The C6 appendix describes the frontend takeover test. The supplied terminal screenshots do not include a direct before-and-after VIP-owner capture or a measured recovery interval.

For a complete takeover evidence record, capture `ip -6 addr show dev ens3` on both load balancers before and after stopping LB1, and record the time until Host-1's next successful request.

## Checkpoint

C6 retains the earlier C5 file-access services and adds a two-backend HTTP service behind two VRRPv3-capable frontends.
