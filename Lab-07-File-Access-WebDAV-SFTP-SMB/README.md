# Lab 07 – File Access: WebDAV, SFTP and SMB

**University manual:** Laboratory 06 – File Access: WebDAV, SFTP and SMB  
**Platform:** GNS3, Debian 12, Apache2, OpenSSH and Samba  
**Starting checkpoint:** C4  
**Completed checkpoint:** C5

## 1. Overview

This laboratory extends the existing IPv6 network with a file server called FILE. Host-1 retrieves the same reference file using three protocols: WebDAV over HTTPS, SFTP over SSH and encrypted SMBv3.

The server requires authentication and restricts file access to read-only operations.

## 2. Network Topology

The existing IPv6 routing and DNSSEC configuration from C4 are retained. FILE is connected to the service LAN through SW2, while Host-1 accesses it through the routed IPv6 network.

![Lab 07 topology](topology/topology.png)

## 3. IPv6 Addressing Plan

| Node | IPv6 address | Role |
|---|---|---|
| Host-1 | `2001:db8:10:3::2/64` | Client |
| R1 | `2001:db8:10:3::1/64` | Client LAN gateway |
| FILE | `2001:db8:10:2::60/64` | File server |
| RES | `2001:db8:10:2::54/64` | DNSSEC-validating resolver |
| R1 | `2001:db8:10:2::1/64` | Service LAN routing interface |

Host-1 uses RES (`2001:db8:10:2::54`) for DNS resolution. FILE uses the service LAN gateway `2001:db8:10:2::1`.

## 4. Implementation

- Prepared the shared reference file at `/srv/course/proof.txt`.
- Configured WebDAV over HTTPS with certificate-based server validation and HTTP authentication.
- Configured SFTP over SSH using an Ed25519 client key.
- Configured an encrypted SMBv3 share with guest access disabled and read-only permissions.

## 5. Verification

All three protocols successfully transferred the same 13-byte file, containing `C5 reference`.

| Protocol | Port | Verification |
|---|---:|---|
| WebDAV / HTTPS | TCP 443 | PROPFIND returned 207; unauthenticated GET returned 401 |
| SFTP / SSH | TCP 22 | Public-key authenticated file download |
| SMBv3 | TCP 445 | File download succeeded; upload returned `NT_STATUS_ACCESS_DENIED` |

The SHA-256 hashes of the original file and all three downloaded copies matched:

```text
8e148f2821aab72650dbe39cb38dec6f9aa5f06f967ec82285b125c7b93dee32
```

This confirms that the downloaded files are identical to the reference file. Server identity is verified separately using the TLS certificate and SSH host-key fingerprint.

## 6. Repository Contents

- [Documentation](documentation/README.md) – technical appendix and lab notes.
- [Configurations](configurations/README.md) – non-secret server and client configurations.
- [Evidence](evidence/README.md) – screenshots and verification evidence.
- [Results](results/README.md) – test outcomes and SHA-256 comparison.
- [Topology](topology/README.md) – network information and GNS3 project notes.

## 7. GNS3 Project

The portable GNS3 export will be shared separately if its size exceeds GitHub's normal file limits. Download and import instructions will be added to [GNS3 Project Information](topology/GNS3-project.md).

## 8. Security Note

Do not upload TLS private keys, SSH private keys, passwords, Samba credentials or other secrets. Include only public certificates, public keys and non-secret configuration files.
