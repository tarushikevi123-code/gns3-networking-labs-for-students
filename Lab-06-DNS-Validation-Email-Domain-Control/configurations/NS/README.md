# NS – Primary Authoritative DNS Server (`campus.test`)

This directory contains the non-secret BIND9 configuration and zone files for **`NS`**, the primary authoritative DNS server in the isolated IPv6 laboratory network (`Checkpoint C4`).

| Parameter | Value |
| :--- | :--- |
| **Node Role** | Primary Authoritative DNS (`recursion no`) |
| **IPv6 Address** | `2001:db8:10:2::53/64` (Gateway: `2001:db8:10:2::1`) |
| **Authoritative Zone** | `campus.test` |
| **DNSSEC Algorithm** | `ECDSAP256SHA256` (Algorithm `13`) |
| **Key Tags** | KSK `29064` (`flags 257`) / ZSK `59159` (`flags 256`) |
| **Checkpoint `C4` Serial** | `2026121207` (`DNSSEC signed`) |

> [!CAUTION]
> **Security Boundary:** Never commit `/root/campus-keys/*.private`, DKIM private keys, passwords, or transfer tokens to this repository. Only public records and non-secret configuration files belong in `configurations/NS/`.

---

## Repository Files in This Folder

| File | Description |
| :--- | :--- |
| `named.conf.options` | Global BIND9 options (`recursion no`, IPv6 listener, `dnssec-validation no`) |
| `named.conf.local` | Primary zone declaration pointing `campus.test` to `/etc/bind/campus.signed` |
| `campus.zone` | Unsigned source zone (`AAAA`, `SPF`, and `DKIM` `s1._domainkey` records at serial `2026121207`) |

---

## Step-by-Step Build & Configuration Guide

### 1. Configure Static IPv6 Networking & Install Packages

Run as `root` on **`NS`**:

```bash
cat <<'EOF' > /etc/network/interfaces
auto lo
iface lo inet loopback

auto ens3
iface ens3 inet6 static
    address 2001:db8:10:2::53/64
    gateway 2001:db8:10:2::1
EOF

ifdown ens3 2>/dev/null; ifup ens3
apt-get update && apt-get install -y bind9 ldnsutils dnsutils openssl
```

> **Verification:** `ip -6 addr show ens3` shows `2001:db8:10:2::53/64` and `systemctl is-active named` returns `active`.

---

### 2. Configure BIND9 as an Authoritative-Only Server

Disable recursion in `/etc/bind/named.conf.options` and point `/etc/bind/named.conf.local` to the signed zone file:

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

named-checkconf
```

> **Verification:** `named-checkconf` exits silently with status `0`.

---

### 3. Generate DNSSEC KSK and ZSK Keys

Generate the `ECDSAP256SHA256` Key Signing Key (`29064`) and Zone Signing Key (`59159`) inside `/root/campus-keys` (kept strictly local on `NS`):

```bash
mkdir -p /root/campus-keys && cd /root/campus-keys
ldns-keygen -a ECDSAP256SHA256 -k campus.test
ldns-keygen -a ECDSAP256SHA256 campus.test
ls -l /root/campus-keys
```

> **Verification:** Two key pairs exist in `/root/campus-keys`: `Kcampus.test.+013+29064.{key,private}` (`flags 257`) and `Kcampus.test.+013+59159.{key,private}` (`flags 256`).

---

### 4. Export the Public KSK Trust Anchor for `RES`

Format the public KSK (`flags 257`) for Unbound on `RES` (`2001:db8:10:2::54`) and verify its SHA-256 fingerprint:

```bash
awk '!/^;/{print $1, "3600", $2, $3, $4, $5, $6, $7}' \
  /root/campus-keys/Kcampus.test.+013+29064.key | tee /root/campus.key | sha256sum
```

> **Verification:** `/root/campus.key` contains `campus.test. 3600 IN DNSKEY 257 3 13 ...` and `sha256sum` outputs `eb8427f420bb2c517dea0825b1670fa9ac8af0992cb18a839cc15c966c957645`.

---

### 5. Create `campus.zone` (Base Records, SPF & DKIM) and Sign

Populate `/etc/bind/campus.zone` with the `AAAA` records (`file` `::60`, `web` `::70`), SPF policy (`-all`), and `s1._domainkey` DKIM public key generated on `CL`, then sign the zone with `ldns-signzone`:

```bash
cat <<'EOF' > /etc/bind/campus.zone
$ORIGIN campus.test.
$TTL 60

