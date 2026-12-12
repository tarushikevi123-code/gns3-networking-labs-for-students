# Lab 04 – Documentation

This directory contains the explanatory material and verification results for the IPv6 SLAAC laboratory.

## Guides

- [Implementation Guide](implementation-guide.md) – topology, Debian 12 client preparation, R2 Router Advertisement configuration, Wireshark packet fields, Prefix Information Option flags and lifetimes.
- [Connectivity Tests and Results](connectivity-tests.md) – detailed explanation of the CL-to-R2 local test, CL-to-H1 routed test, and H2-to-ISP-LAB static control-host test.

## Evidence

- [Screenshot index](../screenshots/README.md)
- [Wireshark capture notes](../wireshark/README.md)
- [Verification record](../results/verification.md)
- The original [Wireshark PCAPNG capture](../wireshark/SLAAC-Router-Advertisement.pcapng)

The normal SLAAC operation, Router Advertisement analysis, client connectivity and H2 control-host connectivity are documented. The Router Lifetime = 0 experiment, persistence check and final native GNS3 project export remain separate validation/submission items; they are not reported as completed.
