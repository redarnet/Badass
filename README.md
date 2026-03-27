# BADASS — BGP at Doors of Autonomous Systems

> Projet de simulation réseau autour de **BGP**, **VXLAN** et **BGP-EVPN**, réalisé avec **GNS3**, **Docker** et **FRRouting**.

## Présentation

**BADASS** est un projet de découverte et de mise en pratique des mécanismes modernes de routage et d’overlay réseau utilisés dans les infrastructures opérateurs et data centers.

Le projet est découpé en **3 parties progressives** :

- **P1** — Mise en place d’une infrastructure IP fonctionnelle avec **OSPF**
- **P2** — Création d’un réseau **VXLAN** (overlay L2 sur underlay L3)
- **P3** — Automatisation du plan de contrôle avec **BGP-EVPN**

L’objectif est de comprendre comment des machines éloignées physiquement peuvent être intégrées dans un **même domaine Ethernet**, tout en s’appuyant sur un **réseau IP routé**.

---

# Objectifs pédagogiques

À travers ce projet, on cherche à comprendre :

- la différence entre **underlay** et **overlay**
- le rôle des protocoles **OSPF** et **BGP**
- le fonctionnement de **VXLAN**
- comment **BGP-EVPN** permet de distribuer dynamiquement les informations L2/L3
- pourquoi les architectures modernes de data center n’utilisent plus uniquement des VLANs classiques

---

# Stack technique

Le projet s’appuie sur les composants suivants :

- **GNS3** — simulation et topologie réseau
- **Docker** — exécution des routeurs et hôtes sous forme de conteneurs
- **FRRouting (FRR)** — suite de routage open-source
  - `zebra`
  - `ospfd`
  - `bgpd`
- **Linux networking**
  - bridges
  - interfaces VXLAN
  - forwarding L2/L3

---

# Structure du projet

```bash
Badass/
├── p1/                  # Partie 1 : OSPF / routage de base
├── p2/                  # Partie 2 : VXLAN statique et multicast
├── p3/                  # Partie 3 : BGP EVPN
├── bgp_revision.html    # Fiche / support de révision
└── README.md
```

---

# Vue d’ensemble de l’architecture

Le projet repose sur une idée centrale :

## Underlay
Le **réseau IP de transport** entre les routeurs.

Il sert à :
- transporter les paquets VXLAN
- assurer la connectivité entre les VTEP
- échanger les routes de loopback via **OSPF**

## Overlay
Le **réseau logique superposé** au-dessus de l’underlay.

Il sert à :
- étendre un domaine Ethernet à distance
- faire communiquer des hôtes comme s’ils étaient sur le même LAN
- transporter du trafic L2 à travers un réseau L3

---

# Partie 1 — Mise en place de l’underlay avec OSPF

## Objectif

Construire un réseau IP fonctionnel entre plusieurs routeurs virtuels, capable d’acheminer des paquets d’un point à un autre.

---

## Concepts abordés

### Routage IP
Un routeur choisit le meilleur chemin vers une destination IP en s’appuyant sur sa **table de routage**.

### OSPF
**OSPF (Open Shortest Path First)** est un protocole de routage **intra-AS**.

Il permet à chaque routeur de :
- découvrir ses voisins
- apprendre la topologie
- calculer les meilleurs chemins

### Loopback (`lo`)
Chaque routeur possède une **interface loopback** stable, par exemple :

```bash
1.1.1.1/32
1.1.1.2/32
1.1.1.3/32
...
```

Ces adresses sont importantes car elles servent souvent de :

- **router-id**
- **adresse de peering BGP**
- **adresse VTEP** en VXLAN/EVPN

---

## Résultat attendu

À la fin de P1 :

- les routeurs se voient en **OSPF**
- les loopbacks sont joignables
- les hôtes peuvent communiquer à travers l’infrastructure

---

## Vérifications utiles

```bash
vtysh -c "show ip ospf neighbor"
vtysh -c "show ip route"
ping <loopback distante>
```

---

# Partie 2 — VXLAN : créer un réseau L2 au-dessus d’un réseau L3

## Objectif

Faire communiquer deux hôtes comme s’ils étaient dans le **même réseau Ethernet**, alors qu’ils sont reliés par un réseau IP routé.

---

## Concepts abordés

### VXLAN
**VXLAN (Virtual eXtensible LAN)** encapsule des **trames Ethernet (L2)** dans des **paquets UDP/IP (L3)**.

Il permet donc de transporter un réseau local à travers une infrastructure routée.

### Paramètres importants

- **VNI** : identifiant du réseau VXLAN  
  > Exemple : `10`
