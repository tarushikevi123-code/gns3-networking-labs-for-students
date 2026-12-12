# Lab 04 – Screenshots and Evidence

This index lists the screenshots committed to the repository. The full terminal captures added for the 11 December 2026 review are the preferred evidence for the CL-to-H1 and H2 control-host tests.

| File | Evidence |
|---|---|
| `../topology/01-slaac-topology.png` | Full GNS3 SLAAC topology with R2, SW1, H2 and CL |
| `02-cl-initial-state.png` | CL before SLAAC: no global address and no IPv6 default route |
| `04-wireshark-ra-list.png` | Wireshark packet list filtered with `icmpv6.type == 134` |
| `05-wireshark-ra-header.png` | RA header: source, destination, Hop Limit and Router Lifetime |
| `06-wireshark-prefix-option.png` | Prefix Information Option: prefix, L/A flags and lifetimes |
| `07-cl-slaac-address.png` | CL's generated global SLAAC address (older low-resolution evidence) |
| `08-cl-default-route-after-cleanup.png` | CL's default route learned from the RA (older low-resolution evidence) |
| `09-cl-to-r2-ping.png` | Earlier successful CL-to-R2 local IPv6 ping |
| `10-cl-to-h1-ping.png` | Earlier CL-to-H1 routed IPv6 ping |
| `11-h2-static-address-and-isp-ping.webp` | Earlier H2 static-address and ISP-LAB evidence |
| `12-r2-final-ra-config.webp` | R2 final FRR configuration and RA interface status |
| `13-cl-to-h1-ping-dec-11.webp` | New full-resolution CL-to-H1 ping output captured on 11 December 2026 |
| `14-h2-ipv6-and-isp-ping-dec-11.webp` | New full-resolution H2 IPv6 interface and ISP-LAB ping output captured on 11 December 2026 |

## Notes on Image Readability

- Use screenshots 13 and 14 as the preferred terminal evidence for the remote CL test and the H2 control-host test.
- Screenshots 07 and 08 are retained for context, but their small/low-resolution content is difficult to read. The exact address and default route are transcribed in the [main report](../README.md) and [verification record](../results/verification.md).
- Screenshots 09–12 are retained as the earlier local-ping, remote-ping, H2 and R2 evidence.
- The full Router Advertisement capture remains available in `../wireshark/SLAAC-Router-Advertisement.pcapng`.

## Evidence Still Required

- Router Lifetime = 0 experiment with capture and client route/address verification.
- Controlled restart/persistence test, if required by the professor.
- Final native GNS3 project export and re-open test, if required.
