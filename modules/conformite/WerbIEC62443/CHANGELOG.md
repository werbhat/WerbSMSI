# Changelog — WerbIEC62443 (ex-WerbTools_IEC62443)

Toutes les évolutions notables de WerbIEC62443 sont consignées ici.
Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), numérotation [SemVer](https://semver.org/lang/fr/).




## [1.26.1] — 2026-12

### Modifié
- **Socle 1.26.0 et guides 1.5.0** : images en Base64 affichées dans les guides et les textes Markdown (figure ou image en ligne ; une image externe en https reste un lien) ; éditeur Markdown commun prêt pour les images (🖼 Image, collage, glisser-déposer, jetons courts). Aucun changement dans la base ni dans les échanges.

## [1.26.0] — 2026-12

### Ajouts
- **Repères dans les tables (socle 1.25.0)** : dans toutes les listes, la ligne sélectionnée (clic ou saisie) est teintée sur toute sa largeur avec un liseré à gauche et le reste après chaque modification ; les flèches ↑ ↓ passent à la ligne précédente ou suivante (hors saisie dans un champ) ; lignes cochées et survol légèrement teintés ; l'en-tête reste visible au défilement vertical ; la case à cocher et la colonne d'identification restent visibles au défilement horizontal, et 📌 dans un en-tête fige les colonnes jusqu'à celle-ci (réglage de la session). Rien à l'impression.

## [1.25.0] — 2026-12

### Ajouts
- **Rangement automatique de la base (socle 1.23.0)** : au premier enregistrement d'une base rattachée à l'espace WerbSMSI, le module propose de la ranger à sa place — dossier de sa rubrique au groupe ou sur le site, nom normalisé comme « Créer les bases » du portail, jamais d'écrasement (suffixe _2, _3…) — puis la déclare dans `werbsmsi.site.json` ou `werbsmsi.groupe.json` (relu juste avant l'écriture). « Choisir un autre emplacement » ouvre le sélecteur dans le bon dossier.

## [1.24.0] — 2026-12

### Modifié
- **Socle 1.21.0 — base d'origine des publications** : chaque élément publié porte `base`, le chemin dans l'espace de la base qui l'a publié ; le portail écarte un élément dont la base a disparu ou a été renommée, et son outil « Nettoyage de l'espace » le retire après sauvegarde.
- **Veille des publications (socle 1.21.0)** : au changement de page, au retour sur l'onglet et chaque minute (au plus toutes les 20 s), le module vérifie, sans les lire, si les publications de l'espace ont changé ; si oui, il relit ce qu'il reçoit et redessine la page (pas pendant une saisie). Plus besoin de rouvrir la base pour voir une publication d'un autre module.

### Ajouts
- **Documents du SMSI (WerbCyberDoc)** dans la fiche d'une exigence (lot 5, `groupe:documents`, copie gardée dans le projet) : politiques, procédures et standards cités par leur identifiant ; les *Documents projet* restent pour les documents propres au projet.

## [1.23.0] — 2026-12

