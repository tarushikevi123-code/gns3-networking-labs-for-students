# Configurations

This folder contains the non-secret WireGuard peer setup scripts and public-key references.

- `Host-1/` – initiator peer configuration.
- `ISP-LAB/` – responder peer configuration.

Both scripts expect the private key to be generated locally as `/etc/wireguard/c7/private` and the other peer's public key to be stored as `/etc/wireguard/c7/peer.pub`.

Never commit the file named `private` or any other private key.
