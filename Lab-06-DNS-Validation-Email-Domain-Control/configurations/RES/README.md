# RES – Validating Resolver

# RES – Validating Recursive Resolver (Unbound)

This directory contains the non-secret Unbound configuration and public DNSSEC trust anchor files for **`RES`**, the validating recursive DNS resolver serving clients in the isolated IPv6 laboratory network (`Checkpoint C4`).

| Parameter | Value |
| :--- | :--- |
| **Node Role** | Validating Recursive Resolver |
| **IPv6 Address** | `2001:db8:10:2::54/64` (Gateway: `2001:db8:10:2::1`) |
| **DNS Software** | Unbound (`do-ip6: yes`, DNSSEC validation enabled) |
| **Trust Anchor File** | `/etc/unbound/campus.key` (Public KSK `29064`, `flags 257`) |
| **KSK SHA-256 Digest** | `eb8427f420bb2c517dea0825b1670fa9ac8af0992cb18a839cc15c966c957645` |
| **Checkpoint `C4` Stub** | `stub-addr: 2001:db8:10:2::53` (Primary `NS`) |



## Repository Files in This Folder

| File | Description |
| :--- | :--- |
| `campus.conf` | Unbound listener, IPv6 access-control, trust-anchor path, and `campus.test` stub-zone config (`/etc/unbound/unbound.conf.d/campus.conf`) |
| `campus.key` | Public KSK `DNSKEY` (`flags 257`) trust anchor exported from `NS` (`/etc/unbound/campus.key`) |

---

## Step-by-Step Build & Verification Guide

### 1. Configure Static IPv6 Networking & Install Unbound

Run as `root` on **`RES`** (use `su -` if logged in as a non-root user):

```bash
cat <<'EOF' > /etc/network/interfaces
auto lo
iface lo inet loopback

auto ens3
iface ens3 inet6 static
    address 2001:db8:10:2::54/64
    gateway 2001:db8:10:2::1
EOF

ifdown ens3 2>/dev/null; ifup ens3
apt-get update && apt-get install -y unbound dnsutils
```

> **Verification:** `ip -6 addr show ens3` shows `2001:db8:10:2::54/64` and `ping -6 -c 2 2001:db8:10:2::53` succeeds with `0%` packet loss.

---

### 2. Install the Public KSK Trust Anchor (`/etc/unbound/campus.key`)

Copy `/root/campus.key` from `NS` (`2001:db8:10:2::53`) into `/etc/unbound/campus.key` and verify its SHA-256 fingerprint:

```bash
scp root@[2001:db8:10:2::53]:/root/campus.key /etc/unbound/campus.key
chown root:unbound /etc/unbound/campus.key
chmod 644 /etc/unbound/campus.key
sha256sum /etc/unbound/campus.key
```

> **Verification:** `sha256sum /etc/unbound/campus.key` outputs `eb8427f420bb2c517dea0825b1670fa9ac8af0992cb18a839cc15c966c957645`.

---

### 3. Configure Unbound Stub Zone & DNSSEC Validation

Create `/etc/unbound/unbound.conf.d/campus.conf` so Unbound listens on `2001:db8:10:2::54`, allows queries from `2001:db8:10:2::/64`, validates `campus.test` against `/etc/unbound/campus.key`, and forwards `campus.test` stub queries to `NS` (`::53`):

```bash
cat <<'EOF' > /etc/unbound/unbound.conf.d/campus.conf
server:
    interface: 2001:db8:10:2::54
    interface: ::1
    do-ip6: yes
    access-control: 2001:db8:10:2::/64 allow
    access-control: ::1/128 allow
    trust-anchor-file: "/etc/unbound/campus.key"

stub-zone:
    name: "campus.test"
    stub-addr: 2001:db8:10:2::53
EOF

unbound-checkconf && systemctl restart unbound
systemctl is-active unbound
```

> **Verification:** `unbound-checkconf` prints `no errors in /etc/unbound/unbound.conf` and `systemctl is-active unbound` returns `active`.

---

### 4. Verify DNSSEC Validation (`ad` Flag) & Negative Controls

Confirm positive cryptographic validation (`flags: qr rd ra ad`), then verify that tampering with zone data or installing a wrong KSK produces `SERVFAIL` unless Checking Disabled (`+cdflag`) is requested:

```bash
# 4a. Validated query (expect status: NOERROR and flags: qr rd ra ad)
dig -6 @2001:db8:10:2::54 file.campus.test AAAA +dnssec

# 4b. Negative control after tampering on NS or swapping a wrong KSK in /etc/unbound/campus.key
systemctl restart unbound
dig -6 @2001:db8:10:2::54 file.campus.test AAAA +dnssec

# 4c. Bypassing validation with +cdflag (expect status: NOERROR, flags: qr rd ra cd, no ad bit)
dig -6 @2001:db8:10:2::54 file.campus.test AAAA +dnssec +cdflag
```

> **Verification:** Valid queries return `status: NOERROR` with the **`ad`** flag set; tampered records or a mismatched KSK return `status: SERVFAIL`; adding `+cdflag` returns `status: NOERROR` with the `cd` flag and no `ad` flag. (Restore the valid `/etc/unbound/campus.key` and restart `unbound` afterward.)

---

### 5. Verify Failover to `NS2` (`::55`) & Restore Checkpoint `C4` (`::53`)

During the Section 7 hosting migration test, switch `stub-addr` to `NS2` (`2001:db8:10:2::55`), verify that DNSSEC validation (`ad` flag) continues uninterrupted, and then restore `stub-addr` to primary `NS` (`2001:db8:10:2::53`) for **`Checkpoint C4`**:

```bash
# 5a. Failover stub-addr to NS2 (2001:db8:10:2::55)
sed -i '/stub-addr/ s/::53/::55/' /etc/unbound/unbound.conf.d/campus.conf
systemctl restart unbound
grep stub-addr /etc/unbound/unbound.conf.d/campus.conf
dig -6 @2001:db8:10:2::54 web.campus.test AAAA +dnssec

# 5b. Restore stub-addr to primary NS (2001:db8:10:2::53) for Checkpoint C4
sed -i '/stub-addr/ s/::55/::53/' /etc/unbound/unbound.conf.d/campus.conf
systemctl restart unbound
grep stub-addr /etc/unbound/unbound.conf.d/campus.conf
```

> **Verification:** During failover (`::55`), `dig` returns `status: NOERROR` with `flags: qr rd ra ad` and `2001:db8:10:2::70`. At `Checkpoint C4`, `grep stub-addr` outputs `stub-addr: 2001:db8:10:2::53`.
