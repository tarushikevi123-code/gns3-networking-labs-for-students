# Topology – IPv6 Observability

The lab starts from a copy of the saved C6 topology. It retains the existing routers, DNSSEC services, load balancers and two HTTP backends. The Ubuntu Zabbix VM (MON) is connected to SW2 through a VMware host-only connection and the GNS3 Cloud node.

![Lab 10 GNS3 topology](topology.png)

## Important service addresses

- R2 gateway: `2001:db8:10:2::1/64`
- H2 / Host-2: `2001:db8:10:2::10/64`
- RES: `2001:db8:10:2::54/64`
- FILE: `2001:db8:10:2::60/64`
- HAProxy VIP: `2001:db8:10:2::70/64`
- LB-1: `2001:db8:10:2::71/64`
- LB-2: `2001:db8:10:2::72/64`
- MON: `2001:db8:10:2::80`

## MON connection

VMware Workstation host-only network VMnet2 is connected to the GNS3 VM. Inside the GNS3 VM, Cloud interface `eth1` attaches to SW2. On Ubuntu MON, `ens37` is the lab-facing interface and `ens33` retains the management/Internet connection. Split DNS on `ens37` sends `~campus.test` queries to RES.
