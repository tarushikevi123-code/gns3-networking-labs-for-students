# Split DNS on Ubuntu MON

The internal resolver is RES at `2001:db8:10:2::54`. The routing domain `~campus.test` directs lab-domain lookups to RES without replacing the Internet DNS configuration on the separate management interface.

The appendix records the NetworkManager profile name `gns3-mon` and the following settings:

```bash
sudo nmcli connection modify gns3-mon \
  ipv6.dns "2001:db8:10:2::54" \
  ipv6.dns-search "~campus.test"

sudo nmcli connection up gns3-mon
sudo resolvectl flush-caches
resolvectl status ens37
```

Validation:

```bash
dig +short AAAA web.campus.test
curl -6 --noproxy '*' -fsS http://web.campus.test:8080/
```

Expected DNS answer: `2001:db8:10:2::70`. Expected HTTP response: `200 OK` and a backend marker.

The GNS3 Cloud adapter correction is also important: SW2 was connected through GNS3 VM interface `eth1` (VMnet2), not the disconnected NAT-facing `eth2`.
