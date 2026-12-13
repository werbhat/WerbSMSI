# Historique des versions : WerbOTHarden

> Développé par @WerbHat

## Non publié

## 0.8.1 (2026-12-13)

Résumé : rapports avec preuves (nom horodaté, empreintes, boutons d'enregistrement), contrôle des traces, lanceur administrateur. Détail ci-dessous.

### Rapports : preuves, nom horodaté, zéro trace (guide 20)
- **`-ReportPath <dossier>`** écrit `<MACHINE>_<mode>_<aaaammjj-hhmmss>.html/.json/.csv` (ou `<base>_<horodatage>` si une base est donnée) ; un rapport n'en écrase **jamais** un autre (suffixe `-2`, `-3`). Interface : nom proposé daté à la seconde.
- **Empreintes** : `<nom>.sha256` (SHA-256 des trois fichiers, format `sha256sum`) ; vérification par `-Mode Sig -SigTool verify -SignPath <fichier.sha256>` (identique / ALTÉRÉ / absent). Le JSON contient un bloc **`preuve`** : outil et version, signature du script et de la bibliothèque (empreinte du manifeste), date UTC, mode, simulation, administrateur.
- **Traces** : *Maintenance › Vérifier les traces laissées* et `-Mode Traces` (lecture seule : dossier temporaire de la session, restes d'anciennes sessions `%TEMP%\oth_*`, journaux/états/rapports du dossier de données) ; *Effacer les traces locales* supprime aussi les anciens dossiers temporaires (de plus de 15 minutes, hors session). La console confirme « Zéro trace : dossier temporaire jamais créé ».
- **Rapport HTML** : boutons **💾 Enregistrer une copie (HTML)** et **💾 Enregistrer les données (JSON)** (noms horodatés, SHA-256 de la copie affiché ; copie sans bandeau ; masqués à l'impression ; thème clair et sombre) ; données du rapport incorporées en JSON (`<` et `&` échappés), lues par `JSON.parse` seulement ; écrit dans le dossier de téléchargements du navigateur, donc hors zéro trace (à la demande de l'utilisateur).
- **Lanceur** `Lancer-WerbOTHarden.cmd` / `.ps1` (dans le paquet, `.ps1` signé) : administrateur (UAC) et `ExecutionPolicy Bypass` **limité au processus**, refus d'un script modifié après sa signature, confirmation s'il n'est pas signé, `-SansAdmin`, jamais de `Set-ExecutionPolicy`. 78 auto-tests.

## 0.8.0 (2026-12-12)

Résumé : plan de durcissement chargé depuis WerbSMSI, choix politique par politique, repères machine, explorateur de fichiers. Détail ci-dessous.

### Politiques de durcissement : choisir politique par politique (guide 10)
- **Avant** : l'action appliquait toujours *tout* le profil choisi. **Maintenant** : bouton **☑ Choisir les politiques...** dans la fenêtre principale (actions *Politiques de durcissement* et *Audit complet*). Dialogue à cases à cocher avec, pour **cette machine**, gravité, **impact OT**, redémarrage, profils et **état actuel** (conforme / écart / non applicable) ; départ par profil (safe, standard, strict), « Cocher les écarts » ou « Tout cocher », puis ajustement. La sélection **remplace** le profil pour la session (rien n'est écrit). Une ligne « **Portée** » indique en clair ce qui sera traité.
- CLI : `-PolicyList` (catalogue + état sur la machine, lecture seule) et `-PolicyIds WIN-USB-001,WIN-NET-010` (Audit / Apply, simulation comprise). Politique choisie hors périmètre de la machine : « non applicable » ; identifiant inconnu : erreur signalée ; plan et sélection : incompatibles ; rapport de conformité : profil « personnalisé ». 75 auto-tests (dont le dialogue réel).

### Repères machine (famille CONFIGURER, guide 19)
- Nouvelle section **« Repères machine »** : **déployer** (`-NetTool repadd -RepImage <fichier> -RepEvery <min>`) / **retirer** (`repdel`). Remplace le fond d'écran de **tous les utilisateurs** par l'image d'entreprise déposée dans le dossier **`reperes`** voisin du script, avec quatre repères et rien d'autre : **nom de la machine, utilisateur connecté, espace libre du disque système, date et heure du dernier démarrage** (ni IP, ni domaine, ni version).
- Déploiement unique en administrateur : dossier `C:\ProgramData\WerbOTHarden\Reperes` (image, configuration, script de rendu ; **Utilisateurs en lecture seule**) et tâche planifiée `\WerbOTHarden\WerbOTHarden-Reperes` exécutée **dans la session de chaque utilisateur** (groupe Utilisateurs, droits limités, cachée) : **à l'ouverture de session puis toutes les 60 minutes** (15 à 1440). **Jamais à la demande.** Rendu écrit dans le profil de l'utilisateur ; aucune connexion réseau, aucun composant tiers (PowerShell et System.Drawing seulement, pas de BGInfo).
- **Explorateur de fichiers** dans la grille : double-clic sur une cellule qui demande un fichier (PROGRAMME, LIAISONS, IMAGE_FOND) ou bouton **📂 Parcourir...**. **IMAGE_FOND vide = l'image déjà déployée est conservée** ; un chemin complet (disque local) est accepté en plus du nom d'un fichier du dossier `reperes`.
- Moteur : nouveau type d'élément `reperes` (COM `Schedule.Service`, Windows 7 / Server 2008 R2 et suivants) avec audit (image, fréquence, **script altéré**), simulation, sauvegarde de l'installation précédente et **rollback** ; avertissement si une stratégie impose déjà un fond d'écran. Le paquet contient un dossier `reperes` vide avec sa notice. 74 auto-tests (dont XML de tâche validé par le planificateur, droits du dossier, rendu réel d'un aperçu).

