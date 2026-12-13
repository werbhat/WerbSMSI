# Historique des versions : WerbADHarden

> Développé par @WerbHat

## 0.1.0 (2026-12-13)

Première version. **Validée sur données simulées (36 auto-tests), pas encore sur un domaine réel** : un essai sur un domaine de test est nécessaire avant la production.

### Audit de l'annuaire (lecture seule)
- **31 indicateurs** `ADH-<DOMAINE>-<NNN>` : comptes (9), privilèges (5), domaine et forêt (12), GPO (5). Seuils réglables (jours d'inactivité, expiration, âge du mot de passe krbtgt, longueur minimale, nombre de Domain Admins, niveau fonctionnel minimal). Une source illisible est signalée « Erreur » sans interrompre le reste.
- Couche d'accès isolée (`Adapter.ps1`) : seule à appeler les modules `ActiveDirectory` et `GroupPolicy` ; groupes sensibles retrouvés par **RID / SID** (indépendant de la langue).

### Outils d'administration
- **Voir** : comptes inactifs, verrouillés, qui expirent, sans expiration de mot de passe, privilégiés ; **source des verrouillages** (événement 4740 du PDC) ; santé du domaine ; inventaire des GPO.
- **Agir** : déverrouiller, désactiver, réactiver, fixer l'expiration, **désactiver les comptes inactifs** (30 jours au minimum, 25 par défaut, 200 au plus). Protégés jamais modifiés : krbtgt, Administrateur intégré, compte courant, comptes à privilèges, exclusions. Simulation par défaut, sauvegarde, journal, rollback (sauf déverrouillage).
- Chaque outil affiche sa **commande PowerShell équivalente**.

### Catalogue de GPO
- 7 GPO, 25 réglages de registre de l'ordinateur, issus de la bibliothèque de WerbOTHarden (impacts OT, profils safe / standard / strict). Déploiement **non lié** ou lien **désactivé**, **jamais d'écrasement**, contrôle après création, rollback limité aux GPO portant le marqueur « WerbADHarden ». Manifeste d'empreintes SHA-256, schéma strict, réglages « tattoo » signalés.

### Sauvegarde des GPO (index pour WerbExploitAD)
- Outil `gpobackup` : `Backup-GPO` dans un **jeu daté** (jamais d'écrasement), **rapport XML** par GPO, **empreinte SHA-256** de chaque sauvegarde et **index JSON** (contrat `werbadharden_sauvegardes` v1) avec les **réglages normalisés** (portée, extension, nom, valeur résumée). Valeurs de type mot de passe **masquées**, alertes `cpassword` / `secret` / `scripts` / `unc`.
- **Deux dossiers distincts** : `-BackupPath` (sauvegardes brutes et rapports : sensibles, partage réservé aux administrateurs) et `-IndexPath` (index, par exemple un sous-dossier de l'espace SMSI aux droits réservés aux administrateurs). L'outil ne connaît pas WerbSMSI. Écrit des fichiers seulement (`-Execute` requis, simulation avec `-WhatIf`), jamais dans l'annuaire ; restauration à la main avec `Restore-GPO` (guide 06).

### Rapports et contrat
- Rapport HTML / JSON / CSV **sur demande**, jamais d'écrasement (confidentiel : noms de comptes). **Contrat `werbadharden_rapport` v1** pour WerbExploitAD : aucun nom de compte, d'ordinateur ni de contrôleur.

### Lanceur et signature
- **Livrable signé** avec le certificat @WerbHat (même certificat que WerbOTHarden) : script et lanceur en Authenticode SHA-256, manifeste du catalogue de GPO en signature CMS détachée (`manifest.json.p7s`). Empreinte du certificat **épinglée dans le script** au build : le catalogue est « signé, de confiance » seulement si son signataire est épinglé ; **un catalogue dont la signature est invalide est refusé** (aucun déploiement, même en simulation).
- **Lanceur** `Lancer-WerbADHarden.cmd` / `.ps1` : contrôle de la signature (modifié après signature = refusé, non signé = confirmation), `ExecutionPolicy Bypass` limité au processus, aucune modification de la machine ; élévation UAC seulement avec `-Admin`.
- Build : `tools\Build-Windows.ps1 -SignPfx <fichier.pfx>` (mot de passe demandé, jamais conservé) ou `-SignThumbprint`.

### Interface et documentation
- Interface graphique : menu par intention **en couleurs** (familles VOIR, AGIR, GPO, OUTILS ; chaque action selon sa nature : ◇ lecture seule, ◆ modifie l'annuaire, ◈ écrit des fichiers), paramètres, simulation cochée par défaut. **ℹ Comprendre** et **? Guide** ouvrent des **popups non bloquantes en couleurs** (comme WerbOTHarden) : commande équivalente en cyan, garde-fous en orange, guide de la section sélectionnée ; une seule fenêtre de chaque, réutilisée. `-Explain` en ligne de commande affiche les mêmes couleurs. 6 guides dont un **carnet de commandes AD** et les sauvegardes de GPO.

### Limites connues
- Non testé sur un domaine réel (en particulier `Backup-GPO` et le format réel de `Get-GPOReport`, dont le résumé des réglages est volontairement générique). Pas de suppression ni de rétention automatique des sauvegardes ; restauration manuelle. GPO : registre de l'ordinateur seulement, pas de modèle de sécurité, pas de mise à jour d'une GPO existante. Aucune référence normative rattachée aux indicateurs (à venir depuis WerbReferentiels).
