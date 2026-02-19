watchfrr

Définition :
Superviseur des démons FRR.

Rôle général :

Surveille les processus FRR

Redémarre automatiquement un démon s’il crash

Dans ton projet :

Garantit que bgpd / ospfd / isisd restent actifs

Assure la stabilité du routeur container

🔹 zebra

Définition :
Gestionnaire de la RIB (Routing Information Base).

Rôle général :

Interface entre les protocoles de routage et le noyau Linux

Installe les routes dans la table de routage système

Dans ton projet :

Reçoit les routes de BGP / OSPF / IS-IS

Les injecte dans ip route

Permet que le forwarding fonctionne réellement

👉 Sans zebra → les routes ne seraient pas installées dans Linux.

🔹 bgpd

Définition :
Démon BGP (Border Gateway Protocol).

Rôle général :

Gère les sessions BGP (TCP 179)

Applique les règles de sélection de route

Maintient la BGP table

Dans ton projet :

Établit eBGP entre AS65001 et AS65002

Échange les préfixes loopback

Implémente la logique inter-AS

🔹 ospfd

Définition :
Démon OSPF (Open Shortest Path First).

Rôle général :

Protocole IGP à état de liens

Calcule le plus court chemin (SPF / Dijkstra)

Dans ton projet :

Assure le routage intra-AS

Permet aux routeurs internes de connaître le border router

Fournit la connectivité interne aux préfixes BGP

🔹 isisd

Définition :
Démon IS-IS (Intermediate System to Intermediate System).

Rôle général :

IGP à état de liens

Alternative à OSPF

Fonctionne directement sur couche 2

Dans ton projet :

Peut remplacer OSPF comme IGP interne

Montre que ton image supporte plusieurs moteurs IGP

Répond à l’exigence “IS-IS routing engine service”

🔹 staticd

Définition :
Gestionnaire des routes statiques.

Rôle général :

Permet de configurer des routes statiques via FRR

Les injecte dans zebra

Dans ton projet :

Optionnel

Peut servir pour une route par défaut

Utile pour tests ou redistribution

🧠 Vue d’ensemble dans ton architecture
Démon	Niveau
watchfrr	Supervision
zebra	Interface noyau
bgpd	Inter-AS
ospfd	Intra-AS
isisd	Alternative IGP
staticd	Routes fixes
🎯 Architecture logique interne FRR
bgpd / ospfd / isisd / staticd
            ↓
          zebra
            ↓
        Kernel Linux
            ↓
         Forwarding
