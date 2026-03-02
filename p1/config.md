# BADASS – Part 1
## GNS3 Configuration with Docker

This document explains how to use the two Docker images created for Part 1:

| Image | Role |
|---|---|
| `redarnet-host` | Simulated end host |
| `redarnet-router` | Router running FRRouting (FRR) |

---

## Table of Contents

1. [Verify Docker Images](#1-verify-docker-images)
2. [Import Images into GNS3](#2-import-images-into-gns3)
3. [Create a Test Topology](#3-create-a-test-topology)
4. [Configure Network Interfaces](#4-configure-network-interfaces)
5. [Verify Connectivity](#5-verify-connectivity)
6. [Verify FRRouting Services](#6-verify-frrouting-services)
7. [Requirements Checklist](#7-requirements-checklist-part-1)

---

## 1. Verify Docker Images

After running:

```bash
make
```

Verify the images exist:

```bash
docker images
```

You should see both `redarnet-host` and `redarnet-router` listed.

---

## 2. Import Images into GNS3

### Step 1 – Open GNS3

Start GNS3 and ensure:

- Docker is installed and running
- GNS3 can access Docker via **Edit → Preferences → Docker**

### Step 2 – Add Docker Templates

- Navigate to: **Edit → Preferences → Docker → Docker Containers → New**

- Choose a image :

<img width="747" height="485" alt="image" src="https://github.com/user-attachments/assets/4faf8953-8a68-4f71-b822-2b91d3183189" />

- Click "Next" until "Finish" appears

- Then, click on "Apply" to save the container you just have created :

<img width="788" height="223" alt="image" src="https://github.com/user-attachments/assets/79327ae5-573c-4f4a-abb6-6b4414cf6db8" />

## 3. Create a Test Topology

Example simple topology:

```
Host1 ──── Router ──── Host2
```

In GNS3, click on "Browne all devices".
The containers you have created will be displayed:

<img width="358" height="407" alt="image" src="https://github.com/user-attachments/assets/8ee74a8b-e432-4119-a741-3a53fe6ca2cd" />


Then, drag and drop:

- 2 × `redarnet-host`
- 1 × `redarnet-router`

Then connect them using links (to generate link, click on the "Add a link" button) :

<img width="705" height="311" alt="image" src="https://github.com/user-attachments/assets/0f8b9867-0262-4dec-960d-4ac7cfb4ab0c" />

---

## 4. Configure Network Interfaces

To access a container, right click on one a choose "Auxiliary console".

Inside each container, start by checking available interfaces:

```bash
ip addr
```

Then assign IP addresses manually as follows:

### Host1

```bash
ip addr add 192.168.1.10/24 dev eth0
ip route add default via 192.168.1.1
```

### Router

```bash
ip addr add 192.168.1.1/24 dev eth0
ip addr add 192.168.2.1/24 dev eth1
```

### Host2

```bash
ip addr add 192.168.2.10/24 dev eth0
ip route add default via 192.168.2.1
```

---

## 5. Verify Connectivity

Run a ping from one host to the other:

```bash
ping 192.168.2.1
ping 192.168.1.1
```

If correctly configured, both hosts should be able to communicate through the router.

---

## 6. Verify FRRouting Services

Inside the router container, check running processes:

```bash
ps aux | grep frr
```

Or connect via the FRR shell:

```bash
vtysh
```

Then run diagnostic commands:

```
show ip route
```

Ensure the following services are active:

- `zebra`
- `bgpd`
- `ospfd`
- `isisd`

---

## 7. Requirements Checklist (Part 1)


```bash

vtysh
show ip bgp summary
show ip ospf 
show daemons

```
### Router Image (`redarnet-router`)

- [x] Packet routing software (FRR / zebra)
- [x] `bgpd` service active
- [x] `ospfd` service active
- [x] `isisd` service active
- [x] Busybox or equivalent

### Host Image (`redarnet-host`)

- [x] Busybox or equivalent
- [x] Basic network tools

---

*End of Part 1*
