# Zabbix Items

## 1. VIP ICMPv6 Ping – Layer 3

| Parameter | Value |
|---|---|
| Name | `VIP ICMPv6 Ping` |
| Type | Simple check |
| Key | `icmpping[,3,200,,1000]` |
| Information type | Numeric (unsigned) |
| Target | Host interface address: `2001:db8:10:2::70` |
| Packets | 3 |
| Packet interval | 200 ms |
| Timeout | 1000 ms |
| Update interval | 30 s |
| History / trends settings | 31 days / 365 days as shown in the UI |

This item checks whether the shared IPv6 VIP can be reached. It does not prove that the HTTP application is responding.

## 2. HTTP-via-DNS – Layer 7

| Parameter | Value |
|---|---|
| Name | `HTTP-via-DNS` |
| Type | HTTP agent |
| Key | `web.campus.test.http` |
| Information type | Text |
| URL | `http://web.campus.test:8080/` |
| Request | GET |
| Retrieve mode | Headers |
| Follow redirects | Enabled |
| Convert to JSON | Disabled |
| Required status codes | Blank |
| Authentication | None |
| Update interval | 10 s |
| Timeout | Global (3 s) |
| History / trends settings | 31 days / 365 days as shown in the UI |

The URL is deliberately the plain URL without Markdown brackets. The information type is Text so the HTTP response status line and headers, including an HTTP 503 response, can be stored and evaluated.

Required status codes were left blank intentionally. This allowed the HTTP Agent item to record the 503 response as data instead of treating it as an unsupported item.
