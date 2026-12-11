# DHCP6 Server Configuration

## Static network settings

| Setting | Value |
|---|---|
| LAN interface | `ens3` |
| IPv6 address | `2001:db8:10:2::20/64` |
| Default gateway | `2001:db8:10:2::1` |
| DHCPv6 software | Kea 2.2.0 |
| Service | `kea-dhcp6-server` |

The DHCP6 guest also used a second interface (`ens4`) connected temporarily to a GNS3 NAT node to install packages. The DHCP service listens on the laboratory interface `ens3`.

## Kea files and commands

- Main configuration: [kea-dhcp6.conf](kea-dhcp6.conf)
- Backup created during setup: `/etc/kea/kea-dhcp6.conf.bak`
- Lease database: `/var/lib/kea/kea-leases6.csv`

Validate and manage the service:

```bash
kea-dhcp6 -t /etc/kea/kea-dhcp6.conf
systemctl restart kea-dhcp6-server
systemctl is-active kea-dhcp6-server
journalctl -u kea-dhcp6-server -n 30 --no-pager
```

The configuration passed the Kea syntax check and the service started successfully during the experiment.
