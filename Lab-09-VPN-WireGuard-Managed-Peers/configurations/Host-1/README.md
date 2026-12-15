# Host-1 – Initiator Peer

**Underlay:** `2001:db8:10:3::2/64` on `eth0`  
**Underlay gateway:** `2001:db8:10:3::1`  
**Overlay:** `fd42:73:7::1/128` on `wg-lab`  
**Remote endpoint:** `[2001:db8:ffff::1]:51820`

Host-1 initiates the WireGuard tunnel. It uses ISP-LAB's public key in `peer.pub` and keeps its own private key in `/etc/wireguard/c7/private`.

The unreachable `fd42:73:7::/64` route with metric 2048 is a fail-closed safeguard. The specific peer route through `wg-lab` has metric 1024.

The included `up.sh` is the C7 startup script used in the Docker guest environment. It first restores the existing IPv6 setup using `/root/configure-ipv6.sh`.
