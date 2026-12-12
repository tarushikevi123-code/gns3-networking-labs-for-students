# NS2 – DNS Migration Host

St# NS2 – Secondary / Migrated Authoritative DNS Server (`campus.test`)

This directory contains the non-secret BIND9 configuration files for **`NS2`**, the cloned authoritative DNS server used to demonstrate a DNS hosting migration without transferring private DNSSEC signing keys (`Checkpoint C4`).

| Parameter | Value |
| :--- | :--- |
| **Node Role** | Secondary / Migrated Authoritative DNS (`recursion no`) |
| **IPv6 Address** | `2001:db8:10:2::55/64` (Gateway: `2001:db8:10:2::1`) |
| **Authoritative Zone** | `campus.test` (served from pre-signed `/etc/bind/campus.signed`) |
| **DNSSEC Keys on Host** | Public `DNSKEY` & `RRSIG` records only (`/root/campus-keys` removed) |
| **Checkpoint `C4` Serial** | `2026121207` (`DNSSEC signed`) |

---

## Repository Files in This Folder

| File | Description |
| :--- | :--- |
| `named.conf.options` | Global BIND9 options (`recursion no`, IPv6 listener, `dnssec-validation no`) |
| `named.conf.local` | Zone declaration pointing `campus.test` to `/etc/bind/campus.signed` |
| `campus.signed` | *(Optional)* Pre-signed public zone file containing `DNSKEY` and `RRSIG` records |

---

## Step-by-Step Build & Migration Guide

### 1. Clone `NS` and Reconfigure IPv6 Networking (`::55/64`) Before Attaching Link

In GNS3, duplicate **`NS`** to create **`NS2`** with its Ethernet link to **`Switch1` disconnected** so `2001:db8:10:2::53` does not collide on the LAN. Boot `NS2`, update `/etc/network/interfaces` to `2001:db8:10:2::55/64`, and connect `ens3` to `Switch1`:

```bash
cat <<'EOF' > /etc/network/interfaces
auto lo
iface lo inet loopback

auto ens3
iface ens3 inet6 static
    address 2001:db8:10:2::55/64
    gateway 2001:db8:10:2::1
EOF

ifdown ens3 2>/dev/null; ifup ens3
ip -6 addr show ens3
```

> **Verification:** `ip -6 addr show ens3` displays `2001:db8:10:2::55/64` and `ping -6 -c 2 2001:db8:10:2::53` succeeds with `0%` packet loss once connected to `Switch1`.

---

### 2. Strip Private DNSSEC Signing Keys (`/root/campus-keys`)

Delete the cloned `/root/campus-keys` directory so `NS2` retains only the public signed zone `/etc/bind/campus.signed`:

```bash
rm -rf /root/campus-keys
ls -la /root/campus-keys
ls -lh /etc/bind/campus.signed
```

> **Verification:** `ls -la /root/campus-keys` outputs `No such file or directory`, while `/etc/bind/campus.signed` remains present and readable (`644`).

---

### 3. Verify BIND9 Authoritative Configuration & Reload Service

Confirm `/etc/bind/named.conf.options` and `/etc/bind/named.conf.local` load `/etc/bind/campus.signed` cleanly and restart `named`:

```bash
cat <<'EOF' > /etc/bind/named.conf.options
options {
    directory "/var/cache/bind";
    recursion no;
    allow-query { any; };
    listen-on-v6 { any; };
    dnssec-validation no;
};
EOF

cat <<'EOF' > /etc/bind/named.conf.local
zone "campus.test" {
    type master;
    file "/etc/bind/campus.signed";
};
EOF

named-checkconf -z && systemctl restart named
systemctl is-active named
```

> **Verification:** `named-checkconf -z` prints `zone campus.test/IN: loaded serial 2026121207 (DNSSEC signed)` and `systemctl is-active named` returns `active`.

---

### 4. Verify Authoritative Parity with `NS` & `RES` Failover (`ad` Flag)

Query `NS` (`::53`) and `NS2` (`::55`) directly to confirm identical `SOA`, `AAAA`, and `DNSKEY` answers, then verify `RES` (`2001:db8:10:2::54`) preserves the `ad` flag when pointed to `NS2`:

```bash
# Run on RES (or CL) to compare NS vs. NS2 directly:
dig -6 @2001:db8:10:2::53 campus.test SOA +short
dig -6 @2001:db8:10:2::55 campus.test SOA +short

dig -6 @2001:db8:10:2::53 web.campus.test AAAA +dnssec +short
dig -6 @2001:db8:10:2::55 web.campus.test AAAA +dnssec +short

dig -6 @2001:db8:10:2::55 campus.test DNSKEY +short
```

> **Verification:** Both `NS` and `NS2` return SOA serial `2026121207`, `web.campus.test` = `2001:db8:10:2::70` with identical `RRSIG` signatures, and both public `DNSKEY` records (`257` KSK and `256` ZSK). When `RES`'s `stub-addr` is temporarily switched to `2001:db8:10:2::55`, `dig -6 @2001:db8:10:2::54 web.campus.test AAAA +dnssec` returns `status: NOERROR` with `flags: qr rd ra ad` before restoring `stub-addr` to `2001:db8:10:2::53` for `Checkpoint C4`.