### Plan de durcissement (contrat `werbotharden_plan` v1, émis par WerbExploitation 1.57.0)
- **Charger un plan** : ⚙ Paramètres › Bibliothèque de politiques › *Charger un plan…* (session seulement, rien d'écrit) ou `-PlanPath <fichier.json> -PlanTarget <type>` en ligne de commande. Le plan **sélectionne** des politiques de la bibliothèque pour un type de machine (poste, serveur, station-controle, poste-ingenierie, automate-pc) et un profil ; il ne contient que des identifiants et des exclusions justifiées, jamais de commande ni de valeur.
- Validation stricte (champs inconnus, identifiants, types, profils, motif de 500 caractères, 256 Ko au plus, version du contrat). **Exclusions justifiées** : « exclu (justifié) » avec motif, échéance et référence de dérogation, ni évaluées ni appliquées ; exclusion échue : la politique s'applique. **Identifiant inconnu de la bibliothèque : signalé** (erreur), jamais ignoré en silence. Plan toujours affiché « NON SIGNÉ ». Sans plan, comportement inchangé. Guide 18 ; 73 auto-tests (nouveau fichier `Plan.ps1`).

## 0.7.0 (2026-12-12)

Résumé : certificats auto-signés à usage libre et autorité locale, durée de vie réglable du certificat de signature, garde-fou des tests actifs, rapport de conformité pour WerbSMSI. Détail ci-dessous.

### Rapport de conformité (contrat v1 vers WerbSMSI)
- Nouvel export **Rapport de conformité pour WerbSMSI (*.json)** (GUI : Enregistrer le rapport ; CLI : `-ContractPath <dossier|fichier.json>` avec `-Mode Audit|Apply`) conforme au schéma `werbotharden_rapport` v1 : version de l'outil et signature, bibliothèque (noms, version, empreinte du manifeste, état de signature), profil, mode, date UTC, machine, et par politique : statut normalisé, gravité, impact OT, redémarrage, références. **Sans** utilisateur, session, adresse IP ni valeur courante ; DNS/NTP/Windows Update non exportés ; simulation refusée ; aucun écrasement. Guide 17. 72 auto-tests

### Autorité locale : émission de certificats
- Onglet « Certificats auto-signés » : champ facultatif « signer avec votre autorité locale » ; `-SigTool issuecert -CaPfx <ac.pfx>`. Nouvelle paire de clés + certificat final (serveur/client TLS, code, courriel) signé par l'autorité (RSA ou ECDSA, indépendamment du type de la clé de l'autorité), SKI/AKI, série aléatoire 128 bits, validité bornée par celle de l'autorité, refus d'une autorité sans clé / expirée / non-CA / pour signer une autre autorité ; sortie `.pfx`, `.cer`, `.pem` et `-chaine.pem`. Guide 16. 71 auto-tests

