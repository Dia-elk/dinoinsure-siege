# DinoInsure Siège

Simulation d'un réseau d'entreprise complet, conteneurisée sous Docker. L'idée de base : reproduire ce qu'on trouve dans le SI d'une PME marocaine (routing inter-VLAN, DHCP, DNS, Active Directory, firewall) sans toucher à du matériel physique ni passer par GNS3.

Tout tourne en Linux. Le routeur, le firewall, le contrôleur de domaine — tout est du Linux avec les bons outils dessus (FRRouting/ip_forward pour le routing, Samba4 pour l'AD, BIND9 pour le DNS).

## Pourquoi ce projet

Je voulais un projet réseau pour candidater à un stage/poste réseau junior, mais je ne voulais pas du classique "topologie Packet Tracer avec 3 routeurs Cisco". J'ai préféré simuler l'infra d'une vraie boîte avec des VLANs par département, une politique de sécurité réfléchie, et des services qu'on retrouve réellement en entreprise.

## Architecture

```
                         [Firewall]  ← passerelle par défaut pour tous les VLANs
                              |
                       [Core Router]  ← routing inter-VLAN
            /          |          |          \
      VLAN RH      VLAN Admin   VLAN IT    VLAN Serveurs
   192.168.10.0  192.168.20.0  192.168.30.0  192.168.40.0
                                              |
                                    DNS / DHCP / AD
```

Un réseau "management" séparé (192.168.99.0/24) relie les équipements d'infra entre eux.

## Services

| Service | Rôle | IP |
|---|---|---|
| core_router | Routing inter-VLAN, Linux + ip_forward | .1 sur chaque réseau |
| firewall | Politique de sécurité, iptables (FORWARD chain) | .2 sur chaque réseau |
| dhcp_server | Attribution IP automatique par VLAN | .10 |
| dns_server | Résolution dinoinsure.lan, BIND9, zone perso + SRV records | 192.168.40.20 |
| ad_server | Active Directory, Samba4, users/groupes en LDIF | 192.168.40.30 |
| pc_rh / pc_it / pc_admin | Clients Linux, IP dynamique via DHCP | dynamique |

## Politique de sécurité

```
RH      → peut joindre uniquement les serveurs
IT      → accès complet
Admin   → accès complet
Servers → accès complet
```

La passerelle des clients pointe vers le firewall (pas directement le routeur) — sinon le firewall ne voit jamais passer le trafic et ses règles ne servent à rien.

## Comment le lancer

```bash
git clone <repo>
cd dinoinsure-siege
docker compose up --build -d
```

Tester la résolution DNS depuis un client :

```bash
docker exec -it dinoinsure_pc_rh dig @192.168.40.20 ad.dinoinsure.lan
```

Tester la politique firewall :

```bash
# RH → IT, doit être bloqué
docker exec -it dinoinsure_pc_rh ping -c 3 192.168.30.50

# IT → RH, doit passer
docker exec -it dinoinsure_pc_it ping -c 3 192.168.10.50
```

## Ce qui fonctionne

- Routing inter-VLAN complet
- DHCP avec plages dédiées par VLAN et bon gateway
- DNS avec zone custom, enregistrements A et SRV (nécessaires pour AD)
- Firewall avec règles iptables testées (RH isolé du reste, IT/Admin/Servers en accès libre)
- Active Directory : domaine provisionné, utilisateurs et groupes importés en LDIF
- Jonction de machine au domaine avec `adcli` (compte machine créé côté AD)
- Authentification Kerberos fonctionnelle (`kinit` + ticket valide)

## Limite connue

Le login interactif via SSSD (pour qu'un utilisateur AD puisse se connecter en SSH directement avec ses identifiants) n'est pas stable dans ce setup. Le souci vient du démon dbus, absent par défaut dans un conteneur Docker (pas de systemd), ce qui perturbe le timing de connexion du backend SSSD à l'AD. La jonction au domaine et Kerberos fonctionnent (preuve que l'AD répond correctement), mais SSSD a besoin d'un environnement plus proche d'une vraie VM pour tourner proprement. À tester sur une vraie VM Linux plutôt qu'un conteneur.

## Stack

Docker, Docker Compose, Linux (routing natif + iptables), BIND9, isc-dhcp-server, Samba4, Kerberos, OpenSSH.

## Notes de debug

Quelques galères rencontrées en cours de route, pour mémoire :

- `.local` est réservé pour mDNS — BIND9 l'ignore silencieusement, d'où le passage à `.lan`
- Les conteneurs Samba ont besoin de `SYS_ADMIN` + AppArmor désactivé pour pouvoir poser les ACL sur sysvol
- `adcli` exige des SRV records DNS (`_ldap._tcp`, `_kerberos._tcp`) pour localiser le contrôleur de domaine — BIND9 ne les génère pas automatiquement, il faut les écrire à la main
- Le client Docker récupère une passerelle par défaut automatiquement — il faut la supprimer avant `dhclient` sinon elle entre en conflit avec celle reçue du DHCP
