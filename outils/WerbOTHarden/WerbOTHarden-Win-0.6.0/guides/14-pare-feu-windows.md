# Pare-feu Windows : profils et règles, sans se couper l'accès

## À quoi ça sert ?
Le pare-feu de Windows filtre ce qui entre et sort de la machine. Il a **trois profils** (selon le réseau où se trouve la machine : **Domain**, **Private**, **Public**), chacun avec : activé ou non, **action entrante par défaut** et **action sortante par défaut** (bloquer ou autoriser ce qu'aucune règle ne couvre). Au-dessus des profils, des **règles** autorisent ou bloquent des flux précis (port, protocole, adresses).

Dans WerbOTHarden : famille **CONFIGURER** (◆ orange : modifie la machine) → section **Pare-feu Windows**. Pour **voir** l'état avant de modifier : famille **VOIR** → *Exposition réseau* (profils, règles entrantes qui autorisent).

## Quand l'utiliser ? Quand l'éviter ?
- Utilisez-le pour **fermer par défaut** (entrant = bloquer) et n'**ouvrir que les flux utiles** (supervision, ingénierie, sauvegarde) vers des adresses précises.
- **Ne bloquez pas l'entrant** sur une machine que vous administrez **à distance** avant d'avoir créé la règle qui autorise votre accès (RDP 3389, WinRM 5985, VNC…) : la session serait coupée. Gardez un **accès local** et testez d'abord sur une machine de test.
- Ne désactivez pas le pare-feu d'un profil pour « faire marcher » une application : créez la règle précise.

## Comment faire ?
**Interface graphique** : Menu de gauche → CONFIGURER → Pare-feu Windows → une action ; renseigner les champs ; **ℹ Comprendre** ; **Simulation** cochée ; **▶ Exécuter** ; puis décocher la simulation (administrateur requis).

| Action | À quoi ça sert | Champs |
|---|---|---|
| **Profil de pare-feu : configurer** | activer le profil, fixer entrant / sortant par défaut | PROFIL_PAREFEU (Domain, Private, Public, All), ETAT_PAREFEU (on / off), ENTRANT_DEFAUT, SORTANT_DEFAUT (allow / block) ; au moins une valeur |
| **Règle de pare-feu : ajouter** | ouvrir ou bloquer un flux précis | NOM_REGLE, SENS_REGLE (in / out), ACTION_REGLE (allow / block), PROTOCOLE_REGLE (tcp / udp / any), PORTS_REGLE, ADRESSES_DISTANTES, PROFIL_PAREFEU |
| **Règle de pare-feu : retirer** | retirer une règle créée par WerbOTHarden | NOM_REGLE |
| **Règle de pare-feu : activer / désactiver** | suspendre ou rétablir une règle existante | NOM_REGLE (nom exact), ACTIVER_REGLE (on / off) |

**Ligne de commande**
```powershell
# Profil Public : entrant bloqué (simulation)
.\WerbOTHarden.ps1 -Mode Net -NetTool fwset -FwProfile Public -FwState on -FwIn block -Execute -WhatIf
# Autoriser Modbus (tcp 502) depuis le réseau de supervision seulement
.\WerbOTHarden.ps1 -Mode Net -NetTool fwadd -RuleName Supervision -RuleDir in -RuleAction allow -RuleProto tcp -RulePorts 502 -RuleAddr 10.0.0.0/24 -Execute -WhatIf
# Retirer cette règle
.\WerbOTHarden.ps1 -Mode Net -NetTool fwdel -RuleName Supervision -Execute
# Désactiver une règle existante (nom exact)
.\WerbOTHarden.ps1 -Mode Net -NetTool fwstate -RuleName "Partage de fichiers et d'imprimantes (SMB-In)" -RuleEnable off -Execute
```

## Ce que l'outil refuse (garde-fous)
| Refus | Pourquoi |
|---|---|
| **Autoriser en entrée sans ports précis** | jamais « tous les ports » |
| **Autoriser en entrée sans adresses distantes précises**, ou avec « Any » | jamais « tout le monde » ; utilisez `10.0.0.0/24`, une plage, une adresse, ou `LocalSubnet` |
| Ports avec protocole `any`, port hors 1-65535, adresse mal formée, nom de règle avec caractères spéciaux | validation par liste blanche |
| **Retirer une règle qui n'a pas été créée par WerbOTHarden** | les règles de Windows et des autres produits restent intactes : pour elles, « activer / désactiver » |
| Créer une règle dont le nom existe déjà sans être de WerbOTHarden | pas d'écrasement |

## Comment lire le résultat ?
| Vous voyez | Cela veut dire | Que faire |
|---|---|---|
| **Info FW-INFO** | l'avertissement à lire avant d'appliquer, et l'état actuel des profils | lisez-le : risque de coupure de session |
| **Non conforme** | la valeur actuelle diffère de la cible | simulation : normal ; appliquez sans simulation |
| **Simulé** | ce qui serait fait | rien n'est modifié |
| **Appliqué** | c'est fait | testez l'accès avant de fermer votre session |
| **Conforme** | déjà dans l'état demandé (ou règle déjà absente) | rien à faire |
| **Ignoré** | règle introuvable | vérifiez le nom exact |

## Quel risque pour la production ?
**Élevé si mal préparé** : un entrant bloqué ou une règle désactivée peut couper la supervision, l'ingénierie ou votre propre session. C'est pour cela que tout est en **simulation par défaut**, **sauvegardé avant modification** et **réversible** : *Maintenance → Annuler la dernière session* remet les profils et les règles comme avant (une règle retirée est recréée, une règle ajoutée est supprimée, un état est restauré).

## Ce qui est faisable en plus (non implémenté, pour information)
| Besoin | Faisable ? | Remarque |
|---|---|---|
| Modifier les **ports, adresses ou profils** d'une règle existante | oui (COM) | non proposé : risque de dériver une règle de Windows ; créer une règle WerbOTHarden à la place |
| Activer ou désactiver un **groupe** de règles | oui | utile (ex. « Partage de fichiers »), à ajouter avec la même sauvegarde |
| Journaliser les paquets bloqués | oui (registre ou netsh) | à ajouter dans les politiques de durcissement (taille et chemin du journal) |
| **Exporter / importer** toute la stratégie du pare-feu | oui (netsh advfirewall export) | écrit un fichier : hors zéro trace par défaut, à faire sur demande explicite |
| Règles par **programme** ou par **service** | oui | à ajouter avec les mêmes contrôles que « Programmes au démarrage » |
| Règles **IPsec**, pare-feu de domaine par stratégie de groupe | hors périmètre | machines sans Active Directory |

## Pour aller plus loin
- Voir ce qui est exposé : guide **02** (*Diagnostic réseau*).
- Annulation et sauvegarde : guide **06** (*Adresse IP et rollback*).
- Tester qu'un flux passe ou est bloqué : guides **03** et **07**.
