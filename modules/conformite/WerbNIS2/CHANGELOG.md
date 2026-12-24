# Changelog — WerbNIS2

Toutes les évolutions notables de WerbNIS2 sont consignées ici.
Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), numérotation [SemVer](https://semver.org/lang/fr/).







## [1.26.0] — 2026-12

### Ajouts
- **Rapport d'audit en Word** (bouton 📄 Word à côté de « Imprimer / PDF ») pour le format affiché, Complet ou Direction : mêmes sections dans le même ordre, titres en styles Titre 1 / Titre 2 (sommaire Word possible), tableaux Word réels aux largeurs du rapport, couleurs du rapport imprimé (pastilles de cotation, couverture colorée, barres de répartition, liseré des constats, badges, échéances dépassées en rouge), page de garde suivie d'un saut de page. Sans modèle : classification en tête de chaque page ; ligne de confidentialité, signature du module et « Page n / N » en pied.
- **Modèle Word de l'entreprise** (Intégration WerbSMSI › Modèle de l'entreprise, charte §7.2) : modèle commun de l'espace (`modeles/Modele_entete.docx`, déposé par le portail) ou fichier .docx / .dotx, gardé dans la base. Il fournit l'en-tête (logo compris), le pied, les marges et les styles ; balises remplies : TITRE (Rapport d'audit NIS2), REFERENCE (référence de l'audit), VERSION (version du rapport), DATE (édition), CLASSIFICATION, ORGANISATION (raison sociale), SITE, PROJET (campagne), MOA (dirigeant exécutif), PRESTATAIRE (auditeurs), MODULE (WerbNIS2 et sa version). La ligne de confidentialité est ajoutée en tête du pied de page du modèle.
- **Mention de confidentialité légale** : encadré sur la page de garde (texte par défaut : document confidentiel, secret des affaires, articles L. 151-1 et suivants du Code de commerce) et ligne en pied de chaque page (impression, PDF et Word). Les deux textes sont modifiables par campagne dans la carte Audit, avec « ↺ Texte par défaut ». Le texte n'est pas un avis juridique : à faire relire si le rapport sort de l'entreprise.

### Modifié
- **Classification** : liste fermée, la même que le dossier d'audit du portail (Diffusion restreinte, Confidentiel, Usage interne) ; une ancienne valeur libre reste proposée.
- Socle 1.26.0 et guides 1.5.0 (images en Base64 dans les textes Markdown) ; bibliothèques JSZip et docx embarquées.

### Corrigé
- **Format Direction** : sections numérotées 1 à 5 (elles reprenaient les numéros du format Complet : 1, 2, 6, 7, 13).

## [1.25.0] — 2026-12

### Ajouts
- **Repères dans les tables (socle 1.25.0)** : dans toutes les listes, la ligne sélectionnée (clic ou saisie) est teintée sur toute sa largeur avec un liseré à gauche et le reste après chaque modification ; les flèches ↑ ↓ passent à la ligne précédente ou suivante (hors saisie dans un champ) ; lignes cochées et survol légèrement teintés ; l'en-tête reste visible au défilement vertical ; la case à cocher et la colonne d'identification restent visibles au défilement horizontal, et 📌 dans un en-tête fige les colonnes jusqu'à celle-ci (réglage de la session). Rien à l'impression.

## [1.24.0] — 2026-12

### Ajouts
- **Rapport d'audit refondu** : page de garde (titre, entité, référence, version du rapport, campagne, période, auditeurs, bandeau de classification) ; synthèse avec légende de l'échelle de cotation ; entité et assujettissement ; **gouvernance et contacts** (dirigeant exécutif et personne qui le conseille, point de contact ANSSI et ses coordonnées, responsable de la sécurité numérique, organisation de la sécurité) ; **périmètre réglementé (entité) et périmètre audité (campagne) côte à côte** ; objet, méthode et limites de l'audit ; synthèse par les **20 objectifs** (couverture, état actuel, reste à faire) ; couverture par rubrique colorée avec barre de répartition ; **évolution** depuis la campagne précédente (couverture par rubrique, cotes améliorées et dégradées) ; constats triés par gravité avec un liseré de la couleur de leur cote et leur action, ou « sans action » ; plan d'actions avec statut coloré et échéances dépassées en rouge ; **preuves reçues** (formations, cartographies, sauvegardes, documents WerbCyberDoc cités) ; **visa** ; annexes (méthode et échelle de cotation, glossaire, grille complète en option).
- **Deux formats** : *Complet* et *Direction* (garde, synthèse, entité, objectifs, écarts prioritaires — NC puis mesures réservées aux entités essentielles —, visa).
- **Audit de la campagne** (Entité et site) : nouvelles cartes *Périmètre audité et méthode* (lieux et sites visités, systèmes et activités audités, méthode, personnes rencontrées, documents examinés, limites et réserves) et *Visa du rapport* (rédigé, relu, approuvé, avec dates), version du rapport ; champs internes au module, gardés par campagne, anciennes bases compatibles.

