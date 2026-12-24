# Changelog — WerbAssets

Toutes les évolutions notables de WerbAssets sont consignées ici.
Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), numérotation [SemVer](https://semver.org/lang/fr/).




## [1.36.0] — 2026-12

### Ajouts
- **VLAN cohérents dans les classeurs Excel** : liste des VLAN — plan publié par WerbMap (référence), complété des VLAN déjà saisis dans les fiches, un même ID une seule fois — en feuille *Listes VLAN* (classeur par type, une ligne par actif) ou en colonnes *ID VLAN* et *Nom du VLAN* alignées de la feuille *Listes* (un onglet par actif) ; listes déroulantes sur les cellules ID VLAN (ports, interfaces, tableau VLAN, VLAN d'administration) et Nom du VLAN.
- **Contrôles VLAN à l'import** (rapport avant « Appliquer ») : ID hors 1 à 4094 refusé (cellule ignorée) ; nom vide repris du plan WerbMap (modification visible au rapport) ; avertissements « Conflit VLAN » pour un nom différent du plan, un ID en double avec deux noms dans le tableau VLAN, un VLAN de port ou d'administration absent du tableau VLAN du switch.

### Modifié
- Socle 1.26.0 et guides 1.5.0 (images en Base64 des fiches Markdown lues dans le module).
 — 2026-12

### Ajouts
- **Repères dans les tables (socle 1.25.0)** : dans toutes les listes, la ligne sélectionnée (clic ou saisie) est teintée sur toute sa largeur avec un liseré à gauche et le reste après chaque modification ; les flèches ↑ ↓ passent à la ligne précédente ou suivante (hors saisie dans un champ) ; lignes cochées et survol légèrement teintés ; l'en-tête reste visible au défilement vertical ; la case à cocher et la colonne d'identification restent visibles au défilement horizontal, et 📌 dans un en-tête fige les colonnes jusqu'à celle-ci (réglage de la session). Rien à l'impression.
- **Section 🛡️ Sécurisation** dans le menu : la page *Règles de configuration* y est rangée ; la section Assets ne garde que les équipements.
- **Listes d'assets** (Pare-feu, Switch, Autres assets, Machines) : case à cocher par ligne et « tout sélectionner » (onglet affiché, la sélection est gardée d'un onglet de zone à l'autre) ; **✏️ Remplir la sélection** dans un ou plusieurs champs des fiches (fiche créée au besoin) et **🔁 Chercher / remplacer** (assets cochés, sinon assets affichés), avec aperçu avant / après et journal ; **✅ Procédure** : un point ou toute une section mis à Fait, À faire ou Non applicable sur les assets cochés. Les champs tenus par WerbMap restent en lecture seule.
- **Menu 📥 Excel de chaque liste** : ⇩ modèle vierge et ⇩ modèle rempli de l'onglet affiché, ⇩ **un onglet par actif** pour les assets cochés (100 au plus) — feuille *Sommaire* avec un lien vers chaque onglet, blocs Identification (WerbMap, grisé), Configuration, tableaux (Interfaces, VLAN, Ports, Interfaces réseau) avec des lignes libres, Procédure, listes déroulantes tirées d'une feuille *Listes* — et ⇧ import : le classeur « un onglet par actif » est reconnu et suit le même contrôle et le même rapport que le classeur par type (onglet rattaché à son actif par le TAG du bloc Identification).
- **Fiche Switch, interface d'administration** : **ID VLAN d'administration** (proposé parmi les VLAN de la fiche, signalé s'il en est absent), **port local d'administration** (proposé parmi les ports de la fiche ou « console », repéré 🛠 dans le tableau des ports, signalé s'il en est absent) et **mode d'accès** (web, SSH, console…). Colonnes ajoutées au classeur Switch.
- **Procédure de sécurisation : points déduits de la fiche** : RSX-01 à RSX-04 (adresse IP d'administration, masque, passerelle) et CNX-01 (mode d'accès) passent à « Fait » avec la mention **🤖 déduit** et la valeur source ; un choix dans la liste l'emporte toujours ; le champ vidé, le point déduit redevient vide (un point saisi à la main n'est jamais touché). Points déduits comptés dans l'avancement, le tableau de bord et l'impression ; non exportés dans les classeurs (ils se recalculent).
- **Audit d'import** : le rapport avant application liste chaque **modification proposée** — élément (TAG, bandeau, câble), objet, champ ou ligne de tableau (« Port 3 · ID VLAN », « Sécurisation CNX-02 · État »), valeur **avant** et **après**, lignes ajoutées, tableaux remplacés — avec un filtre ; **⬇ Rapport Excel** (remplace le CSV) : feuilles Synthèse, Modifications, Rejets, Avertissements.
- **Fiche d'un actif : ⇩ Excel de cet actif et ⇧ Importer** (à côté de « Imprimer / PDF ») : un classeur pour l'actif affiché (même format qu'« un onglet par actif »), modifié dans Excel puis réimporté depuis la fiche avec le même audit d'import ; un classeur qui concerne d'autres actifs est signalé dans le rapport.
- **⇩ Une ligne par actif (sélection)** dans le menu 📥 Excel : le classeur du type, limité aux assets cochés, avec les données saisies.

### Corrigé
- Menu 📥 Excel refermé après un choix ou un clic ailleurs.

## [1.34.0] — 2026-12

### Ajouts
- **Rangement automatique de la base (socle 1.23.0)** : au premier enregistrement d'une base rattachée à l'espace WerbSMSI, le module propose de la ranger à sa place — dossier de sa rubrique au groupe ou sur le site, nom normalisé comme « Créer les bases » du portail, jamais d'écrasement (suffixe _2, _3…) — puis la déclare dans `werbsmsi.site.json` ou `werbsmsi.groupe.json` (relu juste avant l'écriture). « Choisir un autre emplacement » ouvre le sélecteur dans le bon dossier.

## [1.33.0] — 2026-12

### Modifié
- **Socle 1.21.0 — base d'origine des publications** : chaque élément publié porte `base`, le chemin dans l'espace de la base qui l'a publié ; le portail écarte un élément dont la base a disparu ou a été renommée, et son outil « Nettoyage de l'espace » le retire après sauvegarde.
- **Veille des publications (socle 1.21.0)** : au changement de page, au retour sur l'onglet et chaque minute (au plus toutes les 20 s), le module vérifie, sans les lire, si les publications de l'espace ont changé ; si oui, il relit ce qu'il reçoit et redessine la page (pas pendant une saisie). Plus besoin de rouvrir la base pour voir une publication d'un autre module.

## [1.32.0] — 2026-12

### Modifié
- **Bandeau allégé (socle 1.20.0)** : titre 18 px, puce du site entière (fichier, version et état d'enregistrement dans son infobulle), à droite le verrou au-dessus de l'utilisateur, puis seulement 💾 Enregistrer (en couleur, avec le nombre de modifications, tant que la base n'est pas enregistrée), 🖨 PDF, ⏏ Fermer et le bouton du thème. La ligne d'information grise disparaît ; sous 1400 px, icônes seules.
- **Page « Fichier et échanges »** (menu Administration) : fichier, version, modifications en cours, et les actions sorties du bandeau (Ouvrir, Enregistrer sous, Import / Export Excel…).
- **Versions vN.x** : 💾 Enregistrer propose une **révision vN.x** (modifications faites à un autre moment de la journée) ou une **nouvelle version vN+1**, avec un commentaire facultatif ; **Ctrl+S** enregistre directement une révision. Chaque ligne du journal porte sa version ; une base existante démarre en v1.
- **Page « Journal »** commune : filtres (version, action, recherche), versions condensées (une ligne par version, clic = filtre), puis modifications détaillées par 50 lignes. Menu Administration dans l'ordre Intégration WerbSMSI, Fichier et échanges, référentiels, Journal.
- « Historique » devient « Journal » ; le commentaire de version n'est plus obligatoire ; les versions entières des bases existantes sont relues, le journal antérieur à la 1.9.0 est rattaché à sa version. Feuille *Versions* de l'Export Excel tirée du journal.

## [1.31.2] — 2026-12

### Modifié
- **Bandeau sur le modèle WerbMap** (socle 1.18.0) : tout sur une ligne — logo, ☰, icône et nom du module, puce jaune du site (« 🏭 LYON » ou « 🏢 Groupe »), puis ligne d'information grise « 📁 fichier · version · 👤 utilisateur · ● Non enregistré / ✓ Enregistré » (nom de la base en infobulle du fichier). Les pastilles « Site … », « Groupe » et l'état d'enregistrement de l'ancien bandeau sont remplacées.

## [1.31.1] — 2026-12

### Ajouté
- **Page « Règles de configuration »** (menu Assets) : rappel des règles de configuration des pare-feu et des switch (règles du groupe reçues de `groupe:politiques`, sinon règles par défaut d'après l'ANSSI), en trois groupes (commun, pare-feu, commutateurs) avec nature, preuve attendue et références ; filtre par cible et recherche ; **suivi au site** par règle (conformes, écarts avec les équipements nommés, non applicables, non revus) d'après la dernière revue de chaque équipement ; **procédure vierge imprimable** (A4) pour la cible choisie, à remplir sur place puis reporter dans la revue. Guide complété ; test `test_regles_cfg.py`.

## [1.31.0] — 2026-12

### Ajouté
- **Revues des équipements** : en bas de la fiche d'un pare-feu ou d'un switch, liste des revues et « ➕ Nouvelle revue » : date, relecteur (par rôle), firmware constaté, check-list des règles de configuration applicables (équipements réseau + pare-feu, ou + commutateurs), un état (conforme, écart, non applicable) et un commentaire par règle, actions, prochaine échéance (12 mois par défaut, réglable dans Référentiels). Règles lues dans `groupe:politiques` (politique « Configuration des équipements réseau » de WerbGouvernance 1.30.0), copiées dans la base ; hors espace ou sans règle publiée : règles par défaut (même modèle, d'après l'ANSSI). Une revue fige l'intitulé des règles revues. Impression A4, alertes du tableau de bord (revue échue, sous 30 jours, équipements jamais revus).

## [1.30.1] — 2026-12

### Modifié
- **Nom du site ouvert dans le bandeau** : puce sombre cerclée de jaune, texte **jaune vif** gras (contraste supérieur à 8:1), lisible en thème clair comme en thème sombre (le bandeau reste bleu nuit dans les deux). Socle 1.17.1.

## [1.30.0] — 2026-12

### Ajouté
- Guides à **niveaux de lecture** (composant des guides 1.4.0, socle 1.17.0) : sélecteur 🌱 Découverte / 🧭 Pratique / 🛡️ Expert, zones « En termes simples », « Aller plus loin » et « Pour les experts » repliables selon le niveau, niveau repris du parcours choisi dans le portail.

## [1.29.4] — 2026-12

### Modifié
- Bandeau : Bandeau harmonisé entre les 17 modules (audit) : une seule ligne de 62 px, même fond bleu, titre 15 px gras, nom du site en puce sous le titre (tronquée avec infobulle), boutons 13 px dont les libellés sont masqués sous 1700 px de large (socle 1.16.0).

## [1.29.3] — 2026-12

### Modifié
- Bandeau : nom du site ouvert plus lisible dans le bandeau (puce claire, texte blanc gras de 15 px) (socle 1.16.0).

## [1.29.2] — 2026-12

### Corrigé
- Saisie d'une date au clavier corrigée : le champ calendrier ne réaffiche plus la page dès le premier chiffre de l'année (socle 1.16.0).

## [1.29.1] — 2026-12

### Corrigé
- Ralentissement des tables à beaucoup de lignes (performance : hauteur des zones de texte ajustée par lots (une seule mise en page) ; les champs de texte restent des champs d'une ligne tant que la largeur de la colonne n'est pas réglée).

## [1.29.0] — 2026-12

### Ajouté
- **« Brassé vers » depuis un bandeau : port d'un actif câblé directement.** Dans les raccordements d'un bandeau, la cellule propose aussi les ports des switch, interfaces des pare-feu et des autres assets (actif dans la même baie ou à côté, câblé sans brassage intermédiaire). Le lien est posé des deux côtés (actif et aboutissant final du port du bandeau, interface de l'actif brassée vers le port), affiché dans la cellule, remplaçable (l'ancien actif est libéré) et effaçable depuis le bandeau.

## [1.28.0] — 2026-12

### Ajouté
- **« Brassé vers » : port d'un autre actif.** Dans les tableaux Ports (switch), Interfaces (pare-feu) et Interfaces réseau (autres assets), la liste de choix propose, en plus des ports de bandeau (brassage), les ports des switch, les interfaces des pare-feu et les interfaces des autres assets (« SW_CORE01/3 »). Le lien direct est réciproque : le port d'en face reçoit le lien retour ; changer ou effacer un côté libère l'autre ; une interface renommée met à jour le port d'en face ; un port déjà pris est repris avec un message ; refus d'un port inexistant ou d'un lien vers lui-même. Anomalies signalées dans la fiche et au tableau de bord (port inexistant, lien sans retour, port visé deux fois).

## [1.27.2] — 2026-12

### Corrigé
- Socle 1.16.0 : la zone de texte d'une colonne réglée suit exactement la largeur de la colonne (largeur relative au lieu de pixels).

## [1.27.1] — 2026-12

### Modifié
- Socle 1.16.0 : dans une colonne dont on règle la largeur, le texte des champs passe sur plusieurs lignes (socle 1.16.0 : conversion automatique des champs de texte en zones extensibles, Entrée valide, Maj+Entrée retour à la ligne).

## [1.27.0] — 2026-12

### Modifié
- Socle 1.16.0 : le tableau passe le texte sur plusieurs lignes quand on règle la largeur d'une colonne (socle 1.16.0 : zones de texte extensibles, Entrée valide, Maj+Entrée retour à la ligne). Les identifiants et valeurs courtes restent sur une ligne.

## [1.26.1] — 2026-12

### Modifié
- **Nouveau logo WerbHat** dans le bandeau et les documents du module (socle de la charte : image intégrée, hors ligne).

## [1.26.0] — 2026-11

### Ajouts
- **Assistant IA optionnel** (socle 1.15.0, charte §5.12) : bouton « 🤖 Demander à l'assistant » quand l'assistant WerbSMSI.AI est déclaré dans l'espace et que sa passerelle prouve son identité ; questions suggérées et démarche guidée selon l'écran, réponse citée affichée en texte, sources, 👍/👎. Contexte transmis limité au module, à l'écran et au site de la base (aucune donnée de la base). **Sans déclaration, rien n'est affiché et aucune requête n'est émise.**

### Développement
- Socle 1.15.0 ; CSP : `connect-src` limité aux deux adresses de l'assistant (charte §1, §7).

## [1.25.0] — 2026-11

### Modifications
- **Comptes de l'espace** (socle 1.14.0, charte §5.11) : quand le module ouvre un espace qui a des comptes, le ticket transmis par le portail est vérifié ; sans ticket, une fenêtre de connexion s'affiche. Le compte connecté signe le journal et les publications. Une base d'un site sur lequel le compte n'est pas Éditeur s'ouvre en lecture seule (bandeau « Lecture seule · compte … ») ; une publication sans ce rôle est refusée. Hors espace, l'identification reste le nom seul.

### Développement
- Socle 1.14.0 ; tests : espace de démonstration copié sans ses comptes (identification par le nom), socle 1.14.0.

## [1.24.0] — 2026-11

### Modifications
- **Nommage des fichiers exportés** (socle 1.12.0, charte §7.8) : les rapports, classeurs, documents, CSV et PDF produits par le module commencent par le code du groupe et celui du site, « SIGLE-SITE_ » (« SIGLE_ » pour une base du groupe), par exemple `GDI-LYON_…` ; les codes déjà présents dans le nom ne sont pas répétés. Les fichiers de base gardent leur nom ; hors espace (sigle inconnu), les noms ne changent pas. Titres (page, classeur, rapport Word, feuille Informations) : **nom du site** plutôt que son code.

### Développement
- Socle 1.12.0 (`WerbSocle.nommage` : `contexte`, `fichier`, `nomSite`, `libelleSite`, `nomGroupe`).

## [1.23.0] — 2026-11

### Modifications
- **Ouverture directe de la base demandée par le portail** (socle 1.11.0, charte §5.5) : ouvert depuis la puce d'une base du portail WerbSMSI, l'espace étant chargé dans le portail (🔗 Raccourcis), le module ouvre la base aussitôt, sans le bouton « 📂 Ouvrir … ». Si l'espace n'est pas accessible sans fenêtre (raccourci désactivé, autorisation d'Edge à donner), le bouton reste proposé comme avant.

### Développement
- Socle 1.11.0 (`WerbSocle.lien.ouvrirSansClic()`).

## [1.22.0] — 2026-11

### Modifications
- **Identification unique depuis le portail** (socle 1.10.0, charte §5.5) : ouvert depuis le portail WerbSMSI 1.16.0 (bouton *Ouvrir* ou puce d'une base), le module reprend le nom saisi une fois dans le portail ; l'écran « Votre nom » ne s'affiche plus, le journal, les publications et le verrou de la base reçoivent ce nom. Ouvert seul, le module demande le nom comme avant.

### Développement
- Socle 1.10.0 (`WerbSocle.lien.utilisateur()`, nom transmis dans le lien `#werbsmsi=…`, champ `u`).

## [1.21.1] — 2026-11

### Corrections
- **Thème sombre : listes de choix illisibles** dans les lignes ACTIF / BLOQUÉ des ports d'un switch (État, Statut, Conf U/T VLAN…) : le champ, transparent pour laisser voir la couleur de la ligne, ouvrait sa liste sur un fond blanc avec un texte clair. Les options de toutes les listes prennent désormais le fond et la couleur des champs du thème (sombre comme clair).

## [1.21.0] — 2026-11

### Ajouts
- **Statut** dans les **raccordements du brassage** (dernière colonne, côté avant) et les **interfaces réseau** des machines et autres assets, comme les ports des switch : En service, Réservé, En cours ; ligne colorée et légende des couleurs à l'écran (imprimé en texte, comme sur les switch) ; colonne des classeurs Excel ; proposée dans Remplir la sélection.

### Changements
- Interfaces réseau : la colonne *État* (même liste) devient *Statut*, placée en dernière colonne comme sur les switch ; les valeurs saisies sont reprises, l'en-tête Excel « État » reste accepté.

### Format de données
- `bandeaux[].raccords[].statut` ; `fiches[].nics[].statut` (ancien `etat`, repris à l'ouverture). Schéma inchangé.

## [1.20.0] — 2026-11

### Changements
- **Port par défaut** : la fiche d'un autre asset reçoit un « Port 1 » dans ses interfaces réseau à l'ouverture (et à l'impression) quand elle n'en a aucun. Resté vide, ce port ne compte pas : une fiche sans autre saisie n'est pas enregistrée.
- **Interfaces réseau** : colonnes *Adresse MAC*, *Adresse IP* et *ID VLAN* retirées, ces informations sont tenues dans WerbMap. Restent : interface, type, réseau, état, Brassé vers, repère câble, aboutissant final, commentaire.
- **Menu Assets** réordonné : 🖥️ Machines en tête, puis Pare-feu, Switch, Autres assets (sous Switch), Brassage, Carnet de câbles.

### Format de données
- `fiches[].nics[]` : champs `mac`, `ip`, `vlan` retirés (ignorés à l'ouverture d'une base 1.19.0). Schéma inchangé.

## [1.19.0] — 2026-11

### Ajouts
- **Catégorie Machines** (menu *Assets › 🖥️ Machines*) : les machines physiques de l'inventaire WerbMap (famille « physique » : serveurs, hyperviseurs, postes de travail), par zone, jusqu'ici écartées. Les machines virtuelles restent hors de WerbAssets. Fiche : informations générales, **Système et administration** (système d'exploitation, rôle / fonction, IP d'administration, IP de gestion iDRAC / iLO / IPMI, mode d'accès, documentation, notes) ; pas de procédure de sécurisation. Fiche complète : modèle et système d'exploitation.
- **Interfaces réseau** des machines et des **autres assets** : tableau ajouté à leur fiche, une ligne par **+ Interface** — interface (eth0, NIC1, iDRAC), type (physique, gestion, agrégat, virtuelle, Wi-Fi), adresse MAC, adresse IP, ID VLAN, réseau, état, **Brassé vers**, repère câble, aboutissant final, commentaire.
- **Brassé vers** d'une interface réseau : comme pour les switch, le port du bandeau reçoit l'actif et l'aboutissant final (« SRV_SCADA01 port NIC1 ») et le repère câble ; interface renommée, lien effacé ou déplacé : le bandeau suit ; anomalies signalées. Le repère câble d'une interface est listé au carnet de câbles.
- Tableau de bord : fiches machine complètes, colonne Machines par zone. Excel : classeur **Machines** (feuilles Assets et Interfaces réseau) ; feuille Interfaces réseau dans le classeur Autres assets. Remplir la sélection et Chercher / remplacer disponibles sur les interfaces réseau.

### Format de données
- `fiches[].nics` : liste `{ nom, type, mac, ip, vlan, reseau, etat, brasseVers, repere, about, commentaire }` ; champs de fiche `os`, `role`, `ipGestion`. Catégorie `machine`. Schéma inchangé.

## [1.18.0] — 2026-11

### Ajouts
- **✏️ Remplir la sélection** (saisie rapide), à côté de *Chercher / remplacer* dans les tableaux des fiches et des bandeaux (interfaces, VLAN, ports, raccordements, liste des bandeaux) : cocher les lignes, puis saisir une valeur et cocher la ou les colonnes à remplir. Aperçu des cellules modifiées, *Appliquer (n)* ; Entrée applique, Échap ferme ; valeur vide pour effacer. Le bouton indique le nombre de lignes cochées et reste grisé sans sélection.
- Colonnes proposées : toutes, sauf l'identifiant de la ligne (port, ID VLAN, N°, TAG) et *Brassé vers* (un lien par port). Liste fermée (État, Statut, Type, DHCP, Conf U/T VLAN) : valeur de la liste exigée, casse corrigée (« actif » → « ACTIF ») ; une seule colonne cochée : ses valeurs proposées à la saisie.
- Les règles de la saisie case par case s'appliquent : repère cordon et cordon recopiés sur le port d'en face, repère câble liaison ajouté au carnet de câbles, masque déduit du CIDR. Chaque cellule est tracée au journal (« remplir la sélection »).

### Format de données
- Aucun changement. Schéma inchangé.

## [1.17.0] — 2026-11

### Changements
- **« Repère cordon ou câble »** : les colonnes *Repère cordon* et *Repère câble* des raccordements sont fusionnées en une seule (repère du cordon, de la jarretière ou du câble qui part du port, vers un autre port ou vers l'actif). Le lien « Brassé vers » recopie toujours le repère sur le port d'en face ; un port de switch brassé vers le bandeau y reporte son repère câble.
- **Groupe du repère** : les lignes consécutives de même *Repère cordon ou câble* forment un seul encadré qui englobe *Cordon* (type), *Repère cordon ou câble*, *Aboutissant final* et *Actif* ; valeurs identiques non répétées sur les lignes suivantes (visibles à la saisie) ; saisie sur la première ligne appliquée au groupe (repère : toutes les lignes ; type, aboutissant final, actif : lignes vides ou égales à l'ancienne valeur). Un type de cordon ou un actif différent dans le groupe est signalé en couleur d'alerte ; un aboutissant final différent (paire vers deux ports) est affiché normalement. Les groupes séparés *Repère câble* et *Actif* de la 1.15.0 disparaissent.
- Carnet de câbles : un cordon par repère, usage déduit du port (brassé vers un autre port : brassage ; sinon raccordement d'un actif).
- Excel : une seule colonne *Repère cordon ou câble* ; un classeur antérieur s'importe (*Repère cordon*, *Repère câble* et *Rep. câble* acceptés, la valeur non vide l'emporte).

### Format de données
- `bandeaux[].raccords[].repCable` supprimé : repris dans `repCordon` à l'ouverture d'une base antérieure ; si les deux repères existaient et différaient, le repère câble est gardé dans le commentaire du port (« Repère câble : … »). Schéma inchangé.

## [1.16.0] — 2026-11

### Ajouts
- **Carnet de câbles** (menu *Assets › 📒 Carnet de câbles*, ancienne page *Câbles de liaison*) : il répertorie les **câbles de liaison** (inventaire inchangé) et les **cordons de brassage**. Un cordon par repère, relevé dans les bandeaux (« Repère cordon » : cordon ou jarretière entre deux ports ; « Repère câble » : cordon vers l'actif) et dans les ports des switch (« Repère câble ») : usage (brassage entre ports, raccordement d'un actif), type, liens (BD-A1/1 ↔ BD-A1/5, BD-A1/3 → SW_CORE01 port 3), baie(s), nombre de ports. Un même cordon vu du switch et du bandeau n'apparaît qu'une fois.
- Repère ou type d'un cordon modifié dans le carnet : reporté sur tous ses ports (journal) ; un repère déjà employé est refusé. Types différents selon les ports et repère de brassage porté par plus de deux liens : signalés. Le filtre porte sur les deux tableaux.

### Format de données
- Aucun changement : les cordons sont lus dans les raccordements et les fiches. Schéma inchangé.

## [1.15.0] — 2026-11

### Ajouts
- **« Brassé vers » sur les pare-feu et les switch** : nouvelle colonne des **interfaces** d'un pare-feu (après *État*) et des **ports** d'un switch (avant *Repère câble*) ; on y désigne le port du bandeau où arrive le cordon, « TAG du bandeau/port » (BD-A2/12), proposé dans la liste des ports des bandeaux (baie, bandeau, réseau, actif déjà raccordé). Le port du bandeau reçoit en retour l'**actif** (TAG) et l'**aboutissant final** (« SW_CORE01 port 3 ») ; le repère câble du port de switch est repris s'il manque sur le bandeau. Effacer ou déplacer le lien libère le port du bandeau (actif, aboutissant final et repère câble posés par le lien) ; un port du bandeau déjà visé par un autre actif est repris (message). Port ou interface renommé, bandeau renommé : liens mis à jour.
- Contrôles : lien vers un bandeau ou un port inexistant, port du bandeau visé deux fois, port du bandeau qui indique un autre actif — signalés dans la fiche et au tableau de bord.
- **Paires de cordons** : les lignes consécutives d'un bandeau qui ont le même **Repère cordon** (avec le type de cordon), le même **Repère câble** ou le même **Actif** (avec l'aboutissant final) sont regroupées dans un encadré, comme le câble de liaison : valeur non répétée sur les lignes suivantes (visible à la saisie), saisie sur la première ligne appliquée à tout le groupe (le cordon des ports d'en face suit) ; un type de cordon différent dans le groupe est signalé en couleur d'alerte.
- Import Excel : « Brassé vers » des pare-feu et switch lu et écrit ; les ports des bandeaux sans actif reçoivent l'actif et l'aboutissant final (avertissement du rapport).

### Changements
- **Aboutissant** devient **Aboutissant final** dans les raccordements des bandeaux et les ports des switch (l'ancien en-tête reste accepté à l'import Excel). L'aboutissant d'un câble de liaison (inventaire des câbles) garde son nom.

### Format de données
- `fiches[].interfaces[].brasseVers`, `fiches[].ports[].brasseVers` (« TAG/port »). Schéma inchangé.

## [1.14.0] — 2026-11

### Ajouts
- **Inventaire des câbles de liaison** (menu *Assets › 🧵 Câbles de liaison*) : un câble multibrin par ligne — repère, type, nombre de brins ou de fils, tenant, aboutissant, longueur, commentaire — avec les **brins raccordés** (ports des bandeaux qui citent le câble / nombre de brins, brins libres) et les **bandeaux et ports** qui le raccordent (lien vers le bandeau). Filtre, **+ Câble** ; un câble raccordé ne se supprime pas. Renommer un câble ou changer son type dans l'inventaire met à jour tous ses ports. Tenant et aboutissant vides : ceux des ports proposés en grisé.
- **Type de câble** dans le groupe du câble (fiche du bandeau) : nouvelle colonne entre *Repère câble liaison* et *Brin*, dans le même encadré que *Tenant* et le repère, saisie une fois pour tout le câble ; tenue dans l'inventaire (l'inventaire fait foi, les ports suivent). Liste *Types de câble de liaison* (fibre multimode OM3, OM4, monomode OS2, cuivre Cat 6 U/UTP, Cat 6A F/FTP, Cat 7 S/FTP, multipaire téléphonique, autre), modifiable dans *Référentiels*.
- **Repère câble liaison** proposé depuis l'inventaire ; un nouveau repère saisi dans un bandeau est **ajouté à l'inventaire** (type et tenant du port, aboutissant = baie et bandeau) ; renommé sur ses ports, le câble est renommé dans l'inventaire s'il n'est plus cité ailleurs. Une valeur de remplissage (nc, n/a, -, ?, néant) n'est jamais ajoutée.
- **Tenant** proposé depuis la liste commune des **coffrets et baies** (coffrets WerbMap, baies saisies) et des bandeaux (« BAIE / bandeau »).
- Contrôle : câble dont plus de ports sont raccordés que de brins — signalé dans l'inventaire et au tableau de bord.
- Excel : feuille **Câbles de liaison** dans le classeur du brassage (modèle, export, import) ; à l'import, les câbles cités par les raccordements sont ajoutés à l'inventaire (avertissement du rapport). Un classeur antérieur sans cette feuille s'importe (avertissement « feuille absente »).

### Changements
- *Câble de liaison* redevient **Repère câble liaison** (l'ancien libellé reste accepté à l'import Excel).

### Format de données
- `cables` : liste `{ id, repere, type, nbBrins, tenant, aboutissant, longueur, commentaire }` ; `bandeaux[].raccords[].typeCable` (copie du type du câble) ; `refs.typesCable`. Une base antérieure reçoit à l'ouverture les câbles cités par ses raccordements. Schéma inchangé.

## [1.13.0] — 2026-11

### Changements
- **Câble de liaison fusionné** : un seul encadré par câble, qui englobe **Tenant** et **Câble de liaison** ; le nom du câble et le tenant ne sont écrits que sur la première ligne du groupe (sur les lignes suivantes, la valeur réapparaît quand on clique dans la case). Saisir le tenant ou renommer le câble sur la **première ligne** s'applique à **tout le groupe** (tenant : lignes vides ou égales à l'ancienne valeur ; chaque port inscrit au journal). Un tenant différent sur une ligne du groupe reste affiché, en couleur d'alerte.

### Ajouts
- **Couleurs de brin** : liste *Couleurs de brin (RJ45, fibre optique)* proposée dans la colonne **Brin** et modifiable dans *Référentiels* (gérée au groupe) : paires RJ45 T568A/B (Blanc/Orange, Orange, Blanc/Vert, Vert, Blanc/Bleu, Bleu, Blanc/Marron, Marron), fibres 1 à 12 selon le code TIA-598 (Bleu, Orange, Vert, Marron, Gris, Blanc, Rouge, Noir, Jaune, Violet, Rose, Turquoise) et 13 à 24 (même couleur avec traceur noir, Noir avec traceur jaune). **Pastille de couleur** dans la case (bicolore pour une paire, à traceur pour une fibre 13 à 24). Un repère libre (F12-B3) reste accepté.

### Format de données
- `refs.couleursBrin` (`module.json › listes`). Champs des raccordements inchangés. Schéma inchangé.

## [1.12.0] — 2026-11

### Changements
- **Raccordements rangés comme le bandeau** : à gauche du N°, l'**arrière** (tenant : câble multibrin vers une autre baie), à droite l'**avant** (aboutissant : brassage, câble et actif). Une ligne au-dessus des en-têtes nomme les trois côtés (« ◀ Arrière · tenant », « Port », « Avant · aboutissant ▶ »), en-têtes teintés par côté, N° et dessin ⇅ encadrés ; même ligne à l'impression.
- **Libellés harmonisés**, explication de chaque colonne en infobulle :

  | Côté | Avant 1.12.0 | Depuis 1.12.0 |
  |---|---|---|
  | Arrière | Libellé tenant · Repère câble liaison · Repère fil/brin · Détail raccordement | Tenant · Câble de liaison · Brin · Détail |
  | Port | N° | N° |
  | Avant | Réseau / usage · Brassé vers · Cordon · Repère cordon · Rep. câble · Rep. aboutissant · Raccordement actif · Commentaires | Réseau / usage · Brassé vers · Cordon · Repère cordon · Repère câble · Aboutissant · Actif · Commentaire |

- **Import Excel** : les classeurs aux anciens en-têtes s'importent toujours (anciens libellés reconnus). L'export et le modèle de saisie suivent le nouvel ordre. Données inchangées (mêmes champs).

## [1.11.0] — 2026-11

### Ajouts
- **Brassage entre ports** (fiche d'un bandeau, tableau *Raccordements*) : colonnes **Brassé vers** (numéro d'un port du bandeau, « 5 » ou « port 5 », ou port d'un autre bandeau « BD-A2/12 », proposés dans une liste), **Cordon** (liste *Types de cordon de brassage* : cordon RJ45, jarretières optiques LC-LC, SC-SC, LC-SC, autre) et **Repère cordon**. Le lien est tenu **dans les deux sens** : le port d'en face reçoit le lien retour, le cordon et le repère ; changer le cordon ou le repère d'un côté change l'autre ; effacer le lien le retire des deux côtés ; brasser un port déjà brassé défait l'ancien lien (message). Saisie refusée : port inexistant, port brassé vers lui-même, bandeau inconnu. Un cordon à deux brins (duplex) = deux liens portant le même repère.
- **Dessin du brassage** (colonne ⇅ après N°) : un trait entre les deux ports de chaque lien du bandeau, une couleur par repère de cordon (cordon, repère et ports en infobulle) ; ↗ pour un lien vers un autre bandeau.
- **Câble de liaison** : les lignes consécutives du même *Repère câble liaison* sont regroupées (fond et cadre de couleur, nom en clair sur la première ligne).
- **Reprise des repères** : quand deux ports sont brassés et que leur *Rep. câble* porte le même repère (ex. C-101 saisi avant cette version), il est déplacé vers *Repère cordon* sur les deux ports.
- **Contrôles** : lien sans retour, port ou bandeau d'en face inexistant, repère de cordon sur plus de deux liens de la baie — signalés sur la fiche du bandeau et au tableau de bord (*Brassage entre ports*).
- Un port brassé compte comme raccordé ; suppression d'un port ou d'un bandeau : le lien retour est retiré ; renommage d'un bandeau : les liens des autres bandeaux suivent ; import Excel : le lien retour est complété sur le port d'en face resté vide (avertissement du rapport). *Chercher / remplacer* ne porte pas sur « Brassé vers ».

### Format de données
- `bandeaux[].raccords[]` : `brasseVers` (« 5 » ou « TAG/5 »), `cordon`, `repCordon` ; `refs.typesCordon` (liste de choix, gérée au groupe : `module.json › listes`). Schéma inchangé.

### Tests
- `tests/test_brassage_ports.py`.

## [1.10.0] — 2026-11

### Ajouts
- **Brassage relié à la liste des coffrets de WerbMap** : les coffrets et baies publiés par WerbMap 1.31.0 (`site:coffrets` : TAG, libellé, niveau, criticité) deviennent des baies du brassage, **même si aucun actif n'y est rangé** ; jusqu'ici, seuls les coffrets cités par un actif réseau ou une machine apparaissaient. La carte de la baie rappelle le libellé, le niveau et la criticité WerbMap (repris en exemple dans les champs Libellé et Emplacement) ; un coffret WerbMap ne se supprime que dans WerbMap. Page *Intégration WerbSMSI* : objet `site:coffrets` lu ; page *Actifs du site* : nombre de coffrets chargés. Une publication antérieure (sans coffrets) garde le comportement précédent.
- **Colonne « Coffret »** à droite de « Emplacement » dans les listes *Pare-feu*, *Switch*, *Autres assets* et *Actifs du site* (libellé et niveau WerbMap du coffret en infobulle) ; la colonne Emplacement n'affiche plus « Baie <coffret> » à défaut d'emplacement.
- **Procédure de configuration et de sécurisation : « Non applicable » en un clic** — bouton **⊘ Tout « Non applicable »** (toutes les lignes) et **⊘ Section non applicable** sur chaque section ; confirmation avec le nombre de lignes et celles déjà « Fait » qui seront remplacées ; valeurs et commentaires conservés ; une ligne de journal par point.

### Format de données
- `inventaire.coffrets` : copie des coffrets publiés par WerbMap (`id`, `libelle`, `niveau`, `criticite`). `module.json › echanges.consomme` : `site:coffrets`. Schéma inchangé.

## [1.9.0] — 2026-11

### Ajouts
- **Versions de la base** : chaque enregistrement crée une version (numéro croissant, date, auteur, **commentaire obligatoire**, nombre de modifications). Fenêtre du commentaire pré-remplie avec le résumé des modifications (nombre et TAG concernés), à compléter ou valider ; commentaire vide refusé ; annulation sans écriture ; échec d'enregistrement : version et numérotation annulées.
- **⚙️ Base › Historique**, qui remplace l'entrée Journal (même présentation que WerbMap) : versions enregistrées (« ● en cours » pour les modifications non enregistrées), puis journal des modifications avec colonne Version, filtre par version et recherche ; un clic sur une version filtre le journal.
- Export Excel de toute la base : feuille Versions ; version courante dans la feuille Informations.

### Format de données
- Additif : `versions` (`v`, `date`, `par`, `commentaire`, `changements`) dans les données, `version` sur les entrées du journal. Une base antérieure s'ouvre en version 0, sans migration.

### Développement
- Test `tests/test_versions.py` ; les tests qui enregistrent valident la fenêtre du commentaire.

## [1.8.0] — 2026-11

### Ajouts
- **Position dans la baie (U)** : nouveau champ de la fiche (*Informations générales*) et colonne « Position (U) » en fin de ligne des listes Pare-feu, Switch et Autres assets, saisie sur place sans ouvrir la fiche (fiche créée au besoin) ; imprimée, exportée et importée avec les classeurs Excel ; journal.
- **⇩ VLAN de WerbMap** dans les fiches switch (VLAN configurés) et pare-feu (interfaces de type VLAN) : choix dans une fenêtre (VLAN de la zone de l'asset en tête, VLAN déjà présents grisés, tout cocher) ; une ligne de même ID VLAN est complétée, jamais remplacée ; pare-feu : CIDR et passerelle à saisir (WerbMap ne publie pas l'adressage). L'ajout manuel reste possible.
- Intégration WerbSMSI : `site:vlans` (WerbMap 1.23.0) reçu avec l'inventaire et copié dans la base ; une publication antérieure, sans VLAN, reste lue (bouton désactivé).

### Changements
- `site:vlans` ajouté aux objets lus (`module.json`).

### Format de données
- Additif : `inventaire.vlans` (ID, nom, réseau, zone, statut, couche, isolé) et champ `positionU` des fiches.

### Développement
- Test `tests/test_vlans_position.py`.

## [1.7.0] — 2026-11

### Ajouts
- **Guides d'accompagnement** (charte §7.4) : lecteur commun `guides.js` (guides 1.2.0) ; une entrée par guide dans **❓ Aide**, cartes dans la page *Guide du module* et sur l'accueil (lisibles sans base ouverte).
- **Guide « Maîtriser et durcir les assets du site »** (AST-7) : une configuration ou un raccordement de baie mal connus allongent toujours le RTO (étapes de la reprise, situations courantes, ordre de grandeur illustratif, cas d'une cyberattaque, ce que « connaître un asset en profondeur » veut dire) ; ce que signifie durcir un asset (domaines et mesures, particularités industrielles, IEC 62443-4-2 et 3-3, guides ANSSI) ; durcir dès la première configuration (comparaison mise en service / production, procédure en 8 étapes reliée à la procédure de sécurisation des fiches, exigence envers les intégrateurs, durcissement d'un équipement déjà en production) ; bien tenir WerbAssets (principes, check-list de mise en service, copie papier de la baie, saisie terrain, revue périodique, liens avec WerbMap, WerbPCR, WerbExploitation, WerbRecette, WerbPresta).

### Changements
- `module.json › sources` : `guides.js` ajouté.

### Développement
- Test `tests/test_guides.py`.

## [1.6.0] — 2026-10

### Ajouts
- **Sélection multiple et archivage** (TRV-4, charte §7.7) dans la liste des bandeaux d'une baie (Brassage) et les tableaux des fiches (interfaces, VLAN, ports, raccordements ; sélection et suppression, sans archivage) : case par ligne, « tout sélectionner », barre **🗄 Archiver**, **♻ Désarchiver**, **🗑 Supprimer**, **✕ Désélectionner**. Une ligne archivée est déplacée dans la réserve de la base (`archives`, date et auteur) : le bandeau archivé, avec ses raccordements, sort du brassage, de l'impression de la baie, des classeurs Excel et des listes ; son TAG reste réservé, et le désarchivage est refusé si un bandeau actif l'a repris. Les listes Pare-feu, Switch, Autres assets et Inventaire WerbMap reçoivent seulement le réglage des largeurs (les actifs viennent de WerbMap).
- **Chercher / remplacer** (TRV-5) : colonne de texte libre choisie (ou toutes), aperçu avant d'appliquer ; identifiants, listes de choix et dates exclus.
- **Largeur des colonnes à la souris** (TRV-6) : poignée au bord des en-têtes, double-clic pour la largeur automatique ; largeurs enregistrées dans la base (`largeurs`), « ↔ Largeurs par défaut ».

### Changements
- Socle 1.9.0 (au lieu de 1.8.0).

### Développement
- Test `tests/test_tables.py`.

## [1.5.1] — 2026-10

### Corrections
- **🖨 PDF du bandeau** : imprimait une page blanche. La feuille d'impression masquait toujours l'application pour n'imprimer que les fiches et étiquettes préparés ; elle n'imprime plus ceux-ci que s'ils existent, sinon la page affichée (sans bandeau, menu ni boutons).

### Développement
- `tests/test_bandeau.py` : impression contrôlée en mode impression (page affichée visible, rapport préparé seul imprimé).

## [1.5.0] — 2026-10

### Ajouts
- **Bandeau commun** (charte §7.6, socle 1.8.0, TRV-7) : **☰** à droite du logo masque ou réaffiche le menu latéral (le contenu prend toute la largeur) ; boutons avec icône **📂 Ouvrir**, **💾 Enregistrer**, **📑 Enregistrer sous…**, **📊 Export Excel** (toute la base : les classeurs de saisie de chaque type réunis, une feuille par table, après une feuille Informations), **🖨 PDF** (impression de la page affichée ou enregistrement en PDF par le navigateur), **⏏ Fermer**. Sous 1280 px de large, seules les icônes restent (libellé en infobulle).

### Changements
- Socle 1.8.0 (au lieu de 1.7.1).
- `xlsx.js` : version commune des modules WerbSMSI (dates au format date d'Excel, listes déroulantes, feuilles masquées).

### Développement
- Test `tests/test_bandeau.py` ; `tests/test_theme.py` : socle 1.8.0.

## [1.4.0] — 2026-10

### Ajouts
- **Supprimer une baie** (AST-1) : bouton rouge « 🗑 Supprimer baie » entre « + Baie » et « + Bandeau », pour une baie créée dans WerbAssets, **avec ses bandeaux et leurs raccordements** ; confirmation qui les dénombre, journal (une ligne par bandeau et pour la baie). Désactivé pour un coffret de l'inventaire WerbMap (à retirer dans WerbMap) et en lecture seule. Remplace l'ancien bouton, réservé aux baies vides.
- **Repère fil/brin** (AST-6) : colonne des raccordements après « Repère câble liaison » ; écran, impression, modèle de saisie, export et import Excel ; un classeur sans cette colonne s'importe sans erreur.

### Changements
- **Ports d'un switch** (AST-4) : fond de ligne vert clair (ACTIF) ou rouge pâle (BLOQUÉ) au lieu du gris des ports bloqués ; variables `--ok-bg` / `--ko-bg` (thèmes clair et sombre), à l'impression aussi ; légende sous le tableau.
- **Colonnes N°** des ports et des raccordements (AST-2) : largeur d'un numéro jusqu'à 100 (environ 50 px au lieu de 92).
- Identification de la fiche : mention « en lecture seule : zone, baie, marque, modèle se corrigent dans WerbMap » (AST-3).

### Format de données
- Champ `repereFil` facultatif sur les raccordements ; schéma inchangé, les bases existantes s'ouvrent sans modification.

### Développement
- Test `tests/test_lot_a.py`.

## [1.3.0] — 2026-10

### Ajouts
- **Correspondance avec WerbMap** (MAP-6) : modèle, version firmware et commentaire de l'inventaire WerbMap (`site:actifs` : `modele`, `firmware`, `commentaire`, WerbMap 1.11.0) affichés en lecture seule dans l'identification de la fiche et sur la fiche imprimée, copiés avec l'identité pour les fiches orphelines.
- Écart entre la fiche (Modèle, Version / firmware) et WerbMap signalé dans un encadré ; **⇩ Reprendre de WerbMap** copie les valeurs dans la fiche, avec confirmation quand une valeur saisie est remplacée, une ligne de journal par champ.
- Liste des assets : Modèle de la fiche, à défaut celui de WerbMap.

### Développement
- Test `tests/test_correspondance.py`.

## [1.2.0] — 2026-10

### Ajouts
- **Thème clair / sombre** (charte §7.5, socle 1.7.1) : bouton 🖥️ / ☀️ / 🌙 du bandeau — **Auto** (suit Windows, par défaut), **Clair**, **Sombre** ; thème reçu du portail WerbSMSI dans le lien d'ouverture. Rien n'est mémorisé ; impression et exports toujours en clair.

### Changements
- Socle 1.7.1 (au lieu de 1.6.0).
- `style.css` : les couleurs écrites en dur passent en variables. Variables communes complétées (`--navy-fond` pour le bandeau et le bouton principal, `--info-bg`, `--th`, `--champ`) ; variables propres au module avec leur valeur sombre : onglets de zone et de baie, survol des listes, port bloqué, rubriques, encadrés, voile des fenêtres ; notifications sur teintes fixes.
- Repères d'état des interfaces et des ports (en service, réservé, en cours) : couleurs du classeur inchangées dans les deux thèmes, en variables (`--etat-service`, `--etat-reserve`, `--etat-cours`), légende comprise.
- Procédure de sécurisation : les contrôles fait / à faire / sans objet gardent leur couleur en sombre (socle 1.7.1).
- Fenêtres : texte sur la couleur de la carte (lisible en sombre).

### Développement
- Test `tests/test_theme.py` : base d'exemple avec Windows en sombre puis en clair, chaque entrée du menu et la fiche d'un pare-feu sans fond clair ni texte sombre en sombre, contrôle « fait » de la procédure coloré dans les deux thèmes, valeurs claires inchangées, cycle du bouton, impression en clair, rien dans le stockage du navigateur.
- Règle `.logo` inutilisée retirée (le logo vient du socle).

## [1.1.0] — 2026-10

### Ajouts
- **⚙️ Base › Référentiels** : les listes de choix des types de port des switch, des types de port des bandeaux et des types de lien WAN, auparavant écrites dans le code, se modifient dans la base (une valeur par ligne, modifications au journal). Elles alimentent les champs des fiches, la création d'un bandeau et les listes déroulantes des classeurs Excel.
- **Listes de choix du groupe** (charte §5.9, socle 1.6.0) : ces trois listes sont déclarées dans `module.json › listes` et reçoivent les valeurs publiées par le groupe (`groupe:listes`, portail WerbSMSI 1.4.0).
  - Fusion **automatique** à l'ouverture de la base, au rattachement au site, à l'actualisation de l'inventaire et à l'ouverture de l'espace : valeurs ajoutées par le groupe, valeurs propres au site conservées, valeur retirée par le groupe mais employée (ports, bandeaux, fiches pare-feu) conservée et signalée ⚠ avec son nombre d'emplois.
  - Valeurs 🏢 du groupe affichées à part, **non modifiables** ; la zone de saisie ne contient que les valeurs 📍 propres au site ; une liste ne peut pas être vidée.
  - **Remplacements proposés** (valeur renommée par le groupe, autre écriture d'une valeur du groupe) : bouton *Remplacer*, emploi par emploi au journal.
  - Copie des valeurs du groupe gardée dans la base (`data.listesGroupe`) pour travailler sans l'espace.

### Développement
- `socle.js` 1.6.0 de la charte WerbSMSI.
- Test `tests/test_listes.py`.

## [1.0.0] — 2026-10

Première version, module **Inventaires ICS** au niveau site, d'après le classeur « Fiche configuration asset ».

### Ajouts
- **Assets par type et par zone** : menu Pare-feu, Switch, Brassage, Autres assets ; onglets par zone publiée par WerbMap (« Sans zone » en dernier) ; tableau TAG, libellé, emplacement, marque, modèle, avancement de la fiche et de la sécurisation. Catégorie déduite du type WerbMap, modifiable fiche par fiche. Assets hors inventaire.
- **Fiche pare-feu** : informations générales, accès WAN, interfaces et VLAN (masque déduit du CIDR, génération Ethernet 1…N), autres infos, filtrage URL.
- **Fiche switch** : interface d'administration, VLAN, ports (génération d'après le nombre de ports RJ45 et SFP, ports bloqués par défaut), guide et annexes.
- **Procédure de configuration et de sécurisation** (23 points en 8 étapes) pour les pare-feu et les switch : fait, à faire, non applicable, valeur ou commentaire.
- **Fiche générique** des autres actifs réseau.
- **Brassage** : onglets par baie (coffrets WerbMap et baies saisies), bandeaux RJ45 et fibre, raccordement port par port.
- **Saisie Excel** : un classeur par type (modèle de saisie ou export des fiches), feuille « Mode d'emploi », listes déroulantes ; import avec rapport (créations, mises à jour, rejets motivés, avertissements, CSV) en mode « compléter » ou « remplacer les tableaux ».
- **Impression / PDF** d'une fiche, des fiches d'un onglet de zone, d'un bandeau ou d'une baie.
- **Fiches orphelines** : la fiche d'un actif retiré de WerbMap est conservée avec la dernière identité connue.
- Tableau de bord (par type, par zone, points d'attention), journal, intégration WerbSMSI (rattachement au site, chargement de l'inventaire depuis l'espace ou d'un fichier de publication), ouverture depuis le portail, base d'exemple fictive LYON.

### Développement
- `xlsx.js` : lecture et écriture `.xlsx` sans bibliothèque.
- `tests/test_parcours.py` (Playwright, Edge) : 43 contrôles.

### Format de données
- `WERBASSETS`, schéma 1.

---

WerbAssets — Développé par @WerbHat
