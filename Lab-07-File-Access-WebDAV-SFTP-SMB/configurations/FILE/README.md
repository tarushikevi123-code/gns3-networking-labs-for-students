# FILE Server Configuration (`file.campus.test`)

* Node – `FILE`
* IPv6 Address – `2001:db8:10:2::60/64`
* Default Gateway – `2001:db8:10:2::1`
* DNS Resolver – `2001:db8:10:2::54` (`RES`)
* Operating System – Debian 12
* Active Services – Apache `2.4.72` (WebDAV/HTTPS), OpenSSH (SFTP), Samba `smbd` (SMBv3)

---

## 1. Hostname and IPv6 Networking

### `/etc/hostname`

```text
FILE
```

### `/etc/hosts`

```text
127.0.0.1           localhost
::1                 localhost ip6-localhost ip6-loopback
2001:db8:10:2::60   file.campus.test FILE
```

### `/etc/network/interfaces`

```text
auto lo
iface lo inet loopback

auto eth0
iface eth0 inet6 static
    address 2001:db8:10:2::60/64
    gateway 2001:db8:10:2::1
```

### `/etc/resolv.conf`

```text
nameserver 2001:db8:10:2::54
```

---

## 2. Shared Dataset Permissions (`/srv/course`)

* Directory `/srv/course` – owner `root:root`, permissions `0755` (`drwxr-xr-x`)
* Reference file `/srv/course/proof.txt` – owner `root:root`, permissions `0644` (`-rw-r--r--`), size `13` bytes (`C5 reference`)
* Reference SHA-256 – `8e148f2821aab72650dbe39cb38dec6f9aa5f06f967ec82285b125c7b93dee32`

---

## 3. WebDAV over HTTPS (`TCP/443`)

* Enabled Apache modules – `ssl`, `dav`, `dav_fs`, `auth_basic`, `authn_file`, `authz_user`
* Public certificate path – `/etc/ssl/certs/file.crt`
* Certificate SHA-256 – `f189690e0d368df9bf24daf5521d2e2aae2501e322d4fc5701742722d59e2d77`

### OpenSSL SAN Profile (`file-san.cnf`)

```ini
[req]
default_bits       = 2048
prompt             = no
default_md         = sha256
distinguished_name = dn
x509_extensions    = v3_req

[dn]
CN = file.campus.test

[v3_req]
subjectAltName = @alt_names

[alt_names]
DNS.1 = file.campus.test
```

### `/etc/apache2/sites-available/file-dav.conf`

```apache
<IfModule mod_ssl.c>
    <VirtualHost _default_:443>
        ServerName file.campus.test
        DocumentRoot /var/www/html

        SSLEngine on
        SSLCertificateFile      /etc/ssl/certs/file.crt
        SSLCertificateKeyFile   /etc/ssl/private/file.key

        Alias /dav /srv/course

        <Directory /srv/course>
            DAV On
            Options Indexes FollowSymLinks
            AllowOverride None

            AuthType Basic
            AuthName "C5"
            AuthUserFile /etc/apache2/.htpasswd
            Require valid-user

            <LimitExcept GET HEAD OPTIONS PROPFIND>
                Require all denied
            </LimitExcept>
        </Directory>

        ErrorLog ${APACHE_LOG_DIR}/error.log
        CustomLog ${APACHE_LOG_DIR}/access.log combined
    </VirtualHost>
</IfModule>
```

---

## 4. SFTP over SSH (`TCP/22`)

* Server ED25519 host key fingerprint – `SHA256:quSZ3ixV4NqEEvPkIWlNYE0QJH70Ig2jaWGmoNnkozM`
* Client authorized key path – `/home/reader/.ssh/authorized_keys` (`0600`, owned by `reader:reader`)

### `/etc/ssh/sshd_config.d/c5-sftp.conf`

```text
Port 22
AddressFamily inet6
ListenAddress 2001:db8:10:2::60

HostKey /etc/ssh/ssh_host_ed25519_key

PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys
PermitRootLogin prohibit-password

Subsystem sftp /usr/lib/openssh/sftp-server
```

---

## 5. Encrypted Read-Only SMBv3 (`TCP/445`)

### `/etc/samba/smb.conf`

```ini
[global]
   workgroup = WORKGROUP
   server string = FILE Server
   server role = standalone server
   log file = /var/log/samba/log.%m
   max log size = 1000
   logging = file
   panic action = /usr/share/samba/panic-action %d
   obey pam restrictions = yes
   unix password sync = no
   map to guest = never
   usershare allow guests = no
   server min protocol = SMB3
   server smb encrypt = required

[course]
   path = /srv/course
   read only = yes
   guest ok = no
   valid users = reader
   smb encrypt = required
```

### Active Share Output (`testparm -s`)

```ini
[course]
        path = /srv/course
        server smb encrypt = required
        valid users = reader
```

---

## 6. Excluded Secret Files

The following sensitive files remain on `FILE` only and are intentionally excluded from version control:

* `/etc/ssl/private/file.key` (TLS private key)
* `/etc/apache2/.htpasswd` (Apache HTTP Basic credential hashes)
* `/etc/ssh/ssh_host_ed25519_key` (SSH server private host key)
* `/var/lib/samba/private/passdb.tdb` (Samba user password database)