### Garde-fou des tests actifs
- Les tests actifs (ping, port, traceroute, protocoles industriels et IT, liaisons) **refusent par défaut toute cible hors plages privées** (IPv4 privées, boucle locale, lien local, IPv6 ULA) ; les noms sont résolus avant le test. Autorisation explicite pour une cible publique : case dans ⚙ Paramètres (confirmation) ou `-AllowExternal` (saisie de `OUI`). SECURITE.md : menace T8 et exigence 6 bis ; guide 03. 70 auto-tests

### Certificats auto-signés (⚙ Paramètres)
- Nouvel onglet **Certificats auto-signés** : usage (serveur TLS, client TLS, signature de code, courriel, autorité locale), algorithme (RSA 2048/3072/4096, ECDSA P-256/P-384/P-521), hachage (SHA-256/384/512), mode RSA (PKCS#1 ou PSS), validité, nom, organisation, pays, noms DNS/IP. Sortie : `.pfx` protégé + `.cer` + `.pem` publics ; aucun magasin Windows touché ; simulation par défaut ; refus d'écraser ; SHA-1/MD5 refusés ; PSS refusé pour la signature de code
- CLI : `-Mode Sig -SigTool gencert` (+ `-CertPurpose -CertAlgo -CertHash -CertPadding -CertDays -CertOrg -CertCountry -CertSan`). Guide 16 ; guide 09 enrichi (fichier ou dossier ? que saisir ?) ; les boutons « ? Guide » s'ouvrent en popup. 69 auto-tests

## 0.6.0 (2026-12-12)

### Inventaire de la machine (famille VOIR)
- Nouveau diagnostic **« Inventaire de la machine (JSON) »** : relevé complet en lecture seule — machine, système, matériel, cartes réseau, routes et ports en écoute, applications installées (registre Uninstall, Appx en option), comptes locaux et administrateurs, correctifs, heure, certificats, points de durcissement — au format **schemaVersion 1.1** lu par l'import « Inventaires de machines » de WerbExploitation (équivalent natif de son script `Get-AppInventory.ps1`, **vérifié par un import réel** dans WerbExploitation).
- Règles de WerbOTHarden : **aucune clé de licence** (seuls canal, état, 5 derniers caractères), **aucun nom d'utilisateur**, rien d'écrit avant l'enregistrement (« Enregistrer le rapport… » en JSON UTF-8 sans BOM, ou `-InventoryPath`), chaque rubrique lue indépendamment (rubrique illisible : notée dans `collectionErrors`).
- CLI : `-Mode Sys -SysTool inventory [-InventoryPath <dossier|fichier.json>] [-InventoryAppx] [-InventoryNoNetwork] [-InventoryNoAccounts] [-InventoryNoHardening]`. Guide 15, ℹ Comprendre, auto-test.

## 0.5.0 (2026-12-12)

### Pare-feu Windows (famille CONFIGURER)
- Nouvelle section **« Pare-feu Windows »** : **Profil de pare-feu : configurer** (Domain / Private / Public / All : activation, action entrante et sortante par défaut), **Règle de pare-feu : ajouter** (entrante ou sortante, autorise ou bloque, tcp / udp / any, ports, adresses distantes), **retirer** (uniquement les règles créées par WerbOTHarden, groupe « WerbOTHarden ») et **activer / désactiver** (n'importe quelle règle, par son nom exact).
- Moteur : objet COM `HNetCfg.FwPolicy2` (Windows 7 / Server 2008 R2 et suivants), indépendant de la langue ; deux nouveaux types d'éléments (`fwprofile`, `fwrule`) avec audit, simulation, sauvegarde avant modification et **rollback** (profil restauré, règle ajoutée retirée, règle retirée recréée, état rétabli).
- Garde-fous : autoriser en entrée exige des **ports** et des **adresses distantes** précis (jamais « Any ») ; validation par liste blanche (nom, ports 1-65535, adresses IPv4 / CIDR / plage / mots-clés) ; jamais de suppression d'une règle d'un autre produit ; avertissement de coupure de session avant d'appliquer.
- CLI : `-Mode Net -NetTool fwset|fwadd|fwdel|fwstate` avec `-FwProfile -FwState -FwIn -FwOut -RuleName -RuleDir -RuleAction -RuleProto -RulePorts -RuleAddr -RuleEnable`. Guide 14 (avec ce qui est faisable en plus : modifier une règle, groupes, journalisation, export), ℹ Comprendre, auto-test.

## 0.4.0 (2026-12-12)

### Menu rangé par intention
- Le menu est organisé en **familles** : **VOIR** (lecture seule), **TESTER** (émet du trafic vers la cible saisie), **CONFIGURER** (modifie : simulation, sauvegarde, rollback), **DURCIR** (politiques), **OUTILS** (maintenance), avec **« Audit complet »** seul en tête. Treize sections deviennent cinq familles ; chaque action porte un **symbole de risque** coloré : ◇ lecture seule (vert), ◈ trafic (bleu), ◆ modifie (orange). Les commandes en ligne (`-Mode Net`, `-Mode Sys`) sont inchangées.

### Diagnostics du poste (lecture seule, reprise des commandes « Security » de l'ancien carnet)
- **Comptes et accès** : administrateurs locaux, comptes locaux (actif sans mot de passe signalé), politique de mot de passe locale, **journal de sécurité** sur 7 jours (échecs de connexion, comptes verrouillés ou créés, ajouts à un groupe local, **effacement du journal**).
- **Protection du poste** : antivirus et Defender, **BitLocker** (jamais de clé de récupération), certificats expirés ou expirant sous 90 jours, état des mises à jour.
- **Démarrage et persistance** : démarrage automatique, **tâches planifiées hors Microsoft**, **services automatiques arrêtés**.
- Chaque diagnostic a son explication (ℹ Comprendre), son guide (13) et sa commande `-Mode Sys -SysTool <clé>`. Aucune écriture, aucun secret, lignes plafonnées. 2 auto-tests ajoutés.

## 0.3.1 (2026-12-12)

### Interface
- Le bouton **? Guide** ouvre le guide dans une **popup à part** (comme ℹ Comprendre, fenêtre réutilisée et distincte) : titres en gras, blocs de code en cyan, avertissements en orange, tableaux lisibles ; le panneau noir principal n'est plus touché. Le texte reste affiché en lecture seule, jamais exécuté. Auto-test.

## 0.3.0 (2026-12-12)

### Programmes au démarrage
- Nouvelle section **« Programmes au démarrage »** : **Ajouter un programme au démarrage** et **Retirer une entrée de démarrage** (clé Run de la machine, `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run`). Chemin complet sur disque local fixe, extension `.exe/.com/.bat/.cmd`, fichier existant, dossiers temporaires, téléchargements et public refusés ; nom et arguments validés par liste blanche ; **SHA-256** et **signature Authenticode** affichés ; simulation par défaut, administrateur et confirmation pour appliquer, sauvegarde et **rollback** par le moteur. CLI : `-Mode Net -NetTool bootadd|bootdel -ExePath -EntryName -ExeArgs -Execute`. Guide 12 ; bouton ℹ Comprendre ; auto-test.

## 0.2.2 (2026-12-12)

- **Fichier source principal renommé** : `src/windows/OTHarden.ps1` devient `src/windows/WerbOTHarden.ps1` (même nom que le script livré) ; `tools/Build-Windows.ps1` et la charte mis à jour. Les noms d'exécution (dossier `%ProgramData%\OTHarden`, journaux `otharden-*.log`) sont inchangés pour ne pas perdre les journaux et états de rollback existants.

- **Dossier rangé dans `Env WerbSMSI/`** (outil compagnon autonome de WerbSMSI, charte §0 quater) ; dossier `catalog/` : copie épinglée des références normatives (WerbReferentiels) ; `tools/Test-References.ps1` : contrôle hors ligne du format, de l'existence et de la classe ANSSI des `references` des politiques (31 politiques, 82 références conformes) ; ROADMAP : lot 7 (contrat de données rapport v1 / plan v1).

- Section **« Déploiement » / « Tout appliquer » retirée du menu** dans le livrable (elle figurait encore dans la 0.2.1 : trop confuse) ; chaque action s'applique séparément. La CLI `-Mode Apply` est inchangée.

## 0.2.1 (2026-12-11)

### Diagnostic système et mises à jour (reprise des scripts de `legacy/Private`)
- **Mises à jour : état détaillé** et **Démarrage automatique** (lecture seule) ; CLI `-Mode Sys -SysTool update|startup`.
- Mode Windows Update **Notify** (notification, l'opérateur valide) ; `UsoSvc` en démarrage manuel ; rechargement de `wuauserv` après application ; service absent = « Ignoré ».

### Éditeur de fichiers JSON
- **Éditeur intégré par formulaires** des bibliothèques de politiques et des jeux de liaisons (⚙ Paramètres → *Bibliothèque de politiques* : Modifier… / Nouveau… / Ouvrir…) : liste, ajout, duplication (identifiant libre automatique), suppression, validation **en direct** par les mêmes règles que le chargeur, enregistrement gardé (fichier invalide jamais écrit, noms réservés refusés, avertissement si bibliothèque signée), sérialisation stable UTF-8 sans BOM.
- Guide 08.

### Correctif
- **Popup « Comprendre » : exception non gérée à la fermeture** (Fermer, Échap, croix) : les gestionnaires utilisaient une variable locale nulle après le retour de la fonction constructrice. Tests désormais avec de vrais clics.

### Interface
- Bouton **ℹ Comprendre** (CLI : `-Explain`), affiché dans une **fenêtre popup** non bloquante et réutilisée (copie du texte, Échap pour fermer) : nature de l'action, commandes utilisées, équivalent PowerShell, trame de protocole annotée, plan de configuration avec état actuel.
- Sortie **colorée** : commandes (cyan), commentaires (gris), octets de trame (jaune), titres (blanc gras), état conforme (vert) ou à corriger (orange) ; identique en console avec `-Explain`.
- Guides 08 et 11 ; 62 auto-tests.

## 0.2.0 (2026-12-10)

### Réseau
- Sections **Diagnostic réseau** (10 outils locaux, lecture seule), **Tests réseau** (ping, port TCP, traceroute, DNS), **Exposition réseau** (pare-feu, partages, SMB), **adresse IP statique** avec sauvegarde et rollback, vidage du cache DNS. CLI : `-Mode Net -NetTool <clé>`.
- **Protocoles industriels** (lecture seule, aucune écriture dans le code) : Modbus/TCP, Siemens S7, EtherNet/IP, OPC UA, IEC 60870-5-104. **Protocoles IT** : NTP, HTTP, TLS, bannière TCP.
- **Test de liaison** : liaisons attendues (profil ou fichier JSON validé par schéma) comparées au constaté ; profils `dockprotosim` et `segmentation-ot`.

### Signature et confiance
- Certificat **auto-signé** (RSA 3072) exporté en `.pfx` + `.cer`, signature Authenticode des scripts, signature détachée du manifeste des bibliothèques, états *de confiance / émetteur inconnu / non signé / altéré / expiré*, mode **souple ou strict**, certificats de confiance **épinglés** dans le script signé. CLI : `-Mode Sig`.

### Politiques de durcissement
- 31 politiques : baseline (2), **supports USB** (3), durcissement système (26). Références **ANSSI** (R, classe C1-C4, hygiène M) et **IEC 62443-3-3 (SR)** sur chaque politique.
- **Périmètre par version de Windows** (`applies_to`) ; service absent ou hors périmètre = « Ignoré » avec la raison.

### Interface
- Fenêtre **⚙ Paramètres** (bibliothèque de politiques, mode de confiance, signature) séparée du menu ; **liste des bibliothèques** d'un dossier ; boutons **? Guide** ; noms de sections et barre de boutons corrigés.
- **Guides du novice** (`guides/`, 01 à 10) ; `-Mode Guide`.

### Qualité
- 52 auto-tests, dont dialogues réels en boucle locale pour chaque protocole et tests de signature. Build : empreintes de confiance épinglées, signature facultative (`-SignPfx`), pas d'horodatage externe par défaut.

### À savoir
- Livrable **non signé** tant que le certificat de production n'est pas créé (voir ROADMAP, lot 4 bis).
- Application réelle de l'adresse IP statique, des politiques de durcissement et du rollback IP : non testée en machine virtuelle (voir ROADMAP).

## 0.1.0 (2026-12-09)
- Première version : DNS, client NTP, Windows Update, bibliothèque de politiques JSON, rapport HTML/JSON/CSV, interface WinForms, CLI, rollback, principe zéro trace.
