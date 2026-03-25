#!/bin/bash


ip link add br0 type bridge
ip link set br0 up

ip link add vxlan10 type vxlan id 10 dstport 4789 nolearning
ip link set vxlan10 up

brctl addif br0 vxlan10
brctl addif br0 eth1
touch /etc/frr/vtysh.conf


# --- FRR

vtysh << EOF
conf t

interface lo
 ip address $LO_IP/32
exit

interface eth0
 ip address $UNDERLAY_IP
 ip ospf area 0
exit

router ospf
exit

router bgp 1
 bgp router-id $LO_IP
 neighbor $NEIGHBOR_IP remote-as 1
 neighbor $NEIGHBOR_IP update-source lo
exit

address-family l2vpn evpn
 neighbor $NEIGHBOR_IP activate
 advertise-all-vni
exit-address-family

end
write
EOF
