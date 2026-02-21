#!/bin/bash
# ===============================
# startup.sh pour VXLAN dynamique
# ===============================

# --- Variables configurables ---
# ID du host, passé en variable d'environnement
# Ex: docker run -e HOST_ID=1 ...
HOST_ID=${HOST_ID:-1}        # par défaut 1 si non défini
VXLAN_ID=10
VXLAN_GROUP=239.1.1.1
VXLAN_PORT=4789
BRIDGE_NAME=br0

# IP des hosts dans le VXLAN
HOST_IP="10.10.10.$HOST_ID/24"

# --- 1. Créer le bridge ---
ip link add name $BRIDGE_NAME type bridge
ip link set $BRIDGE_NAME up

# --- 2. Créer le VXLAN dynamique ---
ip link add vxlan$VXLAN_ID type vxlan id $VXLAN_ID dev eth0 group $VXLAN_GROUP dstport $VXLAN_PORT
ip link set vxlan$VXLAN_ID master $BRIDGE_NAME
ip link set vxlan$VXLAN_ID up

# --- 3. Connecter l'interface du host au bridge ---
ip link set eth1 master $BRIDGE_NAME
ip link set eth1 up

# --- 4. Configurer IP sur l'interface host ---
ip addr add $HOST_IP dev eth1
ip link set eth1 up

# --- 5. Vérifications (optionnel) ---
echo "===== Interfaces ====="
ip link show
echo "===== Bridge info ====="
bridge link
echo "===== VXLAN FDB ====="
bridge fdb show

echo "Startup terminé. Host IP: $HOST_IP"

