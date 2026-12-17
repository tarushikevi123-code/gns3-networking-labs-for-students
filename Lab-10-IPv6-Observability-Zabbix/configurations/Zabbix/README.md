# Zabbix 8.0.0 – Monitored Host and Checks

The Zabbix server performs both checks. No Zabbix agent is installed on the HAProxy VIP.

## Host object

- Host name: `campus-web`
- Host group: `Linux servers`
- Monitored by: Zabbix Server
- Target IPv6 address: `2001:db8:10:2::70`
- DNS name: `web.campus.test`
- The UI host object shows the default agent port `10050`; the configured monitoring items are server-side Simple check and HTTP Agent items, not agent checks.

The item-level settings are in [items.md](items.md), and the High-severity trigger expressions are in [triggers.md](triggers.md).
