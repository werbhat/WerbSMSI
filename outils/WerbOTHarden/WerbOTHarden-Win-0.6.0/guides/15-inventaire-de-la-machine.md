# Inventaire de la machine : un relevé complet, sans rien modifier

## À quoi ça sert ?
Pour gérer un parc OT, il faut savoir **ce qu'il y a** sur chaque machine : système, matériel, réseau, applications installées, comptes, correctifs, certificats, réglages de sécurité. L'**inventaire** relève tout cela en une fois, en **lecture seule**, et peut l'enregistrer dans un fichier **JSON** que **WerbExploitation** sait importer (page *Inventaires de machines*).

## Quand l'utiliser ? Quand l'éviter ?
- Utilisez-le **à l'installation** d'une machine, **avant et après** une intervention, ou à chaque **campagne** de mise à jour.
- Lancez-le en **administrateur** pour un relevé complet : sans ces droits, certaines rubriques (BitLocker, tâches, correctifs…) sont marquées « non lues » et le relevé continue.
- Ne le laissez pas traîner sur une clé USB : un inventaire décrit le poste (adresses, comptes, applications). Rangez-le dans le dossier protégé du site.

## Ce que le fichier contient, et ce qu'il ne contient jamais
| Contient | Ne contient jamais |
|---|---|
| nom de machine, domaine, fabricant, modèle, n° de série | **clé de licence Windows** (seuls le canal, l'état et les 5 derniers caractères sont gardés) |
| système, version, build, architecture, date d'installation | **nom de l'utilisateur** qui a lancé le relevé |
| matériel : processeur, mémoire, disques, BIOS | mots de passe, condensats, clés privées |
| cartes réseau (IPv4, masque, passerelle, DNS, DHCP), routes, ports en écoute | |
| applications installées (nom, version, éditeur, emplacement, portée) | |
| comptes locaux (actif, mot de passe requis, expiration), administrateurs | |
| correctifs, heure (client NTP), certificats de la machine | |
| points de durcissement : pare-feu, antivirus, BitLocker, SMBv1, RDP, UAC, exécution automatique, partages, tâches | |

> **Différence avec le script de WerbExploitation** (`Get-AppInventory.ps1`) : celui-ci relève par défaut la **clé de licence complète** (pour réinstaller le poste). WerbOTHarden ne le fait **jamais** : un outil de durcissement ne manipule pas de secret. Le format du fichier est le même (`schemaVersion` 1.1) : l'import de WerbExploitation fonctionne, sans clé de licence.

## Comment faire ?
**Interface graphique**
1. Menu de gauche → **VOIR** → **Inventaire de la machine** → **Inventaire de la machine (JSON)**.
2. **▶ Exécuter** : la synthèse s'affiche (aucune simulation nécessaire).
3. **Enregistrer le rapport…** → choisir le type **Inventaire machine pour WerbExploitation (\*.json)** → nom proposé `<MACHINE>_<date>.json`. **Rien n'est écrit avant ce clic.**

**Ligne de commande**
```powershell
# Synthèse à l'écran seulement (aucun fichier)
.\WerbOTHarden.ps1 -Mode Sys -SysTool inventory
# Relevé enregistré dans un dossier (nom <MACHINE>_<date>.json) ou dans un fichier .json
.\WerbOTHarden.ps1 -Mode Sys -SysTool inventory -InventoryPath E:\inventaire
# Options : applications du Microsoft Store, sans réseau / comptes / durcissement
.\WerbOTHarden.ps1 -Mode Sys -SysTool inventory -InventoryPath E:\inventaire -InventoryAppx -InventoryNoNetwork
```

## Importer dans WerbExploitation
*Maintien en sécurité › Inventaires de machines* → **Importer** le fichier `.json`. Si le nom de machine ne correspond à aucun TAG de WerbMap, WerbExploitation propose de **choisir la machine** du site.

## Comment lire le résultat ?
| Vous voyez | Cela veut dire | Que faire |
|---|---|---|
| **Rubrique non lue : …** | droits insuffisants, ou rubrique absente de cette version de Windows | relancer en administrateur si la rubrique compte |
| **Points de durcissement relevés** avec « ACTIVÉ » (SMBv1) ou « NON » (NLA, UAC) | réglage à examiner | voir la famille **DURCIR** et les guides 10 et 13 |
| **Applications installées : N** | nombre d'applications relevées (120 premières affichées, toutes dans le fichier) | importer dans WerbExploitation pour le suivi des versions |

## Quel risque pour la production ?
Aucun : lecture seule (registre, WMI, quelques requêtes locales). Le relevé prend quelques secondes ; le nombre d'applications et de ports est plafonné à l'affichage. `Win32_Product` n'est volontairement **pas** utilisé : il est lent et déclenche des réparations de paquets MSI.

## Pour aller plus loin
- Comptes, antivirus, BitLocker, certificats : guide **13**.
- Pare-feu : guide **14**. Démarrage automatique : guides **11** et **12**.
