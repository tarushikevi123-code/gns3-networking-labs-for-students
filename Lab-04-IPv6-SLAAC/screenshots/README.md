# Lab 04 – Screenshots and Evidence

All screenshots listed below are committed to this folder (the topology image is in `topology/`). The main [Lab 04 README](../README.md) embeds the key screenshots, while the detailed guides explain the commands and observations.

| File | Evidence |
|---|---|
| `../topology/01-slaac-topology.png` | Full GNS3 SLAAC topology with R2, SW1, H2 and CL |
| `02-cl-initial-state.png` | CL before SLAAC: no global address and no IPv6 default route |
| `04-wireshark-ra-list.png` | Wireshark packet list filtered with `icmpv6.type == 134` |
| `05-wireshark-ra-header.png` | RA header: source, destination, Hop Limit and Router Lifetime |
| `06-wireshark-prefix-option.png` | Prefix Information Option: prefix, L/A flags and lifetimes |
| `07-cl-slaac-address.png` | CL's generated global SLAAC address |
| `08-cl-default-route-after-cleanup.png` | CL's default route learned from the RA |
| `09-cl-to-r2-ping.png` | Successful CL-to-R2 IPv6 ping |
| `10-cl-to-h1-ping.png` | Successful CL-to-H1 routed IPv6 ping |
| `11-h2-static-address-and-isp-ping.webp` | H2 static address and successful H2-to-ISP-LAB ping |
| `12-r2-final-ra-config.webp` | R2 final FRR configuration and RA interface status |

## Still to capture

- Router Lifetime = 0 test, with the Autonomous flag still set.
- Persistence check after a controlled restart, if a screenshot is required for the final submission.
