# Lab 07 – File Access: WebDAV, SFTP, and SMB

* University Manual – Laboratory 06 – File Access: WebDAV, SFTP and SMB
* Platform – GNS3, Debian 12 / Ubuntu, Apache2, OpenSSH, and Samba
* Starting Checkpoint – `C4`
* Completed Checkpoint – `C5`

---

## 1. Overview

This laboratory extends the routed IPv6 campus network with a multi-protocol file server (`FILE`, `file.campus.test`). Using DNSSEC-validated name resolution, `Host-1` retrieves the same reference file across three authenticated, encrypted file transfer protocols:

* WebDAV over HTTPS (`TCP/443`)
* SFTP over SSH (`TCP/22`)
* Encrypted SMBv3 (`TCP/445`)

All three services enforce client authentication and restrict access to read-only operations.

---

## 2. Network Topology
<img width="1153" height="707" alt="image" src="https://github.com/user-attachments/assets/c6a85df5-71e9-4dad-8e99-5f336283d1fa" />


The existing inter-subnet IPv6 routing and DNSSEC chain of trust from checkpoint `C4` are retained. `FILE`, `NS`, and `RES` reside on the service LAN (`2001:db8:10:2::/64`), while `Host-1` connects from the client LAN (`2001:db8:10:3::/64`) through `R1`.

---

## 3. IPv6 Addressing Plan

| Node | IPv6 Address | Role |
| :--- | :--- | :--- |
| `Host-1` | `2001:db8:10:3::2/64` | Client workstation |
| `R1` | `2001:db8:10:3::1/64` | Client LAN default gateway |
| `R1` | `2001:db8:10:2::1/64` | Service LAN default gateway |
| `NS` | `2001:db8:10:2::53/64` | Authoritative DNS server (`campus.test`, DNSSEC-signed) |
| `RES` | `2001:db8:10:2::54/64` | Validating recursive DNSSEC resolver (`ad` flag enabled) |
| `FILE` | `2001:db8:10:2::60/64` | Multi-protocol file server (`file.campus.test`) |

* `Host-1` uses `RES` (`2001:db8:10:2::54`) as its DNS resolver and routes via `2001:db8:10:3::1`.
* `FILE` routes via the service LAN gateway `2001:db8:10:2::1`.

---

## 4. Implementation Summary

* Reference Dataset – Created `/srv/course/proof.txt` (`13` bytes, payload `C5 reference`) on `FILE` with read-only permissions (`0644`, owned by `root:root`).
* WebDAV over HTTPS – Configured Apache2 (`mod_ssl`, `mod_dav`, `mod_dav_fs`) at `https://file.campus.test/dav/` with HTTP Basic Authentication and client-side TLS certificate pinning (`--cacert ~/file.crt`).
* SFTP over SSH – Verified `FILE`'s ED25519 SSH host-key fingerprint out-of-band and configured passwordless public-key authentication using a dedicated Ed25519 client keypair (`~/.ssh/c5`).
* Encrypted SMBv3 – Configured the `[course]` Samba share on `FILE` with `read only = yes`, `guest ok = no`, `valid users = reader`, and mandatory SMBv3 encryption (`server smb encrypt = required`).

---

## 5. Verification

All three protocols retrieved an identical copy of `/srv/course/proof.txt` (`13` bytes, `C5 reference`) using the DNSSEC-validated hostname `file.campus.test`:

| Protocol | Port | Verification Outcome |
| :--- | :--- | :--- |
| WebDAV / HTTPS | `TCP/443` | Authenticated `PROPFIND` returned `207 Multi-Status`; `GET` saved `dav.txt`; unauthenticated request returned `401 Unauthorized` |
| SFTP / SSH | `TCP/22` | Verified server ED25519 host key; authenticated with `~/.ssh/c5` and downloaded `sftp.txt` |
| SMBv3 | `TCP/445` | Negotiated `-m SMB3` with mandatory encryption; downloaded `smb.txt`; upload attempt (`put`) failed with `NT_STATUS_ACCESS_DENIED` |

### SHA-256 Integrity Check

The SHA-256 digests of `/srv/course/proof.txt` and all three client copies (`dav.txt`, `sftp.txt`, `smb.txt`) matched bit-for-bit:
