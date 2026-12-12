# Protocoles industriels : cet automate parle-t-il vraiment son protocole ?

## À quoi ça sert ?
Un port ouvert ne prouve pas qu'on parle au bon équipement. Ces tests envoient **une seule requête de lecture** au protocole industriel et vérifient que la réponse est valide. Résultat : « oui, c'est bien un équipement Modbus / S7 / EtherNet/IP / OPC UA / IEC 104 », et souvent son identité (fabricant, produit, révision).

## Garantie fondamentale : lecture seule
WerbOTHarden n'implémente **aucune commande d'écriture** (ni écriture de registres, ni démarrage/arrêt d'automate, ni changement de paramètre). Les trames émises sont des requêtes d'identification ou de connexion :

| Outil | Port par défaut | Ce qui est envoyé | Effet sur l'équipement |
|---|---|---|---|
| Modbus/TCP : identification | 502 | Fonction 0x2B/0x0E (Read Device Identification) | Lecture seule |
| Siemens S7 : connexion ISO-TSAP | 102 | Demande de connexion COTP, **sans** ouverture de communication S7 | Aucune lecture de données |
| EtherNet/IP : List Identity | 44818 | Commande d'encapsulation « List Identity » | Lecture seule |
| OPC UA : Hello | 4840 | Message Hello (HEL), attente de l'Acknowledge | Aucune session ouverte |
| IEC 104 : TESTFR | 2404 | Trame de test de liaison TESTFR | Aucun démarrage de transfert (pas de STARTDT) |

## Quand l'utiliser ? Quand l'éviter ?
- Utilisez-les pour valider un câblage, un adressage, ou inventorier ce qui répond sur un segment que vous connaissez.
- **Évitez-les en production sans accord de l'exploitant** et sur des équipements très anciens ou fragiles : certains automates ont des piles TCP limitées (nombre de connexions simultanées). Une connexion de plus peut en chasser une utile.
- Ne les lancez jamais « pour voir » sur un réseau qui n'est pas le vôtre.

## Comment faire ?
**Interface** : menu *Réseau : protocoles industriels* → protocole → renseigner CIBLE (et PORT si non standard) → ▶ Exécuter.
```powershell
.\WerbOTHarden.ps1 -Mode Net -NetTool modbus -Target 10.0.0.5
.\WerbOTHarden.ps1 -Mode Net -NetTool s7     -Target 10.0.0.6
.\WerbOTHarden.ps1 -Mode Net -NetTool enip   -Target 10.0.0.7
.\WerbOTHarden.ps1 -Mode Net -NetTool opcua  -Target 10.0.0.8 -Port 4841
```

## Comment lire le résultat ?
| Vous voyez | Cela veut dire | Que faire |
|---|---|---|
| **… DÉTECTÉ** + identité | Le protocole est actif et l'équipement répond correctement | Comparer avec l'inventaire attendu |
| **MODBUS DÉTECTÉ (identification non supportée)** | C'est du Modbus, mais l'équipement ne publie pas son identité : fréquent | Normal, rien à faire |
| **réponse NON reconnue** | Quelque chose écoute, mais ce n'est pas ce protocole (autre service, mauvais port, passerelle) | Vérifier port et équipement |
| **connecté, aucune réponse** | Le port accepte la connexion mais ne répond pas à cette requête | Autre protocole sur ce port ? |
| **Erreur : connexion refusée** | Aucun service sur ce port | Vérifier adresse/port |
| **Erreur : délai dépassé** | Pare-feu ou équipement injoignable | Faire d'abord un [ping et un test de port](03-tests-reseau.md) |

## Risque pour la production
Faible mais réel sur matériel ancien : une connexion TCP courte par test. Faites-le en fenêtre de maintenance ou avec l'exploitant présent. Aucune modification d'état de l'équipement n'est possible avec ces outils.

## Pour aller plus loin
[03 Tests réseau](03-tests-reseau.md) · [05 Protocoles IT](05-protocoles-it.md)