- **Port UDP** : `4789`
- **VTEP** : **VXLAN Tunnel Endpoint**  
  > C’est l’équipement qui encapsule et décapsule le trafic VXLAN

---

## Bridge Linux

Un **bridge** Linux joue le rôle d’un **switch virtuel**.

Dans le projet, il sert à relier :

- l’interface locale du host (`eth1`)
- l’interface VXLAN (`vxlan10`)

Exemple :

```bash
ip link add br0 type bridge
ip link set br0 up
ip link set vxlan10 master br0
ip link set eth1 master br0
```

👉 Ici, `br0` devient le point de commutation L2 local.

---

## Deux approches dans P2

## 1. VXLAN statique
Chaque VTEP connaît explicitement son voisin :

```bash
ip link add vxlan10 type vxlan id 10 remote <IP distante> dstport 4789 dev eth0
```

### Avantage
- simple à comprendre

### Inconvénient
- peu scalable
- configuration manuelle

---

## 2. VXLAN multicast
Les VTEP rejoignent un **groupe multicast** :

```bash
ip link add vxlan10 type vxlan id 10 group 239.1.1.1 dstport 4789 dev eth0
```

### Avantage
- découverte dynamique
- plus proche d’un comportement “réseau partagé”

### Inconvénient
- toujours basé sur du flood-and-learn
- reste limité à grande échelle

---

## Résultat attendu

À la fin de P2 :

- deux hôtes distants peuvent communiquer dans le **même segment L2**
- on peut observer l’encapsulation VXLAN dans **Wireshark**
- le bridge Linux relie correctement l’interface locale et le tunnel VXLAN

---

## Vérifications utiles

```bash
ip -d link show
bridge link
bridge fdb show
ping <host distant>
```

### Capture Wireshark
Filtre utile :

```bash
udp.port == 4789
```

---

# Partie 3 — BGP EVPN : automatiser le plan de contrôle

## Objectif

Remplacer les mécanismes manuels / flood-and-learn par un **plan de contrôle distribué** reposant sur **BGP EVPN**.

---

# Pourquoi EVPN ?

Dans P2, les VTEP peuvent transporter le trafic, mais ils n’ont pas encore un vrai mécanisme intelligent pour apprendre :

- quelles **MAC** sont derrière quel VTEP
- quelles **IP** sont associées à quelles machines
- quels VTEP participent au réseau

Avec **BGP-EVPN**, ces informations sont **annoncées proprement via BGP**.

---

# Concepts abordés

## BGP
**BGP (Border Gateway Protocol)** est le protocole utilisé classiquement entre systèmes autonomes sur Internet.

Dans ce projet, il est réutilisé comme **plan de contrôle** pour l’overlay VXLAN.

---

## EVPN
**EVPN (Ethernet VPN)** est une extension de BGP qui permet de distribuer :

- des **adresses MAC**
- des **associations MAC/IP**
- des informations sur les **VTEP**
- des informations sur les **VNI**

Autrement dit :

> au lieu de propager uniquement des routes IP, on propage aussi des informations de niveau 2.

---

# Routes EVPN importantes

## Route Type 2 — MAC/IP Advertisement

Elle sert à annoncer :

- une **adresse MAC**
- éventuellement une **adresse IP**
- le **VTEP** derrière lequel se trouve cet hôte

### Interprétation
> “Cet hôte se trouve derrière moi.”

---

## Route Type 3 — Inclusive Multicast Ethernet Tag

Elle sert à annoncer :

- la présence d’un **VTEP**
- sa participation à un **VNI donné**

### Interprétation
> “Je fais partie de ce réseau VXLAN/EVPN.”

---

## Point important
⚠️ **Les “Type 2” et “Type 3” ne correspondent pas aux couches OSI 2 et 3.**

Ce sont simplement des **types de routes BGP EVPN**.

---

# Route Reflector

Dans une architecture BGP classique, chaque routeur devrait établir une session avec tous les autres.

Avec plusieurs routeurs, cela devient vite peu pratique.

Un **Route Reflector (RR)** permet de simplifier cela :

- chaque routeur parle au RR
- le RR redistribue les routes EVPN

### Sans RR
Topologie full mesh → beaucoup de sessions

### Avec RR
Topologie centralisée → plus simple et plus scalable

---

# Résultat attendu

À la fin de P3 :

- les routeurs échangent des routes **BGP EVPN**
- les **VTEP** se découvrent automatiquement
- les **MAC/IP** des hôtes sont annoncées dynamiquement
- le VXLAN fonctionne sans configuration statique de voisins

