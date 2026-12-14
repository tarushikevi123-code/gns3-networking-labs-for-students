# Host-1 Client Configuration

* Node – `Host-1`
* IPv6 Address – `2001:db8:10:3::2/64` (`eth0`)
* Default Gateway – `2001:db8:10:3::1` (`R1`)
* DNS Resolver – `2001:db8:10:2::54` (`RES`)
* Operating System – Ubuntu (`resolute` minimal)
* Client Utilities – `curl`, `openssh-client` (`sftp`, `scp`, `ssh-keygen`), `smbclient`

---

## 1. IPv6 Networking and DNS Resolution

### `/etc/resolv.conf`

```text
nameserver 2001:db8:10:2::54
```

### `~/configure-ipv6.sh`

```bash
#!/bin/bash
sysctl -w net.ipv6.conf.all.disable_ipv6=0
sysctl -w net.ipv6.conf.default.disable_ipv6=0
ip -4 addr flush dev eth0
ip -6 addr replace 2001:db8:10:3::2/64 dev eth0
ip -6 route replace default via 2001:db8:10:3::1
```

### Active Interface and Route Verification

```text
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0             UNKNOWN        2001:db8:10:3::2/64
default via 2001:db8:10:3::1 dev eth0 metric 1024 pref medium
```

---

## 2. WebDAV over HTTPS Client Trust (`TCP/443`)

* Pinned CA certificate path – `~/file.crt` (copied out-of-band from `FILE:/etc/ssl/certs/file.crt`)
* Certificate SHA-256 – `f189690e0d368df9bf24daf5521d2e2aae2501e322d4fc5701742722d59e2d77`

### Client Verification Commands

```bash
curl -i --cacert ~/file.crt -u reader -X PROPFIND -H 'Depth: 1' [https://file.campus.test/dav/](https://file.campus.test/dav/)
curl --cacert ~/file.crt -u reader --fail [https://file.campus.test/dav/proof.txt](https://file.campus.test/dav/proof.txt) -o dav.txt
curl -i --cacert ~/file.crt [https://file.campus.test/dav/proof.txt](https://file.campus.test/dav/proof.txt)
```

---

## 3. SFTP over SSH Client Key and Known Host (`TCP/22`)

* Client keypair – `~/.ssh/c5` (`0600`, private) and `~/.ssh/c5.pub` (`0644`, public Ed25519 key)
* Verified server host key fingerprint – `SHA256:quSZ3ixV4NqEEvPkIWlNYE0QJH70Ig2jaWGmoNnkozM` (`~/.ssh/known_hosts`)

### Optional `~/.ssh/config`

```text
Host file.campus.test
    HostName file.campus.test
    User reader
    IdentityFile ~/.ssh/c5
    IdentitiesOnly yes
    StrictHostKeyChecking yes
```

### Client Verification Commands

```bash
ssh-keygen -t ed25519 -f ~/.ssh/c5
ssh-copy-id -i ~/.ssh/c5.pub reader@file.campus.test
sftp -i ~/.ssh/c5 reader@file.campus.test
```

---

## 4. SMBv3 Client Configuration and Commands (`TCP/445`)

* Negotiated protocol version – `SMB3` (`-m SMB3` enforces SMBv3 transport encryption)
* Target share – `//file.campus.test/course`

### Client Verification Commands

```bash
smbclient //file.campus.test/course -U reader -m SMB3 -c 'get proof.txt smb.txt'
smbclient //file.campus.test/course -U reader -m SMB3 -c 'put dav.txt denied.txt'
```

---

## 5. Retrieved Artifacts and Integrity Verification

* Downloaded files in `/root` – `dav.txt`, `sftp.txt`, `smb.txt` (`13` bytes each, payload `C5 reference`)

```bash
sha256sum dav.txt sftp.txt smb.txt
```

```text
8e148f2821aab72650dbe39cb38dec6f9aa5f06f967ec82285b125c7b93dee32  dav.txt
8e148f2821aab72650dbe39cb38dec6f9aa5f06f967ec82285b125c7b93dee32  sftp.txt
8e148f2821aab72650dbe39cb38dec6f9aa5f06f967ec82285b125c7b93dee32  smb.txt
```

---

## 6. Excluded Secret Files

The following sensitive file remains on `Host-1` only and is intentionally excluded from version control:

* `/root/.ssh/c5` (Ed25519 client private key)
