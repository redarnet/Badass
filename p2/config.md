# Config for redarnet-router-1

## create bridge interface 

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
### 
```sh
ip addr add  20.1.1.1/24 dev vxlan10
```
### check vxlan infos
```bash
ip -d link show vxlan10
```
(continue video at 16:30)