### Modifié
- **Socle 1.24.0** (éditeur Markdown commun, suppression limitée aux fiches proposées de `groupe/documents/_a_valider/`).

### Corrigé
- **Couleurs perdues à l'impression** : pastilles de cotation et barres sortaient blanc sur blanc (fonds supprimés par le navigateur) ; impression en couleur forcée (`print-color-adjust: exact`), palette claire à l'impression même en thème sombre.
- Impression : classification en tête de chaque page, signature du module et « Page n / N » en pied ; bandeau de campagne de l'écran non imprimé.


### Ajouts
- **Rangement automatique de la base (socle 1.23.0)** : au premier enregistrement d'une base rattachée à l'espace WerbSMSI, le module propose de la ranger à sa place — dossier de sa rubrique au groupe ou sur le site, nom normalisé comme « Créer les bases » du portail, jamais d'écrasement (suffixe _2, _3…) — puis la déclare dans `werbsmsi.site.json` ou `werbsmsi.groupe.json` (relu juste avant l'écriture). « Choisir un autre emplacement » ouvre le sélecteur dans le bon dossier.

## [1.22.0] — 2026-12

### Modifié
- **Socle 1.21.0 — base d'origine des publications** : chaque élément publié porte `base`, le chemin dans l'espace de la base qui l'a publié ; le portail écarte un élément dont la base a disparu ou a été renommée, et son outil « Nettoyage de l'espace » le retire après sauvegarde.
- **Veille des publications (socle 1.21.0)** : au changement de page, au retour sur l'onglet et chaque minute (au plus toutes les 20 s), le module vérifie, sans les lire, si les publications de l'espace ont changé ; si oui, il relit ce qu'il reçoit et redessine la page (pas pendant une saisie). Plus besoin de rouvrir la base pour voir une publication d'un autre module.

### Ajouts
- **Synthèse NIS2 du groupe** (`groupe:syntheseNis2`) : la base du groupe publie, avec le statut NIS2, la synthèse de son propre audit (couverture, compteurs par cotation et par objectif, actions — ni commentaire, ni preuve) ; le tableau de bord GRC du portail l'affiche dans la colonne « Groupe ». Identifiant `NIS2/GROUPE`.
- **Preuves tirées du registre WerbCyberDoc** (lot 5, `groupe:documents`, copie gardée dans la base) : chaque mesure peut citer des politiques, procédures ou documents techniques par leur identifiant, à côté des preuves en texte ; jamais publiées.

## [1.21.0] — 2026-12

