# FILE Server

FILE provides the reference file from `/srv/course/proof.txt`.

Services:

- Apache2 WebDAV over HTTPS (TCP 443).
- OpenSSH / SFTP (TCP 22).
- Encrypted SMBv3 (TCP 445).

The shared file is read-only. Add only the non-secret Apache and Samba configuration files here.
