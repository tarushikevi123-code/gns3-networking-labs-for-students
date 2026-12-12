# GNS3 Portable Project Download & Import Guide (`Checkpoint C4`)

Because the portable GNS3 archive (`.gns3project`) exceeds GitHub's standard file upload limit, the full project is hosted externally on Google Drive.

| Artifact Property | Details |
| :--- | :--- |
| **Project State** | `Checkpoint C4` (All DNSSEC, SPF, DKIM, DNS-01, and NS2 migration checks verified) |
| **Download Link** | [Download `Lab06-DNS-Validation-C4.gns3project` (Google Drive)](https://drive.google.com/file/d/1_aBfZLmkQ-62V4-a17EBdCrrqRZ2oQSE/view?usp=sharing) |
| **GNS3 / Platform** | GNS3 with QEMU/KVM (`Debian 12` guests + `FRRouting` core routers `R1–R2–R4`) |
| **Primary Zone** | `campus.test` (`SOA` serial `2026121207`, `ECDSAP256SHA256`) |

---

## How to Import into GNS3

1. Download the `.gns3project` archive from the Google Drive link above.
2. Open **GNS3** and select **File → Import portable project**.
3. Choose the downloaded `.gns3project` file, select a local destination directory, and wait for the QEMU disk images and topology to unpack.
4. Click **Start/Resume all nodes** (`▶`) and allow ~30–45 seconds for `Debian 12` guests (`NS`, `NS2`, `RES`, `CL`, `Host-1`) and `OSPFv3` adjacencies (`R1–R2–R4`) to converge.

---

## Quick Post-Import Verification (`Checkpoint C4`)

Run these checks after booting the imported topology to confirm all services came up cleanly:

* **`NS` (`2001:db8:10:2::53`):** `named-checkconf -z` loads `campus.test` serial `2026121207 (DNSSEC signed)`.
* **`NS2` (`2001:db8:10:2::55`):** `systemctl is-active named` returns `active` and `/root/campus-keys` remains absent.
* **`RES` (`2001:db8:10:2::54`):** `dig -6 @2001:db8:10:2::54 web.campus.test AAAA +dnssec` returns `NOERROR` with `flags: qr rd ra ad` (`stub-addr` pointing to `::53`).
* **`Host-1` (`2001:db8:10:2::/64`):** `getent ahosts file.campus.test web.campus.test` resolves `2001:db8:10:2::60` and `2001:db8:10:2::70`.
* **`R2` (OSPFv3 Core):** `show ipv6 ospf6 neighbor` shows `1.1.1.1` and `4.4.4.4` in the `Full` state.