### Modifié
- **Bandeau allégé (socle 1.20.0)** : titre 18 px, puce du site entière (fichier, version et état d'enregistrement dans son infobulle), à droite le verrou au-dessus de l'utilisateur, puis seulement 💾 Enregistrer (en couleur, avec le nombre de modifications, tant que la base n'est pas enregistrée), 🖨 PDF, ⏏ Fermer et le bouton du thème. La ligne d'information grise disparaît ; sous 1400 px, icônes seules.
- **Page « Fichier et échanges »** (menu Administration) : fichier, version, modifications en cours, et les actions sorties du bandeau (Ouvrir, Enregistrer sous, Import / Export Excel…).
- **Versions vN.x** : 💾 Enregistrer propose une **révision vN.x** (modifications faites à un autre moment de la journée) ou une **nouvelle version vN+1**, avec un commentaire facultatif ; **Ctrl+S** enregistre directement une révision. Chaque ligne du journal porte sa version ; une base existante démarre en v1.
- **Page « Journal »** commune : filtres (version, action, recherche), versions condensées (une ligne par version, clic = filtre), puis modifications détaillées par 50 lignes. Menu Administration dans l'ordre Intégration WerbSMSI, Fichier et échanges, référentiels, Journal.
- « Historique » devient « Journal » ; le commentaire de version n'est plus obligatoire ; les versions entières des bases existantes (v1, v2…) sont relues : la suivante est v2.1 ou v3.

## [1.20.0] — 2026-12

### Ajouts
- **Dossier d'audit du portail** (socle 1.19.0) : ouvert depuis 🏢 Groupe › Préparer un audit, le module affiche l'encadré **📎 Dossier d'audit** et envoie au portail, en un clic, ses exports utiles à un audit — grille d'audit de la campagne en cours et base complète (Excel). Les fichiers sont produits par les exports habituels puis envoyés au portail (canal de la page, jeton de la demande) au lieu d'être téléchargés ; le portail les range dans le dossier de la famille de preuves. Rien n'est écrit par le module.

## [1.19.1] — 2026-12

### Modifié
- **Bandeau sur le modèle WerbMap** (socle 1.18.0) : tout sur une ligne — logo, ☰, icône et nom du module, puce jaune du site (« 🏭 LYON » ou « 🏢 Groupe »), puis ligne d'information grise « 📁 fichier · version · 👤 utilisateur · ● Non enregistré / ✓ Enregistré » (nom de la base en infobulle du fichier). Les pastilles « Site … », « Groupe » et l'état d'enregistrement de l'ancien bandeau sont remplacées.

## [1.19.0] — 2026-12

### Ajouté
- **Export d'un audit** (Campagnes d'audit, sur chaque campagne) : **Excel** (grille ID / rubrique / mesure / attendus EI-EE / cotation / commentaire / preuves + mode d'emploi, à faire remplir par un auditeur externe) et **JSON** `WERBNIS2-AUDIT` (échange entre bases de groupe et de site).
- **Import d'un audit** (Excel, JSON `WERBNIS2-AUDIT` ou base WerbNIS2) : mesures et cotations vérifiées (lignes inconnues ignorées et listées, « PL + », « N/A » reconnus) ; destination au choix : **nouvelle campagne** (par défaut), **compléter** la campagne ouverte (mesures non cotées seulement) ou **remplacer** ses cotations ; origine de chaque cotation importée (fichier, date) affichée dans la grille et dans la liste des campagnes.
- **Comparaison de deux campagnes au choix** : couverture par rubrique, puis mesure par mesure (progrès, régressions, nouvellement cotées, plus cotées), filtre et impression ; remplace la comparaison fixe N-1 / N. Guide « Conduire un audit » complété ; test `test_import_comparaison.py`.

## [1.18.1] — 2026-12

### Modifié
- **Campagne d'audit affichée** : bandeau « Campagne d'audit : <année> <libellé> » en tête du tableau de bord, de la couverture, des 20 objectifs, de la grille d'audit, du plan d'actions et du rapport (imprimé avec le rapport), avec un lien « Changer de campagne » ; absent de la page Campagnes.
- **Menu Base** : « Reprise de la grille 2025 » n'est plus proposée que pour une base reprise de l'ancienne grille qui garde des cotations à reporter (l'alerte du tableau de bord suit la même règle).

## [1.18.0] — 2026-12

### Ajouté
- **Campagnes d'audit** (Audit › Campagnes d'audit) : une campagne par année ; « Reprendre la campagne N pour N+1 » recopie cotations, commentaires, preuves et actions ouvertes, chaque mesure reprise étant **à revoir** (filtre dédié, « ✓ Confirmer la cotation », une nouvelle cotation efface la marque) ; campagnes passées consultables et réouvrables ; vignettes au tableau de bord (couverture, écarts, évolution) ; comparaison N-1 / N par rubrique. Une base existante devient la campagne de son année d'évaluation.
- **Versions** : chaque enregistrement crée une version numérotée avec un commentaire obligatoire ; page Historique (versions puis journal).
- **Niveau d'exigence** : statut juridique et niveau retenu séparés. Entité essentielle ou importante : niveau = statut ; non assujettie : démarche volontaire, **EI par défaut** (EE au choix) ; à déterminer : EE, provisoire. La base du groupe publie **`groupe:nis2`** (raison sociale, statut, annexe, secteur, date) ; une base de site en **hérite** ; elle ne garde son propre statut que pour une autre entité juridique (raison sociale différente) avec justification, l'écart étant signalé au tableau de bord.
### Corrigé
- Une entité non assujettie n'était plus évaluée sur les 152 mesures comme une entité essentielle.

## [1.17.1] — 2026-12

### Modifié
- **Nom du site ouvert dans le bandeau** : puce sombre cerclée de jaune, texte **jaune vif** gras (contraste supérieur à 8:1), lisible en thème clair comme en thème sombre (le bandeau reste bleu nuit dans les deux). Socle 1.17.1.

## [1.17.0] — 2026-12

### Ajouté
- Guides à **niveaux de lecture** (composant des guides 1.4.0, socle 1.17.0) : sélecteur 🌱 Découverte / 🧭 Pratique / 🛡️ Expert, zones « En termes simples », « Aller plus loin » et « Pour les experts » repliables selon le niveau, niveau repris du parcours choisi dans le portail.

## [1.16.5] — 2026-12

### Modifié
- Bandeau : Bandeau harmonisé entre les 17 modules (audit) : une seule ligne de 62 px, même fond bleu, titre 15 px gras, nom du site en puce sous le titre (tronquée avec infobulle), boutons 13 px dont les libellés sont masqués sous 1700 px de large (socle 1.16.0).

## [1.16.4] — 2026-12

### Modifié
- Bandeau : nom du site ouvert plus lisible dans le bandeau (puce claire, texte blanc gras de 15 px) (socle 1.16.0).

## [1.16.3] — 2026-12

### Corrigé
- Saisie d'une date au clavier corrigée : le champ calendrier ne réaffiche plus la page dès le premier chiffre de l'année (socle 1.16.0).

## [1.16.2] — 2026-12

### Corrigé
- Ralentissement des tables à beaucoup de lignes (performance : hauteur des zones de texte ajustée par lots (une seule mise en page) ; les champs de texte restent des champs d'une ligne tant que la largeur de la colonne n'est pas réglée).

## [1.16.1] — 2026-12

### Corrigé
- Socle 1.16.0 : la zone de texte d'une colonne réglée suit exactement la largeur de la colonne (largeur relative au lieu de pixels).

## [1.16.0] — 2026-12

### Modifié
- Socle 1.16.0 : dans une colonne dont on règle la largeur, le texte des champs passe sur plusieurs lignes (socle 1.16.0 : conversion automatique des champs de texte en zones extensibles, Entrée valide, Maj+Entrée retour à la ligne).

## [1.15.2] — 2026-12

### Modifié
- **Nouveau logo WerbHat** dans le bandeau et les documents du module (socle de la charte : image intégrée, hors ligne).

## [1.15.1] — 2026-12

### Modifié
- **Nouvelle base non rattachée à un espace : ouverture sur Intégration WerbSMSI** (et non plus sur « Entité et périmètre »), comme WerbExploitation, WerbPresta, WerbRGPD, WerbRecette, WerbVeille, WerbAssets, WerbCartoSI, WerbPCR, WerbAcademie et WerbEBIOS : choisir l'espace, puis rattacher la base au groupe ou à un site.

## [1.15.0] — 2026-11

### Ajouts
- **Assistant IA optionnel** (socle 1.15.0, charte §5.12) : bouton « 🤖 Demander à l'assistant » quand l'assistant WerbSMSI.AI est déclaré dans l'espace et que sa passerelle prouve son identité ; questions suggérées et démarche guidée selon l'écran, réponse citée affichée en texte, sources, 👍/👎. Le contexte transmis se limite au module, à l'écran et au site de la base (aucune donnée de la base). **Sans déclaration, rien n'est affiché et aucune requête n'est émise** : le module fonctionne exactement comme avant.

### Développement
- Socle 1.15.0 ; CSP : `connect-src` limité aux deux adresses de l'assistant (charte §1).

## [1.14.0] — 2026-11

### Modifications
- **Comptes de l'espace** (socle 1.14.0, charte §5.11) : quand le module ouvre un espace qui a des comptes, le ticket transmis par le portail est vérifié ; sans ticket, une fenêtre de connexion s'affiche. Le compte connecté signe le journal et les publications. Une base d'un site sur lequel le compte n'est pas Éditeur s'ouvre en lecture seule (bandeau « Lecture seule · compte … ») ; une publication sans ce rôle est refusée. Hors espace, l'identification reste le nom seul.

### Développement
- Socle 1.14.0 ; tests : espace de démonstration copié sans ses comptes (identification par le nom), socle 1.14.0.

## [1.13.0] — 2026-11

### Ajouts
- **Publication de la synthèse NIS2 du site** (`site:syntheseNis2`, nouvel objet de la charte) : *Intégration WerbSMSI › 📤 Publier*, base de site enregistrée. Contenu : référentiel, statut (EI, EE), couverture ((OK + PL +) / mesures applicables), mesures, applicables, évaluées, compteurs par cotation, couverture et non-conformités par objectif, actions ouvertes et en retard, prochaine échéance, date de la dernière évaluation. Lue par le **tableau de bord GRC** du portail (1.21.0).
- Ne sont jamais publiés : commentaires, preuves, intitulés et responsables des actions. Une base du groupe ne publie rien.

### Choix
- Objet dédié plutôt que `site:syntheseConformite` : cet objet appartient à WerbIEC62443 et la charte n'admet qu'un module propriétaire par objet.

### Développement
- `tests/test_publication.py`.

## [1.12.2] — 2026-11

### Changements
- Le référentiel s'affiche « NIS2 », sans numéro de version : titre de la grille « Grille d'audit NIS2 », libellé « NIS2 (17/03/2026) », À propos, reprise de la grille 2025, guides ; nouvelles bases enregistrées avec `"referentiel": "NIS2"` (les bases existantes s'ouvrent sans changement).

## [1.12.1] — 2026-11

### Changements
- Le référentiel est désormais nommé **NIS2** partout : grille, tableau de bord, rapport, aide, guides, base d'exemple (`"referentiel": "NIS2"`). Les bases déjà enregistrées s'ouvrent sans reprise (seule la présence du champ `referentiel` est contrôlée).
- Titre de la grille : « Grille d'audit NIS2 » ; libellé du référentiel sans l'éditeur.

### Développement
- Outil d'extraction renommé `outils/extraire_nis2.py`, test du référentiel renommé `tests/test_referentiel.py`.

## [1.12.0] — 2026-11

### Modifications
- **Référentiel NIS2** (17/03/2026, document de travail) à la place de la grille 2025 (classeur « Règles et audits NIS2 ») : **20 objectifs de sécurité** (pilier, articles de la directive NIS2, rappel de l'objectif, moyen de s'en prévaloir, justification et risques) et **152 moyens acceptables de conformité** en 28 rubriques, avec leurs identifiants officiels (`1.1-EI/EE`, `5.B.1-EE`…).
- **Attendu d'une EI / d'une EE** pour chaque mesure (colonnes du référentiel NIS2) : étiquettes **EI ✓ / ✗** et **EE ✓ / ✗** ; le **statut** de l'entité fixe les mesures applicables (76 pour une entité importante, 152 pour une entité essentielle) ; une mesure non attendue est grisée, sans cotation et exclue de la couverture. Objectifs 16 à 20 marqués « EE seulement ». Deux mesures dont l'identifiant ne concorde pas avec les colonnes (12.6-EI/EE, 14.5-EE) : la colonne fait foi, signalé (⚠).
- **Filtre d'applicabilité** dans la grille : applicables à l'entité, attendues d'une EI, attendues d'une EE, réservées aux EE, non applicables. Recherche insensible aux ligatures (« coeur » trouve « cœur »).
- **Reprise des bases de la grille 2025** à l'ouverture : 146 points sur 152 reportés sur la mesure NIS2 correspondante (textes appariés un pour un, relus), état des règles sur l'objectif correspondant, actions suivant leur point ; cotations sans correspondance gardées dans **Base › Reprise de la grille 2025** (à reporter, « Marquer comme traité »), exportées en Excel ; reprise tracée au journal.
- Éléments de preuve reçus (WerbCartoSI, WerbExploitation, WerbAcademie) rattachés aux mesures NIS2 équivalentes (5.A.1, 7.A.x, 13.1 à 13.3, 4.2, 2.A.1, 15.1…).
- Export Excel : rubrique, « Attendu d'une EI / d'une EE », applicabilité ; feuille **Objectifs** (pilier, entités, articles NIS2).
- Base d'exemple : entité importante, objectifs 1 à 12 audités, 13 à 15 planifiés.

### Développement
- `outils/extraire_nis2.py` (PDF du référentiel NIS2 → `referentiel.js` : objectifs, rubriques, mesures ; lignes de tableau délimitées par les filets) et `outils/migration_grille2025.json` ; schéma de données **2** ; test `tests/test_referentiel.py`.

## [1.11.0] — 2026-11

### Modifications
- **Nommage des fichiers exportés** (socle 1.12.0, charte §7.8) : les rapports, classeurs, documents, CSV et PDF produits par le module commencent par le code du groupe et celui du site, « SIGLE-SITE_ » (« SIGLE_ » pour une base du groupe), par exemple `GDI-LYON_…` ; les codes déjà présents dans le nom ne sont pas répétés. Les fichiers de base gardent leur nom ; hors espace (sigle inconnu), les noms ne changent pas. Titres (page, classeur, rapport Word, feuille Informations) : **nom du site** plutôt que son code.

### Développement
- Socle 1.12.0 (`WerbSocle.nommage` : `contexte`, `fichier`, `nomSite`, `libelleSite`, `nomGroupe`).

## [1.10.0] — 2026-11

### Modifications
- **Ouverture directe de la base demandée par le portail** (socle 1.11.0, charte §5.5) : ouvert depuis la puce d'une base du portail WerbSMSI, l'espace étant chargé dans le portail (🔗 Raccourcis), le module ouvre la base aussitôt, sans le bouton « 📂 Ouvrir … ». Si l'espace n'est pas accessible sans fenêtre (raccourci désactivé, autorisation d'Edge à donner), le bouton reste proposé comme avant.

### Développement
- Socle 1.11.0 (`WerbSocle.lien.ouvrirSansClic()`).

## [1.9.0] — 2026-11

### Modifications
- **Identification unique depuis le portail** (socle 1.10.0, charte §5.5) : ouvert depuis le portail WerbSMSI 1.16.0 (bouton *Ouvrir* ou puce d'une base), le module reprend le nom saisi une fois dans le portail ; l'écran « Votre nom » ne s'affiche plus, le journal, les publications et le verrou de la base reçoivent ce nom. Ouvert seul, le module demande le nom comme avant.

### Développement
- Socle 1.10.0 (`WerbSocle.lien.utilisateur()`, nom transmis dans le lien `#werbsmsi=…`, champ `u`).

## [1.8.1] — 2026-11

### Modifications
- **Schémas d'architecture non applicables** : une catégorie d'exigence déclarée non applicable par WerbCartoSI 1.7.0 (état `na` de `site:cartographies`) est lue avec sa décision (justification, fonction, date de décision et de revue) ; l'élément de preuve l'affiche et la citation la reprend ; elle n'est plus signalée « couverture incomplète ». Données reçues : nombre de catégories non applicables.

### Développement
- Lecteur de guides 1.3.0 (composant de la charte : images dans les guides).

## [1.8.0] — 2026-11

### Ajouts
- **Registre des sauvegardes en preuve** (NIS-1) : base de site — `site:sauvegardes` (WerbExploitation) lu au rattachement et sur ⟳ Actualiser, copié dans la base (sans chemin, support, chiffrement ni procédure), réception tracée au journal ; données reçues complétées. Encadré « Élément de preuve reçu » sous CONTINUITE_ACTIVITE.a (sauvegardes actives), .c (tests de restauration de moins d'un an) et .d (copie hors ligne, catégorie BCK_3), à côté de la couverture du schéma EX-REPRISE ; élément incomplet et publication de plus de 12 mois signalés ; bouton « Citer dans les preuves ». Aucune cotation automatique ; rien au niveau du groupe.

### Changements
- `site:sauvegardes` ajouté aux objets lus (`module.json`).

## [1.7.0] — 2026-11

### Ajouts
- **Schémas d'architecture en preuve** (CSI-11) : base de site — `site:cartographies` (WerbCartoSI 1.3.0) lu au rattachement et sur ⟳ Actualiser, copié dans la base, réception tracée au journal ; données reçues complétées. Sous 18 points de la grille (table de correspondance fixe, validée en novembre 2026 : CARTOGRAPHIE.a ; CLOISONNEMENT.a à d, g, h ; FILTRAGE.a, b ; ECOSYSTEME.a ; ACCES_DISTANTS.a ; ADMINISTRATION.a, g, h ; CONTINUITE_ACTIVITE.a, d, f ; ACCES_PHYSIQUES.b), encadré « Élément de preuve reçu » : état de couverture et schémas datés, couverture incomplète et publication de plus de 12 mois signalées, bouton « Citer dans les preuves ». Aucune cotation automatique ; rien au niveau du groupe.

### Changements
- `site:cartographies` ajouté aux objets lus (`module.json`).

## [1.6.0] — 2026-11

### Ajouts
- **Guide de débutant « NIS2 en clair »** (`guides/0-NIS2_en_clair.md`) : pourquoi NIS2, qui est concerné (secteurs, taille, entité essentielle ou importante), mesures de gestion des risques, déclaration des incidents (24 h, 72 h, 1 mois), engagement de la direction, sanctions, par où commencer, idées reçues ; renvoi vers le guide d'audit.

### Développement
- Test `tests/test_guides.py`.

## [1.5.0] — 2026-10

### Ajouts
- **Indicateurs de formation reçus de WerbAcademie** (`groupe:formations`, ACA-10) : lus au rattachement à l'espace et sur ⟳ Actualiser (*Intégration WerbSMSI › Données reçues*) — base de groupe : indicateurs du groupe ; base de site : ligne du site et dirigeants du site — et copiés dans la base (`recus.formations`, aucun nom).
- **Élément de preuve** sous les points **RH.b** (programme de sensibilisation), **ROLE.a** (dirigeant ; formation exigée par l'article 20 de la directive) et **EXERCICES.a** de la grille d'audit : taux de formations à jour, personnes, en retard, jamais suivies, dirigeants à jour, catalogue ; **Citer dans les preuves** ajoute le texte aux preuves du point (journalisé).

### Changements
- `groupe:formations` ajouté aux objets lus (`module.json`).

### Développement
- Test `tests/test_formation.py`.

## [1.4.0] — 2026-10

### Ajouts
- **Sélection multiple et archivage** (TRV-4, charte §7.7) dans le plan d'actions (la grille de 152 points est normative : ni sélection ni archivage) : case par ligne, « tout sélectionner », barre **🗄 Archiver**, **♻ Désarchiver**, **🗑 Supprimer**, **✕ Désélectionner**. Une ligne archivée est déplacée dans la réserve de la base (`archives`, date et auteur) : hors plan d'actions, tableau de bord, compteur du menu, rapport d'audit et export Excel ; son identifiant n'est jamais réattribué. Chercher / remplacer : action, responsable, commentaire.
- **Chercher / remplacer** (TRV-5) : colonne de texte libre choisie (ou toutes), aperçu avant d'appliquer ; identifiants, listes de choix et dates exclus.
- **Largeur des colonnes à la souris** (TRV-6) : poignée au bord des en-têtes, double-clic pour la largeur automatique ; largeurs enregistrées dans la base (`largeurs`), « ↔ Largeurs par défaut ».

### Changements
- Mentions de **WerbIEC62443** (ex-WerbTools_IEC62443, renommé pour suivre WerbNIS2) dans l'aide et la documentation.
- Socle 1.9.0 (au lieu de 1.8.0).

### Développement
- Test `tests/test_tables.py`.

## [1.3.0] — 2026-10

### Ajouts
- **Bandeau commun** (charte §7.6, socle 1.8.0, TRV-7) : **☰** à droite du logo masque ou réaffiche le menu latéral (le contenu prend toute la largeur) ; boutons avec icône **📂 Ouvrir**, **💾 Enregistrer**, **📑 Enregistrer sous…**, **📊 Export Excel** (toute la base : feuille Informations (entité, audit), évaluation de chaque point avec cotation et preuves, règles, plan d'actions), **🖨 PDF** (impression de la page affichée ou enregistrement en PDF par le navigateur), **⏏ Fermer**. Sous 1280 px de large, seules les icônes restent (libellé en infobulle).

### Changements
- Socle 1.8.0 (au lieu de 1.7.1).
- `xlsx.js` : version commune des modules WerbSMSI (dates au format date d'Excel, listes déroulantes, feuilles masquées).

### Développement
- Test `tests/test_bandeau.py` ; `tests/test_theme.py` : socle 1.8.0.

## [1.2.0] — 2026-10

### Ajouts
- **Thème clair / sombre** (charte §7.5, socle 1.7.1) : bouton 🖥️ / ☀️ / 🌙 du bandeau — **Auto** (suit Windows, par défaut), **Clair**, **Sombre** ; thème reçu du portail WerbSMSI dans le lien d'ouverture. Rien n'est mémorisé ; impression et exports toujours en clair.

### Changements
- Socle 1.7.1 (au lieu de 1.5.0) et lecteur de guides 1.2.0 (thème sombre du lecteur, charte §7.4).
- `style.css` : les couleurs écrites en dur passent en variables. Variables communes complétées (`--navy-fond` pour le bandeau et le bouton principal, `--info-bg`, `--th`, `--champ`) ; variables propres au module avec leur valeur sombre : titres de thématique (dégradé sous texte blanc, `--degrade-fin`, pastilles `--bandeau-puce`), mention « EE » (`--ee-bg`, `--ee`), description des règles (`--desc-bg`), boutons de cotation, fiches de points, barres ; notifications sur teintes fixes.
- Cotations OK / PL+ / PL− / NC / N/A : couleurs inchangées dans les deux thèmes, sous texte blanc.
- Pourcentages de couverture : texte sur les couleurs d'état communes (`--ok`, `--warn`, `--ko`), lisibles en sombre.
- Fenêtres : texte sur la couleur de la carte (lisible en sombre).

### Développement
- Test `tests/test_theme.py` : base d'exemple avec Windows en sombre puis en clair, chaque entrée du menu (guide compris) sans fond clair ni texte sombre en sombre, cotations inchangées, valeurs claires inchangées, cycle du bouton, impression en clair, rien dans le stockage du navigateur.

## [1.1.0] — 2026-10

### Ajouts
- **Verrou commun des bases** (socle 1.5.0, charte §5.7) : à l'ouverture d'une base déjà ouverte par un collègue, choix entre **lecture seule** et **prise de main** ; bandeau permanent « 🔒 Ouvert par Prénom NOM depuis 14:32 » dans l'en-tête. Le fichier est relu à chaque enregistrement, au retour sur l'onglet et chaque minute : si un collègue a pris la main, le bandeau l'indique et l'enregistrement demande confirmation avant de remplacer son travail. Le verrou est retiré à la fermeture et expire 12 h après le dernier enregistrement.
- En lecture seule, les modifications restent possibles en mémoire, mais l'enregistrement demande de reprendre la main (« Enregistrer sous » produit une copie).

### Développement
- `socle.js` 1.5.0 de la charte WerbSMSI.

## [1.0.0] — 2026-10

### Ajouts
- Création du module (rubrique Conformité & exigences, niveaux groupe et site) à partir du classeur « Règles et audits NIS2 » : 20 règles NIS2 (lien NIS1, objet), 28 thématiques et 152 points de contrôle, dont 16 propres aux entités essentielles.
- Fiche **Entité et site** (statut NIS2, secteur, contacts, activités, SIR, exclusions, audit) ; **20 règles** avec état actuel et reste à faire ; **grille d'audit** cotée OK / PL + / PL − / NC / N/A avec commentaire et preuves ; **couverture** par thématique et par règle ; **plan d'actions** ; **rapport** imprimable ; journal.
- Rattachement à l'espace WerbSMSI (groupe ou site), ouverture depuis le portail, base d'exemple fictive (site LYON).
- Outils : `outils/extraire_referentiel.py` (référentiel depuis le classeur, sans les évaluations), `outils/exemples.py` ; test Playwright `tests/test_parcours.py`.

### Format de données
- `WERBNIS2`, schéma 1.

---

WerbNIS2 — Développé par @WerbHat
