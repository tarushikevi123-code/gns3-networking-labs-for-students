# DHCPv6 Reservation Topology

This lab extends the existing SLAAC LAN. The GNS3 switch is named **Switch1** in the current project; the university manual calls the LAN switch **SW2**.

| Node | Interface | Connection |
|---|---|---|
| R2 | eth1 | Switch1 e0 |
| H2 | eth0 | Switch1 e1 |
| CL-Debian12-1 | ens3 | Switch1 e2 |
| DHCP6 | ens3 | Additional Switch1 port |

R2's LAN address is `2001:db8:10:2::1/64`. H2 remains the static control host at `2001:db8:10:2::10/64`. DHCP6 uses `2001:db8:10:2::20/64`, and CL's reserved DHCPv6 address is `2001:db8:10:2::120`.

The DHCP6 guest temporarily used `ens4` connected to a separate GNS3 NAT node for package installation. Do not bridge the NAT network into the client LAN.

Add the final GNS3 topology screenshot or exported diagram here when available.