---

## Vérifications utiles

```bash
vtysh -c "show bgp summary"
vtysh -c "show bgp l2vpn evpn summary"
vtysh -c "show bgp l2vpn evpn"
vtysh -c "show evpn vni"
```

---

# Lecture des résultats EVPN

## Avant de démarrer les hôtes
On observe souvent uniquement des **routes Type 3** :

- les VTEP sont connus
- mais aucun hôte n’a encore été appris

## Après génération de trafic
Des **routes Type 2** apparaissent :

- les MAC sont apprises
- les hôtes deviennent joignables à travers l’overlay

👉 En pratique, un simple **ping** suffit souvent à déclencher cet apprentissage.

---

# Rôle des démons FRRouting

## `zebra`
Daemon central de FRR.

Il sert à :

- communiquer avec le kernel Linux
- voir les interfaces (`eth0`, `vxlan10`, `br0`, `lo`)
- injecter les routes dans la table du système
- relier la logique FRR au réseau Linux

👉 Très important pour EVPN/VXLAN.

---

## `ospfd`
Daemon OSPF.

Il sert à :
- annoncer les réseaux internes
- assurer la connectivité IP de l’underlay

---

## `bgpd`
Daemon BGP.

Il sert à :
- établir les sessions BGP
- échanger les routes EVPN
- distribuer les informations de contrôle de l’overlay

---

# Layer 2 vs Layer 3

| Couche | Rôle | Exemples |
|---|---|---|
| **Layer 2** | Transport local, commutation Ethernet | MAC, bridge, VXLAN, switch |
| **Layer 3** | Routage entre réseaux | IP, OSPF, BGP, routeur |

Dans ce projet :

- **OSPF** travaille dans l’underlay **L3**
- **VXLAN** transporte du **L2 au-dessus du L3**
- **EVPN** distribue le plan de contrôle de cet overlay

---

# Installation

## Prérequis

- Docker
- GNS3
- Make
- Wireshark (optionnel mais recommandé)

---

# Lancement

## Partie 1

```bash
cd p1
make
```

Importer ensuite les images dans GNS3 et lancer la topologie associée.

---

## Partie 2

```bash
cd p2
```

Configurer ensuite :

- les interfaces
- le bridge `br0`
- l’interface `vxlan10`

---

## Partie 3

```bash
cd p3
```

Configurer ensuite :

- OSPF
- loopbacks
- sessions BGP
- EVPN
- bridge + VXLAN

---

# Dépannage

## OSPF ne monte pas
Vérifier :

```bash
vtysh -c "show ip ospf neighbor"
ip addr
ip route
```

---

## BGP ne monte pas
Vérifier :

```bash
vtysh -c "show bgp summary"
ping <loopback distante>
```

Si la loopback distante n’est pas joignable, le peering BGP ne peut pas monter.

---

## EVPN n’annonce pas les hôtes
Vérifier :

```bash
vtysh -c "show bgp l2vpn evpn"
bridge fdb show
vtysh -c "show evpn vni"
```

Causes fréquentes :

- `zebra` non démarré ou démarré trop tôt
- bridge/VXLAN créés après FRR
- absence de trafic hôte
- mauvais binding entre `br0` et `vxlan10`

---

## VXLAN non visible
Vérifier :

```bash
ip -d link show vxlan10
bridge link
```

---

# Ce qu’il faut savoir pour la soutenance

## 1. Expliquer l’architecture
Tu dois pouvoir expliquer clairement :

- ce qu’est l’**underlay**
- ce qu’est l’**overlay**
- le rôle de **VXLAN**
- le rôle de **BGP EVPN**

---

## 2. Expliquer le chemin d’un paquet
Exemple :

- un host envoie une trame Ethernet
- elle entre dans `eth1`
- passe dans `br0`
- est encapsulée dans `vxlan10`
- traverse le réseau IP underlay
- est décapsulée chez le VTEP distant

---

## 3. Expliquer Type 2 vs Type 3
Tu dois pouvoir dire simplement :

- **Type 2** = annonce des **hôtes**
- **Type 3** = annonce des **VTEP**

---

## 4. Expliquer pourquoi on utilise des loopbacks
Les loopbacks servent à :

- identifier les routeurs
- établir les peerings BGP
- servir d’adresse VTEP

---

# Ressources

- `bgp_revision.html`
- Documentation FRRouting
- Documentation GNS3
- RFC 7348 (VXLAN)
- RFC 7432 (EVPN)

---

# Auteur

Projet réalisé dans le cadre de **42** — module réseau / infrastructure.

---