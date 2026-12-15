# Topology – Underlay and Overlay

The lab starts from a copy of the C6 network. No changes are made to the existing R1–R2–R4 OSPFv3 routing design. Host-1 and ISP-LAB are the two WireGuard peers.
<img width="1276" height="877" alt="image" src="https://github.com/user-attachments/assets/3c9cb81f-0b4e-4e56-91ba-43f9144adb92" />


## Underlay

- Host-1: `2001:db8:10:3::2/64` on `eth0`.
- Host-1 gateway: `2001:db8:10:3::1`.
- ISP-LAB: `2001:db8:30:1::1/64` on `eth0`.
- ISP-LAB endpoint: `2001:db8:ffff::1/128` on loopback.
- WireGuard transport: UDP port `51820`.

## Overlay

- Host-1: `fd42:73:7::1/128`.
- ISP-LAB: `fd42:73:7::2/128`.
- Interface: `wg-lab`.
- MTU: `1420`.

The tunnel prefixes are not redistributed into OSPF. No NAT is used.
