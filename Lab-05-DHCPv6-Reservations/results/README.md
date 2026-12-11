# Verification Results

## DHCPv6 allocation

The first successful client exchange showed an Advertise offering IAADDR `2001:db8:10:2::120`, followed by a Request and successful Reply. CL displayed the reserved address on `ens3` alongside its SLAAC address.

## Reboot persistence

After reboot, the ISC DHCP client entered `INIT-REBOOT`, sent a Confirm for `2001:db8:10:2::120`, and received a Reply with status **Success: All addresses are on-link**. The client bound the lease again.

## Wireshark

The capture on the CL-to-Switch1 link showed Renew and Reply packets with the configured client DUID and IA Address `2001:db8:10:2::120`.

## Connectivity

A Host-1 to Host-2 test to `2001:db8:10:2::10` succeeded with 3 packets received and 0% packet loss.

Add the final baseline ping outputs and a concise measured-results table before submission.