### Modifié
- **Bandeau allégé (socle 1.20.0)** : titre 18 px, puce du site entière (fichier, version et état d'enregistrement dans son infobulle), à droite le verrou au-dessus de l'utilisateur, puis seulement 💾 Enregistrer (en couleur, avec le nombre de modifications, tant que la base n'est pas enregistrée), 🖨 PDF, ⏏ Fermer et le bouton du thème. La ligne d'information grise disparaît ; sous 1400 px, icônes seules.
- **Page « Fichier et échanges »** (menu Administration) : fichier, version, modifications en cours, et les actions sorties du bandeau (Ouvrir, Enregistrer sous, Import / Export Excel…).
- **Versions vN.x** : 💾 Enregistrer propose une **révision vN.x** (modifications faites à un autre moment de la journée) ou une **nouvelle version vN+1**, avec un commentaire facultatif ; **Ctrl+S** enregistre directement une révision. Chaque ligne du journal porte sa version ; une base existante démarre en v1.
- **Page « Journal »** commune : filtres (version, action, recherche), versions condensées (une ligne par version, clic = filtre), puis modifications détaillées par 50 lignes. Menu Administration dans l'ordre Intégration WerbSMSI, Fichier et échanges, référentiels, Journal.
- « Journal des modifications » devient « Journal » ; le commentaire de version n'est plus obligatoire ; le fichier garde désormais la version de chaque ligne du journal. Purger, Import et Export Excel sont sur la page Fichier et échanges.

## [1.22.2] — 2026-12

### Modifié
- **Bandeau sur le modèle WerbMap** (socle 1.18.0) : tout sur une ligne — logo, ☰, icône et nom du module, puce jaune du site (« 🏭 LYON » ou « 🏢 Groupe »), puis ligne d'information grise « 📁 fichier · version · 👤 utilisateur · ● Non enregistré / ✓ Enregistré » (nom de la base en infobulle du fichier). Les pastilles « Site … », « Groupe » et l'état d'enregistrement de l'ancien bandeau sont remplacées.

## [1.22.1] — 2026-12

### Modifié
- **Campagne d'audit affichée** : bandeau « Campagne d'audit : <année> <libellé> » en tête du tableau de bord, des exigences, de la matrice d'allocation et du plan de traitement, avec un lien « Changer de campagne » ; absent de la page Campagnes.

## [1.22.0] — 2026-12

### Ajouté
- **Campagnes d'audit** (Exigences › Campagnes d'audit) : une campagne par année ; la reprise pour l'année suivante recopie les statuts de la matrice (marqués **à revoir**, confirmables d'un clic, la marque disparaît au changement de statut) et les actions ouvertes ; campagnes passées réouvrables ; vignettes au tableau de bord et comparaison par zone. Un projet existant devient la campagne de son année.
- **Versions du projet** : chaque enregistrement (Ctrl+S compris) crée une version numérotée avec un commentaire obligatoire, affichée en tête du journal des modifications ; l'historique documentaire de « Informations et versions » reste inchangé.

## [1.21.3] — 2026-12

### Modifié
- **Nom du site ouvert dans le bandeau** : puce sombre cerclée de jaune, texte **jaune vif** gras (contraste supérieur à 8:1), lisible en thème clair comme en thème sombre (le bandeau reste bleu nuit dans les deux). Socle 1.17.1.

## [1.21.2] — 2026-12

### Corrigé
- Bandeau : le nom du projet est affiché en puce sous le titre (identifiant `tb-base`, comme les autres modules) et les boutons sont poussés à droite.

## [1.21.1] — 2026-12

