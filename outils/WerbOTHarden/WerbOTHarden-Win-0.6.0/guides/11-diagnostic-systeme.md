# Diagnostic système et mises à jour : voir l'état, choisir le mode

## À quoi ça sert ?
Avant de changer la façon dont une machine se met à jour, ou pour savoir **ce qui s'y lance tout seul**, il faut **voir**. Ces outils sont en **lecture seule** : rien n'est modifié, aucun paquet n'est envoyé sur le réseau, aucun fichier n'est écrit.

## Le bouton « ℹ Comprendre » (partout dans l'interface)
Sélectionnez n'importe quelle action du menu, puis cliquez sur **ℹ Comprendre** : l'outil **explique ce qu'il va faire, sans l'exécuter**.
L'explication s'ouvre dans une **fenêtre à part** (le panneau noir principal n'est pas touché). Cette fenêtre **reste ouverte** : cliquez sur une autre action puis de nouveau sur *Comprendre*, elle se met à jour. Le bouton **Copier le texte** place l'explication dans le presse-papiers ; **Échap** ou **Fermer** la masque.
- **La nature** de l'action : lecture seule, émission de trafic réseau, ou modification de la machine.
- **Les commandes réellement utilisées**, et leur **équivalent à taper soi-même** dans PowerShell (pour apprendre).
- Pour les protocoles industriels : la **trame exacte envoyée**, en hexadécimal, avec la signification de chaque octet.
- Pour les actions de configuration (DNS, NTP, Windows Update, durcissement) : la **liste de ce qui serait modifié**, avec la valeur actuelle et la commande équivalente.

**Les couleurs** (fenêtre et console) aident à lire :

| Couleur | Signification |
|---|---|
| **Cyan** | une **commande** (celle que l'outil utilise, ou son équivalent à taper soi-même) |
| **Gris** | un **commentaire** qui suit la commande (`# ...`) |
| **Jaune** | des **octets** (la trame envoyée à l'équipement et leur signification) |
| **Blanc gras** | les titres des blocs (Nature, Ce que fait l'outil, Trame, Commande équivalente) |
| **Vert vif** | élément **déjà conforme** |
| **Orange** | à noter : avertissement, ou élément **à corriger** (valeur actuelle différente de la cible) |
| Vert | le texte courant |

En ligne de commande : ajouter `-Explain` (`.\WerbOTHarden.ps1 -Mode Net -NetTool modbus -Target 10.0.0.5 -Explain`).

## Mises à jour : état détaillé (menu *Mises à jour Windows*)
Répond à « comment cette machine reçoit-elle ses mises à jour ? » :
| Ce que vous voyez | Signification |
|---|---|
| Services `wuauserv`, `UsoSvc`, `BITS`, `DoSvc` | Les services qui téléchargent et installent : état (démarré ou arrêté) et démarrage (automatique, manuel, désactivé) |
| Mode de mise à jour détecté | Résumé : *Unmanaged* (défaut Windows), *Manual*, *Notify*, *Server* (WSUS) ou *Blocked* |
| Stratégies `WindowsUpdate` et `AU` | Toutes les valeurs imposées par une stratégie locale ou de domaine |
| Source de mise à jour | WSUS (serveur interne) ou Microsoft Update (Internet) ; options de report |
| Services enregistrés | Les sources déclarées auprès de Windows Update. **Non interrogés si `wuauserv` est arrêté** : les interroger le démarrerait, ce qu'un outil en lecture seule ne doit pas faire |
| Tâches `UpdateOrchestrator` | Les tâches planifiées qui déclenchent les mises à jour (droits administrateur nécessaires pour les lister) |
| Derniers correctifs | Les 10 derniers correctifs installés, avec leur date |

## Les modes de mise à jour : lequel choisir ?
| Mode | Ce que fait Windows | Quand l'utiliser |
|---|---|---|
| **Unmanaged** | Comportement par défaut : mises à jour automatiques possibles | Poste non maîtrisé (déconseillé en OT) |
| **Manual** | Plus de mise à jour automatique (NoAutoUpdate = 1) ; l'opérateur la lance à la main | Machine où rien ne doit changer sans décision |
| **Notify** | Mises à jour **notifiées** : Windows prévient, **l'opérateur valide** le téléchargement et l'installation (AUOptions = 2) ; pas de redémarrage automatique | Machine où l'opérateur veut être **prévenu** et garder la main |
| **Server** | Les mises à jour viennent d'un **serveur WSUS** interne | Parc avec un WSUS |
| **Blocked** | Windows Update interdit, service désactivé | Machine figée (impact élevé : plus aucun correctif) |

Dans les modes *Manual*, *Notify* et *Server*, les services `wuauserv` et `UsoSvc` passent en **démarrage manuel** : l'opérateur peut lancer la recherche, rien ne démarre seul. Après modification, `wuauserv` est **redémarré s'il tourne** pour prendre en compte la configuration immédiatement, **sauf si une installation est en cours** (jamais de redémarrage pendant une installation). Pas de `gpupdate` : la stratégie est **locale**, écrite directement ; `gpupdate` ne concerne que les stratégies de domaine.

Comme toute modification : **simulation d'abord**, sauvegarde automatique, **« Annuler la dernière session »** pour revenir en arrière.

## Démarrage automatique (menu *Diagnostic système*)
Répond à « qu'est-ce qui se lance tout seul sur cette machine ? », une des premières questions d'un audit.
| Source | Ce que l'outil liste |
|---|---|
| **Tâches planifiées** | Celles qui ne sont pas désactivées et qui se déclenchent **au démarrage** ou **à l'ouverture de session** : programme exécuté, compte utilisé |
| **Clés Run / RunOnce** | Les programmes lancés à l'ouverture de session (machine, 32 bits, utilisateur courant) |
| **Dossiers de démarrage** | Raccourcis ou programmes placés dans « Tous les utilisateurs » et « Utilisateur courant » |

Les tâches **hors `\Microsoft\`** sont affichées **en premier** et signalées « à examiner ».

**Comment lire :** pour un élément hors Microsoft, demandez-vous : *quel éditeur ? ce programme est-il attendu sur cette machine ? où est-il stocké ?* Un programme lancé depuis un dossier utilisateur ou temporaire, ou sous un compte à privilèges, mérite une question à l'exploitant.

## En ligne de commande
```powershell
.\WerbOTHarden.ps1 -Mode Sys -SysTool list            # catalogue
.\WerbOTHarden.ps1 -Mode Sys -SysTool update          # mises à jour : état détaillé
.\WerbOTHarden.ps1 -Mode Sys -SysTool startup         # démarrage automatique
.\WerbOTHarden.ps1 -Mode Sys -SysTool startup -Explain
.\WerbOTHarden.ps1 -Mode Apply -UpdateMode Notify -WhatIf     # simulation du mode Notify
```

## Risque pour la production
Les diagnostics : aucun (lecture seule). Le changement de mode de mise à jour : faible à moyen selon le mode ; *Blocked* est le plus engageant.

## Pour aller plus loin
[01 Premiers pas](01-premiers-pas.md) · [10 Politiques de durcissement](10-politiques-de-durcissement.md)
