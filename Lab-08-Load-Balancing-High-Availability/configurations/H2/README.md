# H2 – Backend 1

Address: `2001:db8:10:2::10/64`  
Marker: `H2` · HTTP port: `8081`

The Docker-based H2 node serves a small marker page from `/srv/c6-marker`:

```bash
mkdir -p /srv/c6-marker
printf '%s\n' 'H2' > /srv/c6-marker/index.html
python3 -m http.server 8081 --bind 2001:db8:10:2::10 --directory /srv/c6-marker
```

The supplied appendix records persistent background startup using `nohup` and `/etc/rc.local`, because this Docker container does not run systemd as PID 1.
