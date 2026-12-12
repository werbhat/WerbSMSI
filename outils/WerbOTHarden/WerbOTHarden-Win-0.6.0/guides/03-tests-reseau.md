# Tests réseau : est-ce que je joins cet équipement ?

## À quoi ça sert ?
Vérifier qu'une cible (automate, serveur NTP, WSUS, passerelle) est joignable, et par quel chemin. Contrairement au diagnostic, **ces tests envoient des paquets** à la cible. Ils ne partent donc **qu'au clic sur ▶ Exécuter**, et il n'y a **aucune cible par défaut** : vous devez saisir la vôtre.

## Quand l'utiliser ? Quand l'éviter ?
- Utilisez-les pour confirmer une connectivité attendue, ou valider un câblage/pare-feu après modification.
- Évitez-les sur un réseau de production sensible sans accord de l'exploitant : certains équipements anciens réagissent mal à un trafic inattendu, et un test peut être consigné comme une alerte par une sonde de sécurité.
- Ne testez jamais d'équipements qui ne vous appartiennent pas.

## Les outils
| Outil | Ce qu'il fait | Champs |
|---|---|---|
| Ping | Envoie des requêtes ICMP (1 à 10) | CIBLE, NB_PINGS |
| Test de port TCP | Tente d'ouvrir une connexion (3 s max) | CIBLE, PORT |
| Traceroute | Liste les routeurs traversés (1 à 2 min) | CIBLE |
| Résolution DNS | Demande un nom à un serveur DNS précis | CIBLE, SERVEUR_DNS |

## Comment faire ?
```powershell
.\WerbOTHarden.ps1 -Mode Net -NetTool ping    -Target 10.0.0.5 -PingCount 4
.\WerbOTHarden.ps1 -Mode Net -NetTool port    -Target 10.0.0.5 -Port 502
.\WerbOTHarden.ps1 -Mode Net -NetTool resolve -Target plc01.usine.local -NameServer 10.0.0.2
```
Les valeurs sont **vérifiées** (liste blanche) : un nom comme `a; calc` est refusé.

## Comment lire le résultat ?
| Vous voyez | Cela veut dire |
|---|---|
| Ping : *reçus 4/4* | La cible répond (le pare-feu autorise l'ICMP) |
| Ping : *aucune réponse* | Éteinte, hors réseau, **ou** ICMP bloqué : tester un port avant de conclure |
| Port **OUVERT** | Un service écoute et accepte la connexion |
| Port **FERMÉ** | La machine répond mais aucun service n'écoute (ou refus) |
| Port **FILTRÉ** | Pas de réponse : un pare-feu jette les paquets, ou la machine est injoignable |
| Traceroute : lignes `*` | Un routeur ne répond pas au test : normal, regarder les sauts suivants |
| Résolution : *échec* | Mauvais serveur DNS, nom absent, ou DNS injoignable |

## Risque pour la production
Faible (quelques paquets), mais non nul sur des équipements anciens. Test de port = une connexion TCP ouverte puis fermée.

## Pour aller plus loin
[04 Protocoles industriels](04-protocoles-industriels.md) · [05 Protocoles IT](05-protocoles-it.md)
