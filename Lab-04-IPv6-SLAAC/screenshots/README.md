# Screenshots and Evidence

The following two latest evidence screenshots are committed directly to this directory:

- `11-h2-static-address-and-isp-ping.webp`: H2 retains its static IPv6 address and successfully pings the ISP-LAB loopback.
- `12-r2-final-ra-config.webp`: R2's correct RA prefix, RA interval, unsuppressed RA setting and passive OSPFv3 interface.

The earlier nine screenshots are supplied in `Lab-04-SLAAC-screenshots.zip`. Extract the ZIP at the local repository root, then stage and push the extracted files.

Still required before final submission:
- A screenshot of the Router Lifetime = 0 experiment (A remains set, SLAAC address remains, default route is not learned from that RA).
- Persistence verification after a controlled restart.
- Final GNS3 project export, if required by the professor.
