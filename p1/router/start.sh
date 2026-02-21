#!/bin/bash

# Activer le forwarding IP
sysctl -w net.ipv4.ip_forward=1

# Démarrer FRR
/usr/lib/frr/frrinit.sh start

# Ouvrir un shell interactif
exec /bin/bash