### Modifié
- Guide approfondi : titres des cinq fascicules raccourcis et distincts (« Les enjeux de l'IEC 62443 », « Programme de sécurité et prestataires », « Zones et conduits (3-2) », « Exigences du système (3-3) », « Produits et cas pratique ») pour rester lisibles dans le menu ❓ Aide.

## [1.21.0] — 2026-12

### Ajouté
- **Guide approfondi de l'IEC 62443 en cinq fascicules** pour accompagner un novice jusqu'au détail des exigences : 1. enjeux, vocabulaire, plan de la série et concepts de la partie 1-1 ; 2. programme de sécurité (2-1, éditions 2010 et 2024), correctifs (2-3), prestataires et niveaux de maturité (2-4), technologies (3-1) ; 3. analyse de risques de la partie 3-2 (ZCR 1 à 7, zones, conduits, SL-T, spécification des exigences) ; 4. les 7 exigences fondamentales, les 51 exigences système et les 49 renforcements de la partie 3-3, avec leur niveau d'entrée ; 5. développement sécurisé (4-1, 47 exigences), exigences des composants (4-2), certifications, règlement européen sur la cyber-résilience, cas pratique complet, questionnaire et glossaire. Trois schémas (plan de la série, zones et conduits, SL-T / SL-C / SL-A).
- Les fascicules s'appuient sur les textes des normes de la bibliothèque documentaire de l'auteur et sur des sources publiques (ISA, IEC, ANSSI, synthèses techniques) ; les exigences sont reformulées, jamais recopiées.

## [1.20.0] — 2026-12

### Ajouté
- Guides à **niveaux de lecture** (composant des guides 1.4.0, socle 1.17.0) : sélecteur 🌱 Découverte / 🧭 Pratique / 🛡️ Expert, zones « En termes simples », « Aller plus loin » et « Pour les experts » repliables selon le niveau, niveau repris du parcours choisi dans le portail.

## [1.19.5] — 2026-12

### Modifié
- Bandeau : Bandeau harmonisé entre les 17 modules (audit) : une seule ligne de 62 px, même fond bleu, titre 15 px gras, nom du site en puce sous le titre (tronquée avec infobulle), boutons 13 px dont les libellés sont masqués sous 1700 px de large (socle 1.16.0).

## [1.19.4] — 2026-12

### Modifié
- Bandeau : nom du site ouvert plus lisible dans le bandeau (puce claire, texte blanc gras de 15 px) (socle 1.16.0).

## [1.19.3] — 2026-12

### Corrigé
- Saisie d'une date au clavier corrigée : le champ calendrier ne réaffiche plus la page dès le premier chiffre de l'année (socle 1.16.0).

## [1.19.2] — 2026-12

### Corrigé
- Ralentissement des tables à beaucoup de lignes (performance : hauteur des zones de texte ajustée par lots (une seule mise en page) ; les champs de texte restent des champs d'une ligne tant que la largeur de la colonne n'est pas réglée).

## [1.19.1] — 2026-12

### Corrigé
- Socle 1.16.0 : la zone de texte d'une colonne réglée suit exactement la largeur de la colonne (largeur relative au lieu de pixels).

## [1.19.0] — 2026-12

### Modifié
- Socle 1.16.0 : dans une colonne dont on règle la largeur, le texte des champs passe sur plusieurs lignes (socle 1.16.0 : conversion automatique des champs de texte en zones extensibles, Entrée valide, Maj+Entrée retour à la ligne).

## [1.18.2] — 2026-12

### Modifié
- **Nouveau logo WerbHat** dans le bandeau et les documents du module (socle de la charte : image intégrée, hors ligne).

## [1.18.1] — 2026-12

### Modifié
- **Nouvelle base non rattachée à un espace : ouverture sur Intégration WerbSMSI** (et non plus sur « Informations et versions »), comme WerbExploitation, WerbPresta, WerbRGPD, WerbRecette, WerbVeille, WerbAssets, WerbCartoSI, WerbPCR, WerbAcademie et WerbEBIOS : choisir l'espace, puis rattacher la base au groupe ou à un site.

## [1.18.0] — 2026-11

### Ajouts
- **Assistant IA optionnel** (socle 1.15.0, charte §5.12) : bouton « 🤖 Demander à l'assistant » quand l'assistant WerbSMSI.AI est déclaré dans l'espace et que sa passerelle prouve son identité ; questions suggérées et démarche guidée selon l'écran, réponse citée affichée en texte, sources, 👍/👎. Contexte transmis limité au module, à l'écran et au site de la base (aucune donnée de la base). **Sans déclaration, rien n'est affiché et aucune requête n'est émise.**

### Développement
- Socle 1.15.0 ; CSP : `connect-src` limité aux deux adresses de l'assistant (charte §1, §7).

## [1.17.0] — 2026-11

### Modifications
- **Comptes de l'espace** (socle 1.14.0, charte §5.11) : quand le module ouvre un espace qui a des comptes, le ticket transmis par le portail est vérifié ; sans ticket, une fenêtre de connexion s'affiche. Le compte connecté signe le journal et les publications. Une base d'un site sur lequel le compte n'est pas Éditeur s'ouvre en lecture seule (bandeau « Lecture seule · compte … ») ; une publication sans ce rôle est refusée. Hors espace, l'identification reste le nom seul.

### Développement
- Socle 1.14.0 ; tests : espace de démonstration copié sans ses comptes (identification par le nom), socle 1.14.0.

## [1.16.0] — 2026-11

### Ajouts — catalogue des sources publiques du groupe
Le portail WerbSMSI 1.19.0 publie le tableau principal des sources publiques du groupe (`groupe:sourcesPubliques`, ⚙️ Administration › Sources publiques). Espace ouvert :
- **📚 Depuis le catalogue du groupe**, dans la bibliothèque **Sources publiques** et dans la fiche de chaque exigence : recherche, filtre par référentiel, sources retirées ou remplacées masquées par défaut, sources déjà présentes signalées ; la source reprise garde son identifiant de catalogue et, depuis une fiche, y est liée.
- État de chaque source reprise : **à jour**, **modifiée au catalogue** (avec **⟳ Mettre à jour** : titre, éditeur, édition, adresse, type), **remplacée par …**, **retirée du catalogue**, **absente du catalogue**.
- **🔗 Rattacher au catalogue** : les sources du projet dont l'adresse figure au catalogue reçoivent leur identifiant de catalogue.
- **📤 Exporter pour le catalogue du groupe** : fichier JSON au format du portail, à importer dans ⚙️ Administration › Sources publiques.

## [1.15.0] — 2026-11

### Ajouts — données des autres modules du site
Projet rattaché à un site et espace ouvert : WerbIEC62443 lit, en lecture seule, les publications du site de **WerbMap** (`site:actifs`, `site:si`, `site:vlans`, `site:flux`), **WerbCartoSI** (`site:cartographies`), **WerbExploitation** (`site:sauvegardes`, `site:plm`, `site:inventaires`, `site:fluxRealises`) et **WerbPresta** (`site:evaluationsPrestataires`). Rattachement aux zones du projet par l'identifiant de zone des actifs de WerbMap ; sauvegardes, obsolescence et inventaires par le TAG des actifs ; prestataires par leurs actifs, SI et zones.
- Nouvelle vue **🧱 Périmètre › Données des modules** : sources (date de publication, volumes), **constats**, données par zone.
- **Zones et conduits** : carte « Données des modules » par zone (actifs, VLAN, SI, flux, sauvegardes, produits suivis, inventaires, prestataires et leurs constats) ; **📋 Composants depuis WerbMap** remplit la description des composants de la zone.
- **Exigences** : carte **🔗 Éléments de preuve proposés** pour SR 1.13 (accès distants des prestataires), SR 5.1 (VLAN, conduits, schémas de zones et de réseau), SR 5.2 (matrice de flux, filtrage, justifications, ouvertures réalisées, schéma des flux), SR 7.3 (sauvegardes), SR 7.4 (tests de restauration, plan de reprise), SR 7.8 (inventaire, postes inventoriés, obsolescence, cartographie) ; **📋 Reprendre** ajoute l'élément, daté et sourcé, à la référence libre des preuves de la ligne (sans doublon, aucun statut modifié).
- **Prestataires** : évaluations WerbPresta (score, écarts ouverts et en retard, certifications, accès distant, zones, prochaine revue), rapprochées des prestataires du projet par leur raison sociale ; **+ Ajouter** crée le prestataire (rôle 62443-2-4 déduit du type).
- **Contrôle qualité** du tableau de bord : flux entre zones sans conduit déclaré, flux autorisés sans justification, actifs dans une zone absente du projet, restauration non testée ou testée il y a plus d'un an, composants hors support ou en fin de support, prestataires avec écarts ou accès distant non évalué, schémas d'architecture à revoir ou absents.
- Ouverture depuis le portail : l'espace est relu aussitôt, les données des modules sont disponibles sans ⟳.

### Développement
- Citations des catégories de schémas de WerbCartoSI (`EX-…`) déclarées dans la table des exigences de la charte (`charte/exigences/usages.json`).
- Composant **guides.js 1.3.0** de la charte.

## [1.14.0] — 2026-11

### Modifications
- **Nommage des fichiers exportés** (socle 1.12.0, charte §7.8) : les rapports, classeurs, documents, CSV et PDF produits par le module commencent par le code du groupe et celui du site, « SIGLE-SITE_ » (« SIGLE_ » pour une base du groupe), par exemple `GDI-LYON_…` ; les codes déjà présents dans le nom ne sont pas répétés. Les fichiers de base gardent leur nom ; hors espace (sigle inconnu), les noms ne changent pas.

### Développement
- Socle 1.12.0 (`WerbSocle.nommage` : `contexte`, `fichier`, `nomSite`, `libelleSite`, `nomGroupe`).

## [1.13.0] — 2026-11

### Modifications
- **Ouverture directe de la base demandée par le portail** (socle 1.11.0, charte §5.5) : ouvert depuis la puce d'une base du portail WerbSMSI, l'espace étant chargé dans le portail (🔗 Raccourcis), le module ouvre la base aussitôt, sans le bouton « 📂 Ouvrir … ». Si l'espace n'est pas accessible sans fenêtre (raccourci désactivé, autorisation d'Edge à donner), le bouton reste proposé comme avant.

### Développement
- Socle 1.11.0 (`WerbSocle.lien.ouvrirSansClic()`).

## [1.12.0] — 2026-11

### Modifications
- **Identification unique depuis le portail** (socle 1.10.0, charte §5.5) : ouvert depuis le portail WerbSMSI 1.16.0 (bouton *Ouvrir* ou puce d'une base), le module reprend le nom saisi une fois dans le portail ; l'écran « Votre nom » ne s'affiche plus, le journal, les publications et le verrou de la base reçoivent ce nom. Ouvert seul, le module demande le nom comme avant.

### Développement
- Socle 1.10.0 (`WerbSocle.lien.utilisateur()`, nom transmis dans le lien `#werbsmsi=…`, champ `u`).

## [1.11.0] — 2026-10

### Changements
- **Cahier d'exigences** : le paragraphe d'objet précise que les exigences envers l'organisation et les pratiques du prestataire (IEC 62443-2-4, NIS2) font l'objet d'un cahier distinct établi avec **WerbPresta** ; les deux documents se complètent (décision d'octobre 2026).

## [1.10.0] — 2026-10

### Changements
- **Renommé WerbIEC62443** (ex-WerbTools_IEC62443), sur le modèle de WerbNIS2 : produit `WerbIEC62443`, identifiant `werbiec62443` (`idsAnciens` : `werbtools-iec62443`), format `WERBIEC62443`, bases `.werbiec62443.json` (`donnees.extensionsLues` : `.werbtools-iec62443.json`), livrable `application/WerbIEC62443.html`, dépôt `WerbIEC62443`.
- **Compatibilité** : un projet à l'ancien format (`WERBTOOLS-IEC62443`, ajouté à `formatsLus`) s'ouvre et s'enregistre au nouveau ; à la première publication, `publications/werbtools-iec62443.json` du site est repris dans `werbiec62443.json` sans écraser les autres projets du site, puis vidé (`remplacePar`) pour éviter un conflit de propriétaire.
- Socle 1.9.0 (au lieu de 1.8.0).

### Ajouts
- **Sélection multiple et archivage** (TRV-4, charte §7.7) dans le plan de traitement et les prestataires (sélection, archivage, suppression), les zones et conduits (chercher / remplacer) ; largeurs aussi dans les documents et les sources (le référentiel, normatif, n'a pas ces outils) : case par ligne, « tout sélectionner », barre **🗄 Archiver**, **♻ Désarchiver**, **🗑 Supprimer**, **✕ Désélectionner**. Une ligne archivée est déplacée dans la réserve de la base (`archives`, date et auteur) : hors indicateurs, compteur du menu, publication au site (`site:prestataires`, synthèse), cahier et exports ; son identifiant n'est jamais réattribué. Un prestataire archivé reste dans les lignes de matrice qui le citent (proposé « (archivé) ») ; un prestataire supprimé en est retiré.
- **Chercher / remplacer** (TRV-5) : colonne de texte libre choisie (ou toutes), aperçu avant d'appliquer ; identifiants, listes de choix et dates exclus.
- **Largeur des colonnes à la souris** (TRV-6) : poignée au bord des en-têtes, double-clic pour la largeur automatique ; largeurs enregistrées dans la base (`largeurs`), « ↔ Largeurs par défaut ».

### Développement
- Tests `tests/test_tables.py` et `tests/test_renommage.py`.

## [1.9.0] — 2026-10

### Ajouts
- **Bandeau commun** (charte §7.6, socle 1.8.0, TRV-7) : **☰** à droite du logo masque ou réaffiche le menu latéral (le contenu prend toute la largeur) ; boutons avec icône **📂 Ouvrir**, **💾 Enregistrer**, **📑 Enregistrer sous…**, **📥 Import Excel** (désactivé en lecture seule), **📊 Export Excel** (classeur complet du projet, réimportable ; nommé `<projet>_WerbTools_IEC62443_<date>.xlsx`), **🖨 PDF** (impression de la page affichée ou enregistrement en PDF par le navigateur), **⏏ Fermer**, et **🧹 Purger** (propre au module). Sous 1280 px de large, seules les icônes restent (libellé en infobulle).

### Changements
- Socle 1.8.0 (au lieu de 1.7.1).
- Export Excel : fichier nommé `<projet>_WerbTools_IEC62443_<date>.xlsx` (au lieu de `<projet>_export_<date>.xlsx`).

### Développement
- Test `tests/test_bandeau.py` ; `tests/test_theme.py` : socle 1.8.0.

## [1.8.0] — 2026-10

### Ajouts
- **Thème clair / sombre** (charte §7.5, socle 1.7.1) : bouton 🖥️ / ☀️ / 🌙 du bandeau — **Auto** (suit Windows, par défaut), **Clair**, **Sombre** ; thème reçu du portail WerbSMSI dans le lien d'ouverture. Rien n'est mémorisé ; impression et exports toujours en clair.

### Changements
- Socle 1.7.1 (au lieu de 1.5.0) et lecteur de guides 1.2.0 (thème sombre du lecteur, charte §7.4).
- `style.css` : les 44 couleurs écrites en dur passent en variables, avec leur valeur sombre : survol, champs désactivés, exigences hors périmètre, étiquettes « à faire », niveaux SL, barres, listes, citations, encadrés, voile et ombre des fenêtres ; bandeau (boutons, pastilles « non enregistré » et « lecture seule ») sur des teintes fixes lisibles dans les deux thèmes. Variables communes complétées (`--navy-fond` pour le bandeau, le bouton principal et le niveau SL actif, `--th`, `--champ`).
- Statuts de conformité (listes colorées) : gardent leur couleur en sombre (socle 1.7.1).
- Fenêtres : texte sur la couleur de la carte (lisible en sombre). Cahier imprimé et exports inchangés, en clair.

### Développement
- Test `tests/test_theme.py` : projet d'exemple avec Windows en sombre puis en clair, chaque entrée du menu (guides compris) sans fond clair ni texte sombre sur fond sombre, niveau SL actif sous texte blanc, statut conforme coloré dans les deux thèmes, valeurs claires inchangées, cycle du bouton, impression en clair, rien dans le stockage du navigateur.
- Règle `.brand .logo` inutilisée retirée (le logo vient du socle).

## [1.7.0] — 2026-10

### Ajouts
- **Verrou commun des bases** (socle 1.5.0, charte §5.7) : à l'ouverture d'une base déjà ouverte par un collègue, choix entre **lecture seule** et **prise de main** ; bandeau permanent « 🔒 Ouvert par Prénom NOM depuis 14:32 » dans l'en-tête. Le fichier est relu à chaque enregistrement, au retour sur l'onglet et chaque minute : si un collègue a pris la main, le bandeau l'indique et l'enregistrement demande confirmation avant de remplacer son travail. Le verrou est retiré à la fermeture et expire 12 h après le dernier enregistrement.
- Remplace le verrou propre au module (même format : les projets existants sont relus) ; la lecture seule bloque toujours l'édition.

### Développement
- `socle.js` 1.5.0 de la charte WerbSMSI.

## [1.6.0] — 2026-10

### Ajouts
- **🎯 Cadrage › Note de cadrage** (phase 1 du plan de mise en œuvre) : objectifs, objet de l'évaluation et rôle évalué, parties de la norme visées, livrables et critères d'acceptation, périmètre inclus et exclu, interfaces externes, fiche d'identification du système et contraintes (guide *Modèles et registres* §2), RACI prérempli avec les neuf rôles du plan de mise en œuvre, règles de gestion documentaire. Liste d'avancement et approbation tracée au journal ; un cadrage modifié après approbation est signalé « à approuver de nouveau ».
- **✅ Exigences › Plan de traitement** (phase 5) : actions avec exigence, zones, risque associé, priorité P1 à P4, responsable, ressources, échéance, critère de réussite, et les huit états du modèle de plan de traitement. Clôture refusée sans critère de réussite (date et auteur de clôture tracés), abandon refusé sans justification.
- **Proposer les actions des écarts** : une action par exigence requise au statut « Non supporté » sans action existante ; priorité déduite du SL-T le plus élevé des zones en écart, critère repris des preuves attendues, prestataire repris s'il est unique.
- Fiche d'exigence : bloc *Plan de traitement* avec les actions de l'exigence et « + Action pour cette exigence ».
- Tableau de bord : contrôle qualité « Actions du plan de traitement en retard ».
- Excel : onglets **Cadrage**, **RACI** et **Plan_traitement**, à l'export et à l'import.
- **Note de cadrage en Word et en PDF**, depuis *🎯 Cadrage* ou *Imports / exports* : page de garde avec état d'approbation, objectifs, objet de l'évaluation et parties visées, périmètre (zones et conduits), système étudié, contraintes, RACI, gestion documentaire. Même rendu que le cahier d'exigences : modèle Word de l'entreprise (en-tête, pied de page, marges, balises ; `{{PRESTATAIRE}}` vaut « Équipe projet »), numérotation des pages, signature. Référence `<référence>-CADRAGE`.

### Changements
- Fichier projet : nouvelles clés `data.cadrage` et `data.actions`, ajoutées à l'ouverture des projets existants (schéma 2 inchangé).
- Projet d'exemple : cadrage renseigné et trois actions.

### Développement
- Composant `guides.js` 1.1.0 de la charte WerbSMSI (copie conforme) : sous-dossiers et liens relatifs entre guides ; sans effet sur les guides plats du module.
- `tests/test_cadrage_plan.py` : cadrage, plan de traitement, exports Excel, Word et PDF de la note (31 contrôles).

## [1.5.0] — 2026-10

### Ajouts
- **Guides d'accompagnement** dans le menu **❓ Aide** (charte §7.4) : guide de la série IEC 62443, checklist d'audit, plan de mise en œuvre, modèles et registres. Chacun s'affiche en mode lecture : étapes numérotées, sommaire cliquable, tableaux, cases à cocher, document précédent et suivant. Les guides sont aussi présentés sur la page *Guide du module* et sur l'écran d'accueil, sans projet ouvert.
- Accueil : les trois choix (nouveau, ouvrir, exemple) restent dans la largeur de la page.
- Les guides sont les fichiers Markdown du dossier `guides/` du module : les modifier, en ajouter ou en retirer, puis reconstruire (`python sources/build.py`). L'ordre suit le nom des fichiers (`1-…`, `2-…`).

### Développement
- Composant `guides.js` 1.0.0 de la charte WerbSMSI (copie conforme auditée).

## [1.4.0] — 2026-10

### Changements
- **Menu latéral commun WerbSMSI** (socle 1.3.0, `WerbSocle.menu`) : les vues sont rangées en catégories repliables, avec emoji, chevron et titre sur **fond de couleur**, comme dans WerbMap et les autres modules. Le repli vaut pour la session : rien n'est conservé dans le navigateur.
- `socle.js` 1.4.0 de la charte WerbSMSI.
- **Ouverture depuis le portail** : le portail WerbSMSI affiche une puce par site (et pour le groupe) sous chaque module ; un clic ouvre ce module avec un lien vers la base. Un bouton « Ouvrir … » demande alors un dossier (espace, site ou dossier du module, au choix) puis ouvre la base, enregistrée ensuite à sa place. Déclaré par `module.json › ouvertureParLien`.
- Catégories : 📊 Pilotage, ✅ Exigences, 🧱 Périmètre, 📚 Bibliothèque, ⚙️ Projet.

### Ajouts
- **Modèle Word commun de l'espace** (charte §7.2) : bouton « ⇩ Modèle commun de l'espace » qui reprend `SMSI_<SIGLE>/modeles/Modele_entete.docx` ; balises communes `{{ORGANISATION}}` et `{{MODULE}}` ; une balise sans valeur est vidée.
- Menu **❓ Aide › Guide du module** : démarrage, enregistrement et emplacement de la base, intégration WerbSMSI, bon à savoir.
- **Niveau groupe** : un projet peut être rattaché au **groupe** (choix « 🏢 Groupe » dans *Intégration WerbSMSI*) pour un référentiel d'exigences commun, rangé dans `groupe/conformite/`. Il affiche l'état du socle de mesures et ne publie rien : la synthèse de conformité reste un objet de site, les prestataires du groupe appartiennent à WerbGouvernance (un seul propriétaire par objet). `portees` : `["groupe", "site"]`.

### Développement
- Dépôt source reconstitué depuis le paquet 1.3.1 publié (livrable reconstruit identique octet pour octet). Les bibliothèques embarquées sont regroupées dans `sources/vendor/bibliotheques.js` (empreinte contrôlée par `build.py`) ; le référentiel embarqué est `sources/src/referentiel.json`.
- `tests/test_menu.py` (Playwright pour Python, Edge) : menu commun sur le projet d'exemple et absence d'erreur.

## [1.3.1] — 2026-10

### Corrections
- Import des zones publiées par WerbMap : une zone **sans SL-T** n'est plus importée au niveau SL 1 par défaut, ce qui faussait l'exigibilité des exigences. Elle est signalée (« SL-T non défini : ignorée ») et écartée, avec les conduits qui la concernent ; l'import est tracé au journal avec la liste des zones ignorées.

### Changements
- `socle.js` 1.2.0 de la charte WerbSMSI (publication d'objets uniques, sans effet sur ce module).
- Test de parcours : 30 contrôles (zone sans SL-T, version lue dans `module.json`).

## [1.3.0] — 2026-10

Intégration à l'environnement WerbSMSI (charte 1.0), module **Conformité & exigences** au niveau site.

### Ajouts
- Écran **Intégration WerbSMSI** : choix de l'espace `SMSI_<GROUPE>`, rattachement du projet à un site, import des zones et conduits publiés par WerbMap, état du socle de mesures du groupe, bouton **Publier**.
- Publication dans `sites/<CODE>/publications/werbtools-iec62443.json` : prestataires (identifiant, nom, rôle) et synthèse de conformité (taux, compteurs, mesures du socle non appliquées). Seuls les objets du projet publié sont remplacés.
- Indicateur « Site » dans la barre supérieure pour un projet rattaché.
- `module.json`, `CHANGELOG.md`, `SECURITY.md` ; `socle.js` 1.0.0 de la charte WerbSMSI.
- Test de parcours `tests/test_parcours.py` (Playwright pour Python, Edge installé) : 28 contrôles.

### Changements
- Assemblage en **Python seul** : `sources/build.py` n'utilise plus Node.js, npm ni esbuild. Les bibliothèques sont les fichiers officiels figés dans `sources/vendor/`, vérifiés par SHA-256 à chaque assemblage. Le livrable passe de 0,85 à 1,6 Mo (docx n'est plus minifié).
- Le livrable est produit directement dans `application/`, et le projet d'exemple dans `exemples/`.
- `outils_python/` devient `outils/`. L'empreinte est publiée dans `WerbTools_IEC62443.sha256`.
- `meta generator` du livrable porte la version.
- Tous les fichiers sources portent l'en-tête de signature.
- `tests/audit_signature.py` utilise les chemins du dépôt.

### Sécurité
- CSP : `'unsafe-eval'` retiré. Les exports Word, Excel et modèle d'entreprise sont vérifiés sans.
- La purge ne vide plus tout le stockage du navigateur (`localStorage.clear()`, toutes les bases IndexedDB, tous les caches) : elle ne touche que les clés `werb.werbtools-iec62443.`. En `file://`, l'ancienne purge effaçait les données des autres outils ouverts dans le même navigateur.

### Format de données
- **Schéma 2** : enveloppe WerbSMSI (`famille`, `meta`, `verrou`, `journal`, contenu sous `data`). Le journal utilise `date`, `par`, `action`, `objet`, `detail`.
- `meta.portee`, `meta.site`, `meta.groupeId` pour un projet rattaché à un site.
- Les projets au schéma 1 et au format `IEC62443-EXIGENCES` restent lisibles et sont convertis au premier enregistrement.

### Suppressions
- `sources/package.json` et les tests Node.js (`tests/*.mjs`), remplacés par `tests/test_parcours.py`.

## [1.2.0] — 2026-09

### Ajouts
- Renommage en **WerbTools_IEC62443** ; identité centralisée dans `signature.js` ; signature dans tous les exports (Word, PDF, Excel, fichier projet) et dans leurs propriétés ; page *À propos* ; audit de signature automatisé.

### Format de données
- Nouveau format de fichier projet `WERBTOOLS-IEC62443` ; les anciens projets restent lisibles.

## [1.1.0] — 2026-08

### Ajouts
- Modèle Word d'entreprise (en-tête, pied de page, marges, styles, balises) ; export PDF ; signature @WerbHat.

## [1.0.0] — 2026-08

### Ajouts
- Application HTML autonome : fiches détaillées, sources publiques, registre des documents avec empreinte, verrou multi-utilisateur, journal, exports Word et Excel.

## [0.1] — 2026-07

### Ajouts
- Classeur Excel et générateur Word en Python.

---

WerbTools_IEC62443 — Développé par @WerbHat
