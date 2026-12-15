# LB2 – Backup Load Balancer

Address: `2001:db8:10:2::72/64`  
Role: HAProxy frontend and secondary VRRPv3 owner  
VRID: `66` · Priority: `100`

LB2 uses the same HAProxy backend pool and frontend port as LB1. Its Keepalived configuration uses the same VRRP instance and virtual addresses but a lower priority (100), allowing it to take ownership if LB1 becomes unavailable.

