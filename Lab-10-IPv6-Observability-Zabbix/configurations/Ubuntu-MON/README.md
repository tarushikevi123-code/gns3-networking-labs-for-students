# Ubuntu Monitoring VM (MON)

**Platform:** Ubuntu VMware VM  
**Monitoring software:** Zabbix 8.0.0  
**Lab address:** `2001:db8:10:2::80`  
**Internal DNS resolver:** `2001:db8:10:2::54`

The Ubuntu VM connects to the GNS3 service LAN through VMware host-only network VMnet2. In the GNS3 VM, the Cloud node is connected to `eth1`, which is attached to SW2. The Ubuntu lab-facing interface is `ens37`; the normal Internet/management interface is `ens33`.

Split DNS is used so only `campus.test` queries go to RES, while the existing default DNS path on `ens33` is retained.

See [split DNS settings](split-dns.md) for the recorded NetworkManager commands.
