# LB1 – Primary Load Balancer

Address: `2001:db8:10:2::71/64`  
Role: HAProxy frontend and preferred VRRPv3 owner  
VRID: `66` · Priority: `150`

HAProxy listens on `[::]:8080` and sends requests to H2 and FILE on port `8081`. Keepalived is configured in BACKUP state with priority 150; after VRRP election, LB1 is expected to own the shared VIP during normal operation.

The matching configuration snippets are in `haproxy.cfg` and `keepalived.conf`.
