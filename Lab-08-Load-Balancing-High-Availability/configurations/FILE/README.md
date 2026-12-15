# FILE – Backend 2 and C5 Services

Address: `2001:db8:10:2::60/64`  
Marker: `FILE` · HTTP port: `8081`

FILE retains the C5 file-access services. The C6 marker page is served separately from `/srv/c6-marker` and is managed by the `c6-marker.service` systemd unit.

The marker service must not replace or modify the existing WebDAV, SFTP or SMB configuration.
