# Programmes au démarrage : en ajouter ou en retirer un, sans se tromper

## À quoi ça sert ?
Certains programmes doivent se **lancer tout seuls** à l'ouverture de session : une supervision, un client de télémaintenance validé, un outil d'impression d'étiquettes. WerbOTHarden permet d'**ajouter** un programme à la liste de démarrage de la machine, ou d'**en retirer** une entrée, avec **simulation, sauvegarde et retour arrière**.

Cette liste est la clé de registre **Run de la machine** (`HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run`) : le programme se lance pour **tous les utilisateurs** qui ouvrent une session.

## Quand l'utiliser ? Quand l'éviter ?
- Utilisez-le pour un programme **connu, validé et rangé dans un dossier maîtrisé** (par exemple `C:\Outils\supervision.exe` ou `C:\Program Files\...`).
- **N'utilisez pas** pour un programme venu d'une clé USB ou d'un téléchargement non vérifié : un démarrage automatique est un mécanisme de **persistance**, celui que choisissent aussi les logiciels malveillants.
- Pour un lancement avant l'ouverture de session, ou sous un autre compte : ce n'est pas le bon outil (service ou tâche planifiée).

## Comment faire ?
**Interface graphique**
1. Menu de gauche → **Programmes au démarrage** → **Ajouter un programme au démarrage**.
2. Renseigner **PROGRAMME** (chemin complet, par exemple `C:\Outils\supervision.exe`), éventuellement **NOM_ENTREE** et **ARGUMENTS**.
3. Cliquer sur **ℹ Comprendre** pour voir exactement ce qui sera écrit.
4. Laisser **Simulation** cochée et cliquer sur **▶ Exécuter** : le rapport montre le **SHA-256**, la **signature** du programme et ce qui serait écrit.
5. Décocher la simulation, cliquer sur **▶ Exécuter** et confirmer (droits administrateur requis).

Pour retirer : **Retirer une entrée de démarrage**, renseigner **NOM_ENTREE** (nom exact, visible dans *Diagnostic système > Démarrage automatique*).

**Ligne de commande**
```powershell
# Simulation
.\WerbOTHarden.ps1 -Mode Net -NetTool bootadd -ExePath C:\Outils\supervision.exe -EntryName Supervision -Execute -WhatIf
# Application réelle (administrateur, confirmation demandée)
.\WerbOTHarden.ps1 -Mode Net -NetTool bootadd -ExePath C:\Outils\supervision.exe -EntryName Supervision -Execute
# Retrait
.\WerbOTHarden.ps1 -Mode Net -NetTool bootdel -EntryName Supervision -Execute
```

## Ce que l'outil vérifie avant d'écrire
| Contrôle | Pourquoi |
|---|---|
| Chemin **complet** sur un **disque local fixe** | pas de partage réseau, de clé USB ni de chemin relatif qui change de sens |
| Extension **.exe, .com, .bat ou .cmd**, fichier **existant** | pas de flux caché (`fichier:flux`), pas de chemin inventé |
| **Hors** dossiers temporaires, téléchargements et public | ce sont les dossiers où l'on glisse un programme piégé |
| Nom d'entrée et arguments **sans caractère spécial** | pas de guillemet ni de caractère de contrôle qui détourneraient la commande |
| **SHA-256** et **signature** affichés | pour comparer à l'empreinte fournie par l'éditeur, avant d'appliquer |

## Comment lire le résultat ?
| Vous voyez | Cela veut dire | Que faire |
|---|---|---|
| **Info BOOT-INFO** avec SHA-256 et signature | l'identité du programme | comparez l'empreinte à celle de l'éditeur ; « NotSigned » est fréquent en OT, ce n'est pas une preuve de danger mais une raison de vérifier |
| **Non conforme** | l'entrée n'existe pas encore (ou diffère) | simulation : normal ; relancez sans simulation pour l'ajouter |
| **Simulé** | ce qui serait fait | rien n'a été modifié |
| **Appliqué** | l'entrée est écrite | testez au prochain redémarrage ou à la prochaine ouverture de session |
| **Conforme** (retrait) | l'entrée n'existe déjà plus | rien à faire |

## Quel risque pour la production ?
- Le programme se lancera à **chaque ouverture de session de tous les utilisateurs** : vérifiez qu'il ne gêne ni la supervision ni le poste.
- **Retour arrière** : *Maintenance > Annuler la dernière session* restaure l'état d'avant ; ou *Retirer une entrée de démarrage*.
- Le programme lui-même n'est **jamais** copié, modifié ni supprimé par l'outil.
- Cette action ne concerne que la clé **Run de la machine** : elle ne touche ni les clés des utilisateurs, ni les tâches planifiées, ni les dossiers de démarrage.

## Pour aller plus loin
- Voir ce qui démarre déjà tout seul : guide **11** (*Diagnostic système*).
- Annulation et sauvegarde : guide **06** (*Adresse IP et rollback*).
- Durcissement par politiques : guide **10**.
