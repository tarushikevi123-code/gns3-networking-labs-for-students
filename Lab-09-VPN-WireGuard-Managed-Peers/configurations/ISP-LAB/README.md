# ISP-LAB – Responder Peer

**Underlay:** `2001:db8:30:1::1/64` on `eth0`  
**Endpoint loopback:** `2001:db8:ffff::1/128`  
**Overlay:** `fd42:73:7::2/128` on `wg-lab`  
**WireGuard listening port:** UDP `51820`

ISP-LAB responds to Host-1 and learns its outer endpoint from authenticated WireGuard traffic. It uses Host-1's public key in `peer.pub` and keeps its own private key in `/etc/wireguard/c7/private`.

The return route for the internal `2001:db8:10::/48` remains part of the existing underlay routing. The overlay is not redistributed into OSPF.
