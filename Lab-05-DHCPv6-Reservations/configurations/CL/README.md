# CL – DHCPv6 Client Identity and Addressing

## Interface

- Node: `CL-Debian-12-1`
- Operating system: Debian 12
- Interface: `ens3`
- MAC address observed: `0c:a7:b4:2c:00:00`

## DHCPv6 client identity

| Identifier | Observed value |
|---|---|
| DUID | `00:01:00:01:32:af:28:87:0c:a7:b4:2c:00:00` |
| DUID type | DUID-LLT |
| IAID in successful exchange | `b4:2c:00:00` |

The lease file `/var/lib/dhcp/dhclient6.leases` was preserved across the reboot test.

## Addresses on CL

| Address | Method |
|---|---|
| `2001:db8:10:2::120/128` | DHCPv6 reservation |
| `2001:db8:10:2:ea7:b4ff:fe2c:0/64` | SLAAC |
| `fe80::ea7:b4ff:fe2c:0/64` | Link-local |

DHCPv6 test command:

```bash
dhclient -6 -v -1 ens3
ip -6 addr show dev ens3
ip -6 route
```
