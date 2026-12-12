# CL – Mail & Protocol Evaluation Host (SPF & DKIM)

This directory contains the non-secret resolver configuration, public DKIM key material, and Python evaluation scripts for **`CL`**, the client evaluation host used to test SPF sender authorization and DKIM message integrity in the isolated IPv6 laboratory network (`Checkpoint C4`).

| Parameter | Value |
| :--- | :--- |
| **Node Role** | Mail & Protocol Evaluation Host (SPF & DKIM) |
| **Network / Prefix** | Service LAN `2001:db8:10:2::/64` (Gateway: `2001:db8:10:2::1`) |
| **Configured Resolver** | `2001:db8:10:2::54` (`RES` – Unbound Validating Resolver) |
| **Evaluation Libraries** | `python3-spf`, `python3-dkim`, `dnsutils`, `openssl` |
| **DKIM Selector / Key** | `s1._domainkey.campus.test` (2048-bit RSA, `RSA-SHA256`) |
| **Checkpoint `C4` Status** | Verified (SPF `pass`/`fail` & DKIM `True`/`False` tamper check) |

---

## Repository Files in This Folder

| File | Description |
| :--- | :--- |
| `resolv.conf` | Resolver configuration pointing `CL` exclusively to `RES` (`nameserver 2001:db8:10:2::54`) |
| `mail.b64` | Public 2048-bit RSA DKIM key (base64 DER) published under `s1._domainkey.campus.test` |
| `verify_spf.py` | Standalone `python3-spf` script evaluating authorized (`::60`) vs. unauthorized (`::10`) sender IPs |
| `verify_dkim.py` | Standalone `python3-dkim` script verifying intact (`sample-A`) vs. modified (`sample-B`) message bodies |

---

## Step-by-Step Build & Evaluation Guide

### 1. Configure Resolver (`RES` `::54`) & Install Packages

Run as `root` on **`CL`** so all DNS lookups route through the validating resolver `RES` (`2001:db8:10:2::54`), and install `python3-spf`, `python3-dkim`, `dnsutils`, and `openssl`:

```bash
printf "nameserver 2001:db8:10:2::54\n" > /etc/resolv.conf
if [ -f /etc/network/interfaces ]; then
    sed -i '/dns-nameservers/d' /etc/network/interfaces
    echo "    dns-nameservers 2001:db8:10:2::54" >> /etc/network/interfaces
fi

apt-get update && apt-get install -y python3-spf python3-dkim dnsutils openssl
cat /etc/resolv.conf
```

> **Verification:** `cat /etc/resolv.conf` outputs `nameserver 2001:db8:10:2::54` and `ping -6 -c 2 2001:db8:10:2::54` succeeds with `0%` packet loss.

---

### 2. Evaluate SPF Policy with `python3-spf` (Section 3)

Verify that `CL` retrieves `"v=spf1 ip6:2001:db8:10:2::60 -all"` from `RES`, then evaluate two candidate SMTP client IPv6 addresses (`2001:db8:10:2::60` and `2001:db8:10:2::10`) for envelope sender `lab@campus.test` without transmitting live mail:

```bash
dig TXT campus.test +short

python3 <<'PY'
import spf

for ip in ('2001:db8:10:2::60', '2001:db8:10:2::10'):
    print(ip)
    print(spf.check2(i=ip, s='lab@campus.test', h='mail.campus.test'))
PY
```

> **Verification:** `dig` returns `"v=spf1 ip6:2001:db8:10:2::60 -all"`. `spf.check2()` returns `('pass', 'sender SPF authorized')` for `2001:db8:10:2::60` and `('fail', 'SPF fail - not authorized')` for `2001:db8:10:2::10`.

---

### 3. Generate 2048-Bit RSA DKIM Keypair (`/root/mail.key` & `/root/mail.b64`)

Generate the 2048-bit RSA private signing key (`/root/mail.key`, kept strictly local on `CL`) and export the single-line base64 DER public key (`/root/mail.b64`) for publication under `s1._domainkey.campus.test` on `NS`:

```bash
cd /root
openssl genrsa -out mail.key 2048
chmod 600 mail.key
openssl rsa -in mail.key -pubout -outform DER | openssl base64 -A > mail.b64
cat mail.b64; echo
```

> **Verification:** `/root/mail.key` (`chmod 600`) contains the `BEGIN RSA PRIVATE KEY` PEM block and `/root/mail.b64` outputs the base64 public key string (`MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA0280EBT+...IDAQAB`).

---

### 4. Verify DKIM Signature & Tamper Detection with `python3-dkim` (Section 4)

After publishing `s1._domainkey` and re-signing `campus.test` on `NS`, confirm `CL` resolves the public key via `RES`, signs a test message (`sample-A`), and detects body tampering when `sample-A` is modified to `sample-B`:

```bash
cd /root
dig +short TXT s1._domainkey.campus.test

python3 <<'PY'
import dkim

m = b'From: lab@campus.test\r\nSubject: C4\r\n\r\nsample-A\r\n'
sig = dkim.sign(m, b's1', b'campus.test', open('mail.key', 'rb').read(),
                include_headers=[b'from', b'subject'])
print(dkim.verify(sig + m))
print(dkim.verify(sig + m.replace(b'sample-A', b'sample-B')))
PY
```

> **Verification:** `dig +short TXT s1._domainkey.campus.test` returns `"v=DKIM1; k=rsa; p=MIIBIjAN..."`, and `dkim.verify()` prints `True` for the intact message (`sample-A`) followed by `False` after altering the body to `sample-B`.
