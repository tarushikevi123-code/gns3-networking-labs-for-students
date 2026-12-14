# Host-1 Client

Host-1 uses RES (`2001:db8:10:2::54`) for DNS resolution and accesses `file.campus.test`.

The client uses:

- `curl` for WebDAV over HTTPS.
- An Ed25519 SSH key for SFTP.
- `smbclient` with SMB3 for the Samba share.

Do not commit the SSH private key or stored passwords.
