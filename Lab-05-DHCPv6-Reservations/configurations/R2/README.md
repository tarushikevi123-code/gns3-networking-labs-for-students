# R2 – Router Advertisement and Managed DHCPv6

R2 continues to advertise the client LAN prefix `2001:db8:10:2::/64` on `eth1`. The existing SLAAC Autonomous behaviour is retained while managed DHCPv6 availability is enabled.

Relevant FRR interface configuration used for the lab:

```text
interface eth1
 ipv6 nd prefix 2001:db8:10:2::/64
 ipv6 nd ra-interval 10
 ipv6 nd managed-config-flag
 ipv6 ospf6 area 0.0.0.0
 ipv6 ospf6 passive
 no ipv6 nd suppress-ra
exit
```

The Managed flag is added alongside the existing prefix advertisement; do not remove the prefix configuration or suppress Router Advertisements.

Verify on R2:

```text
show running-config
show ipv6 nd ra-interfaces
show ipv6 ospf6 neighbor
```

This file records the relevant interface stanza, not the complete R2 configuration.
