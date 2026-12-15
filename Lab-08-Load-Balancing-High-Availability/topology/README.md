# Topology

This lab starts from the saved C5 GNS3 project. Switch2 is cascaded from Switch1 using the Switch1 `e6` to Switch2 `e0` uplink. LB1 and LB2 attach to Switch2; all service nodes remain in the same Layer-2 service LAN.

The service LAN is `2001:db8:10:2::/64`, with R2 at `2001:db8:10:2::1/64` as its default gateway. Host-1 remains on the client LAN `2001:db8:10:3::/64`.

<img width="1242" height="867" alt="image" src="https://github.com/user-attachments/assets/1e46ae83-ddcf-490b-8982-5c25cfaa8d4f" />


## Important addresses

- H2: `2001:db8:10:2::10/64`
- FILE: `2001:db8:10:2::60/64`
- Virtual service: `2001:db8:10:2::70/64`
- LB1: `2001:db8:10:2::71/64`
- LB2: `2001:db8:10:2::72/64`

.
