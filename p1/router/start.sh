#!/bin/bash
# start.sh

# Activer IP forwarding
sysctl -w net.ipv4.ip_forward=1

# Assurer permissions
chown -R frr:frr /etc/frr
chown -R frr:frr /var/run/frr
chmod 775 /var/run/frr

[ ! -f /etc/frr/vtysh.conf ] && touch /etc/frr/vtysh.conf && chown frr:frr /etc/frr/vtysh.conf

# Lancer FRR (daemons définis dans /etc/frr/daemons)
/usr/lib/frr/frrinit.sh start

# Créer vtysh.conf si nécessaire

# Ouvrir un shell interactif pour debug/config
exec /bin/bash
