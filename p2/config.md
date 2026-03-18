# Config for redarnet-router-1

## create bridge interface 

First of all, change the shell type to bash so that every command is rightfully interpreted :
```sh
bash
```
### Create a new virtual network bridge named `br0`
```sh
ip link add br0 type bridge
```
### Enable (activate) the bridge interface.
```sh
ip link set dev br0 up
```
### adds the IP address 10.1.1.1 with subnet /24 to the interface eth0
```sh
ip addr add 10.1.1.1/24 dev eth0
```
### check interface
```sh
ip addr show eth0
```
### CREATE THE VXLAN INTERFACE
```sh
ip link add name vxlan10 type vxlan id 10 dev eth0 remote 10.1.1.2 local 10.1.1.1 dstport 4789
```
#### MULTICAST configuration
```sh
ip link add name vxlan10 type vxlan id 10 dev eth0 remote 10.1.1.2 local 10.1.1.1 dstport 4789
```
### Assign an IP address to the VXLAN interface `vxlan10`
```sh
ip addr add  20.1.1.1/24 dev vxlan10
```
### check vxlan infos
```bash
ip -d link show vxlan10
```
### Add the physical interface eth1 to bridge br0
```bash
# brctl addif br0 eth1
# or
ip link set dev eth1 master br0
```
### Add the VXLAN tunnel interface to the bridge
```bash
# brctl addif br0 vxlan10
# or
ip link set dev vxlan10 master br0
```
### Activate the network interface vxlan10
```bash
ip link set dev vxlan10 up
```

## MULTICAST Setup
```sh
ip link add br0 type bridge
ip link set dev br0 up
ip addr add 10.1.1.1/24 dev eth0
ip link add name vxlan10 type vxlan id 10 dev eth0 group 239.1.1.1 dstport 4789
ip addr add 20.1.1.1/24 dev vxlan10
ip link set dev eth1 master br0
ip link set dev vxlan10 master br0
ip link set dev vxlan10 up
```

# Config for redarnet-router-2

## create bridge interface

First of all, change the shell type to bash so that every command is rightfully interpreted :
```sh
bash
```
### Add `br0` network bridge 
```sh
ip link add br0 type bridge
```
### Enable (activate) the bridge interface
```sh
ip link set dev br0 up
```
### Add the IP address 10.1.1.2 with subnet /24 to the interface eth0
```sh
ip addr add 10.1.1.2/24 dev eth0
```
### CREATE THE VXLAN INTERFACE
```sh
ip link add name vxlan10 type vxlan id 10 dev eth0 remote 10.1.1.1 local 10.1.1.2 dstport 4789
```
### Assign an IP address to the VXLAN interface `vxlan10`
```sh
ip addr add  20.1.1.2/24 dev vxlan10
```
### Then, activate the network interface vxlan10
```sh
ip link set dev vxlan10 up
```
### Add the physical interface eth1 to bridge br0
```bash
# brctl addif br0 eth1
# or
ip link set dev eth1 master br0
```
### Add the VXLAN tunnel interface to the bridge
```bash
# brctl addif br0 vxlan10
# or
ip link set dev vxlan10 master br0
```

## MULTICAST Setup
```bash
ip link add br0 type bridge
ip link set dev br0 up
ip addr add 10.1.1.2/24 dev eth0
ip link add name vxlan10 type vxlan id 10 dev eth0 group 239.1.1.1 dstport 4789
ip addr add 20.1.1.2/24 dev vxlan10
ip link set dev eth1 master br0
ip link set dev vxlan10 master br0
ip link set dev vxlan10 up
```

# Config for redarnet_host-1

##

### Add IP address to the interface `eth1`
```sh
ip addr add 30.1.1.1/24 dev eth1
```

# Config for redarnet_host-2

## 

### Add IP address to the interface `eth1`
```sh
ip addr add 30.1.1.2/24 dev eth1
```

# MULTICAST