@       IN SOA  ns1.campus.test. admin.campus.test. (
                2026121202  ; Serial
                3600        ; Refresh
                900         ; Retry
                604800      ; Expire
                60 )        ; Minimum TTL

@       IN NS   ns1.campus.test.
ns1     IN AAAA 2001:db8:10:2::53
file    IN AAAA 2001:db8:10:2::60
web     IN AAAA 2001:db8:10:2::70

; Section 3: SPF policy
@       IN TXT  "v=spf1 ip6:2001:db8:10:2::60 -all"

; Section 4: DKIM public key (selector s1)
s1._domainkey IN TXT "v=DKIM1; k=rsa; p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA02" "80EBT+WVFFZaOwBn061KMwA32iR4veLV42zwgiHKfQa6TfA8KG6lsISqZljvSwLL" "T3oeNIwQ05rHvU4MXaz0PhLX+8ypKWaf06BPo+RbwwOevMrpUTaHKUrEp8E+X44Y" "CAQPP1po2v3PIRsPIL1Z8HgM5jN+aDyeDbCvG1Pp96nLuPzci4vLlaowoH985WNy" "d8t/De1i0jGfL5Rfrv+47sFkirNTCzTDS0tS9pebQK0QgcWiDiLZOGPv62j2auMS" "whomJYA2mvXxltHYikPphxZMR6YUyodsK0Zec+g1nTYS6gLN6Wx/FiXuj3K0Jf9S" "Lb/pUU06Zcf0amYAQ8rwIDAQAB"
EOF

cd /root/campus-keys
ldns-signzone -o campus.test -f /etc/bind/campus.signed /etc/bind/campus.zone \
  Kcampus.test.+013+29064 Kcampus.test.+013+59159
chmod 644 /etc/bind/campus.signed
named-checkconf -z && systemctl reload named
```

> **Verification:** `named-checkconf -z` outputs `zone campus.test/IN: loaded serial 2026121202 (DNSSEC signed)` and `dig -6 @2001:db8:10:2::53 file.campus.test AAAA +dnssec` returns `flags: qr aa rd` with an `RRSIG`.

---

### 6. Offline ACME `DNS-01` Challenge Cycle & Final Checkpoint `C4` State

Compute the base64url SHA-256 digest from the offline fixture `labtoken.labthumb` (`LHtFx3OUVRZQs5zvYtFnRjf3TpxFh58l5hPu8grkMbA`), publish `_acme-challenge.web`, verify visibility via `RES`, and remove the challenge record to reach the final `Checkpoint C4` serial (`2026121207`):

```bash
# 6a. Publish _acme-challenge.web TXT and sign (serial 2026121204)
VAL=$(printf %s 'labtoken.labthumb' | openssl dgst -sha256 -binary | openssl base64 -A | tr '+/' '-_' | tr -d '=')
echo "_acme-challenge.web IN TXT \"$VAL\"" >> /etc/bind/campus.zone
sed -i 's/202612120[0-9]/2026121204/' /etc/bind/campus.zone

cd /root/campus-keys
ldns-signzone -o campus.test -f /etc/bind/campus.signed /etc/bind/campus.zone \
  Kcampus.test.+013+29064 Kcampus.test.+013+59159
chmod 644 /etc/bind/campus.signed && systemctl reload named

# 6b. Remove _acme-challenge.web after RES verification and re-sign (serial 2026121207 at C4)
sed -i '/_acme-challenge\.web/d' /etc/bind/campus.zone
sed -i 's/202612120[0-9]/2026121207/' /etc/bind/campus.zone

ldns-signzone -o campus.test -f /etc/bind/campus.signed /etc/bind/campus.zone \
  Kcampus.test.+013+29064 Kcampus.test.+013+59159
chmod 644 /etc/bind/campus.signed
named-checkconf -z && systemctl reload named
```

> **Verification:** `named-checkconf -z` prints `zone campus.test/IN: loaded serial 2026121207 (DNSSEC signed)`, and `dig -6 @2001:db8:10:2::53 _acme-challenge.web.campus.test TXT +dnssec` returns `status: NXDOMAIN` with `NSEC` and `RRSIG` authority records.
