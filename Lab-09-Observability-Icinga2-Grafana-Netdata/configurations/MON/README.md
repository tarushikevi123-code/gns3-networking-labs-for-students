# MON – Monitoring Server

Address: `2001:db8:10:2::80/64`  
DNS resolver: RES – `2001:db8:10:2::54`  
Gateway: `2001:db8:10:2::1`

MON is a Debian 12 QEMU guest attached to SW2. The core exercise uses Icinga 2 and monitoring plugins for active host and HTTP checks. The optional extension adds Prometheus and Grafana.

Prepare packages while NAT access is available. The lab ISP node does not provide public Internet access.
