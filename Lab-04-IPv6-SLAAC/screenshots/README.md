# Screenshots and Evidence

The screenshots captured during the practical work are provided in the separate `Lab-04-SLAAC-screenshots.zip` bundle. Extract the ZIP at the repository root so its `Lab-04-IPv6-SLAAC/` directory merges into this folder structure.

The bundle includes the original captured evidence for:
- GNS3 topology
- CL initial IPv6 state
- Wireshark RA packet list
- RA header and Router Lifetime
- Prefix Information Option (prefix, L/A flags and lifetimes)
- CL SLAAC address
- Default route after removing the obsolete on-link route
- Successful CL-to-R2 and CL-to-H1 ping tests

Still required before final submission:
- A screenshot of R2's final `show running-config` and RA interface status.
- The Router Lifetime = 0 experiment screenshot.
- The original `.pcapng` capture (save it under `wireshark/`).
- H2 static-address/control-host verification.
- Final GNS3 project export, if required by the professor.
