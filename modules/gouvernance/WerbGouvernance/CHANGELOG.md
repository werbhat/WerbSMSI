# Changelog — WerbGouvernance

Toutes les évolutions notables de WerbGouvernance sont consignées ici.
Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), numérotation [SemVer](https://semver.org/lang/fr/).






## [1.36.0] — 2026-12

### Ajouts
- **Modèles de procédure** (Procédures › + Depuis un modèle) : **PRO-INT-001 « Intégration d'un nouvel actif ou d'un projet »** — objet, domaine d'application, références (ISO/IEC 27001 A.5.9, A.8.9, A.8.20, A.8.22, A.8.32 ; IEC 62443-3-2), déclencheurs et 15 étapes par phase (conception : projet, schéma réseau même en brouillon, SI existant ou créé, inventaire par type, VLAN et réseaux isolés, adressage et plan IP ; réalisation : flux, sécurisation, comptes, sauvegardes et documentation ; réception : recette, schéma approuvé, mise en service ; exploitation : risques et veille, continuité), avec responsable, moyens et preuve. Créée au statut Brouillon, à adapter puis à valider ; un code déjà au catalogue est refusé. L'assistant « Projets » de WerbMap 1.56.0 suit cette procédure.

## [1.35.1] — 2026-12

### Modifié
- **Socle 1.26.0 et guides 1.5.0** : images en Base64 affichées dans les guides et les textes Markdown (figure ou image en ligne ; une image externe en https reste un lien) ; éditeur Markdown commun prêt pour les images (🖼 Image, collage, glisser-déposer, jetons courts). Aucun changement dans la base ni dans les échanges.

## [1.35.0] — 2026-12

### Ajouts
- **Repères dans les tables (socle 1.25.0)** : dans toutes les listes, la ligne sélectionnée (clic ou saisie) est teintée sur toute sa largeur avec un liseré à gauche et le reste après chaque modification ; les flèches ↑ ↓ passent à la ligne précédente ou suivante (hors saisie dans un champ) ; lignes cochées et survol légèrement teintés ; l'en-tête reste visible au défilement vertical ; la case à cocher et la colonne d'identification restent visibles au défilement horizontal, et 📌 dans un en-tête fige les colonnes jusqu'à celle-ci (réglage de la session). Rien à l'impression.

## [1.34.0] — 2026-12

### Ajouts
- **Rangement automatique de la base (socle 1.23.0)** : au premier enregistrement d'une base rattachée à l'espace WerbSMSI, le module propose de la ranger à sa place — dossier de sa rubrique au groupe ou sur le site, nom normalisé comme « Créer les bases » du portail, jamais d'écrasement (suffixe _2, _3…) — puis la déclare dans `werbsmsi.site.json` ou `werbsmsi.groupe.json` (relu juste avant l'écriture). « Choisir un autre emplacement » ouvre le sélecteur dans le bon dossier.

## [1.33.0] — 2026-12

### Modifié
- **Socle 1.21.0 — base d'origine des publications** : chaque élément publié porte `base`, le chemin dans l'espace de la base qui l'a publié ; le portail écarte un élément dont la base a disparu ou a été renommée, et son outil « Nettoyage de l'espace » le retire après sauvegarde.
- **Veille des publications (socle 1.21.0)** : au changement de page, au retour sur l'onglet et chaque minute (au plus toutes les 20 s), le module vérifie, sans les lire, si les publications de l'espace ont changé ; si oui, il relit ce qu'il reçoit et redessine la page (pas pendant une saisie). Plus besoin de rouvrir la base pour voir une publication d'un autre module.

### Ajouts
- **Fiche de revue en quatre blocs** : *Préparation* (date, ordre du jour — ordre du jour type proposé —, participants avec fonction et présence), *Entrées* (éléments a à g, **pièces jointes** : type, libellé, lien vers l'espace, https ou chemin réseau), *Sorties* (**décisions typées** : amélioration, changement du SMSI, ressources ; actions décidées), *Clôture* (**prochaine revue**, compte rendu, approbation). Les anciens textes « participants » et « décisions » deviennent des lignes de liste, sans perte ; ils restent tenus à jour pour la liste des revues et les exports.
- **📄 Word préparatoire** au modèle de l'entreprise (support de séance à compléter pendant la réunion) et **📥 Réimporter le Word complété** : les données (présences, éléments d'entrée, décisions, actions, prochaine revue) sont proposées ligne par ligne, puis appliquées ; le document signé reste le compte rendu lié. Réimport tracé au journal et à l'historique de la revue ; un document qui n'est pas un Word préparatoire est refusé.
- **Lien avec le registre WerbCyberDoc** (lot 5, `groupe:documents`) : carte « Registre WerbCyberDoc » sous le catalogue des procédures et colonne *WerbCyberDoc* des politiques thématiques — identifiant, version et statut du document qui a repris chaque ligne (champ `reprisDe`) ; WerbGouvernance garde les aides à la rédaction.
- **Revue de direction** : pièce jointe « Document du SMSI (WerbCyberDoc) » choisie dans le registre (identifiant gardé, lien repris).

## [1.32.0] — 2026-12

### Modifié
- **Bandeau allégé (socle 1.20.0)** : titre 18 px, puce du site entière (fichier, version et état d'enregistrement dans son infobulle), à droite le verrou au-dessus de l'utilisateur, puis seulement 💾 Enregistrer (en couleur, avec le nombre de modifications, tant que la base n'est pas enregistrée), 🖨 PDF, ⏏ Fermer et le bouton du thème. La ligne d'information grise disparaît ; sous 1400 px, icônes seules.
- **Page « Fichier et échanges »** (menu Administration) : fichier, version, modifications en cours, et les actions sorties du bandeau (Ouvrir, Enregistrer sous, Import / Export Excel…).
- **Versions vN.x** : 💾 Enregistrer propose une **révision vN.x** (modifications faites à un autre moment de la journée) ou une **nouvelle version vN+1**, avec un commentaire facultatif ; **Ctrl+S** enregistre directement une révision. Chaque ligne du journal porte sa version ; une base existante démarre en v1.
- **Page « Journal »** commune : filtres (version, action, recherche), versions condensées (une ligne par version, clic = filtre), puis modifications détaillées par 50 lignes. Menu Administration dans l'ordre Intégration WerbSMSI, Fichier et échanges, référentiels, Journal.

## [1.31.0] — 2026-12

### Ajouts
- **Dossier d'audit du portail** (socle 1.19.0) : ouvert depuis 🏢 Groupe › Préparer un audit, le module affiche l'encadré **📎 Dossier d'audit** et envoie au portail, en un clic, ses exports utiles à un audit — PSSI et charte utilisateur (Word), politiques thématiques approuvées (Word), base complète (Excel). Les fichiers sont produits par les exports habituels puis envoyés au portail (canal de la page, jeton de la demande) au lieu d'être téléchargés ; le portail les range dans le dossier de la famille de preuves. Rien n'est écrit par le module.

### Modifié
- **Procédures publiées** (`groupe:procedures`, nouvel objet de la charte) : code, titre, domaine, version, statut, propriétaire, validation, prochaine revue, fréquence, nombre d'étapes — jamais le texte des étapes ni les procédures obsolètes ; lues par WerbMap et le portail. Le catalogue des procédures du SMSI est désormais unifié ici (import depuis WerbMap pour les procédures locales).
- **Principes et règles : lien règle ↔ mesure du socle robuste.** La mesure garde l'identifiant de sa règle et la règle celui de sa mesure ; le lien est vérifié à chaque affichage : une mesure supprimée ou archivée rend sa règle « à envoyer au socle », une même mesure citée par deux règles n'est gardée que par une seule (celle d'origine, sinon celle dont le texte correspond), l'identifiant d'une mesure supprimée n'est jamais réutilisé. Correction tracée au journal.
- **Sections et règles ajoutées** : « + Ajouter une section » (nom, domaine du socle) et « + Ajouter une règle » dans chaque section ; une règle ajoutée (intitulé, références, preuve, section) se traite comme un principe du catalogue (décision, niveau, règle, envoi au socle, synthèses, PSSI). Sections déplaçables (▲ ▼) pour modifier l'ordre, repris dans les synthèses et la PSSI.

- **Charte utilisateur** : une règle ajoutée par le groupe porte une case « Concerne tous les utilisateurs (charte) », un thème parmi les cinq de la charte et un « Engagement de l'utilisateur » ; retenue, elle apparaît dans la charte (écran, PDF, Word). Chaque thème de la page Charte utilisateur a un bouton « + Ajouter un engagement » pour un engagement rattaché à aucune règle (modifiable, supprimable).

- **Politiques thématiques : plus de doublon entre modèle et catalogue PSSI.** Un seul choix « Politique du thème » : les modèles de thème, puis les domaines PSSI qui n'ont pas de modèle (le domaine CON n'est plus proposé à côté du modèle SAU, ni ACC à côté d'ACC…). Si une politique existe déjà sur le thème, elle est proposée (« Annuler » l'ouvre, « Créer quand même » en crée une deuxième). « 📜 Compléter depuis le catalogue PSSI » n'ajoute que les principes non repris dont les références ne sont pas déjà couvertes par une règle active, en suivant les choix de l'assistant PSSI ; le nombre de principes déjà couverts est indiqué.

### Retiré
- **Prestataires sous contrat cadre** : la page et la publication `groupe:prestataires` sont retirées (elles passent dans WerbPresta, base du groupe, qui reprend la liste) ; les lignes déjà saisies restent dans la base. La publication du module ne contient plus la liste.

## [1.30.1] — 2026-12

### Modifié
- **Bandeau sur le modèle WerbMap** (socle 1.18.0) : tout sur une ligne — logo, ☰, icône et nom du module, puce jaune du site (« 🏭 LYON » ou « 🏢 Groupe »), puis ligne d'information grise « 📁 fichier · version · 👤 utilisateur · ● Non enregistré / ✓ Enregistré » (nom de la base en infobulle du fichier). Les pastilles « Site … », « Groupe » et l'état d'enregistrement de l'ancien bandeau sont remplacées.

## [1.30.0] — 2026-12

### Ajouté
- **Politique modèle « Configuration des équipements réseau » (CFG)** : 23 règles reformulées de deux publications de l'ANSSI (note technique DAT-NT-32 « nettoyage d'une politique de filtrage réseau d'un pare-feu », 2016 ; guide ANSSI-BP-033 « configuration des commutateurs et pare-feux Hirschmann », 2022), sous Licence ouverte : administration dédiée et filtrée, protocoles chiffrés, comptes nominatifs, journaux centralisés, sauvegardes chiffrées ; pare-feu : refus par défaut, objets nommés, règles commentées, nettoyage semestriel, désactivation progressive, journalisation des refus, sauvegarde et recette ; commutateurs : trunks limités aux VLAN utiles, VLAN natif inutilisé, ports inutilisés en quarantaine, port security, STP et BPDU Guard, DHCP snooping et inspection ARP, 802.1X. Références « ANSSI-NT-32:Rn » et « ANSSI-BP-033:Rn », et IEC 62443-3-3 / ISO 27001 quand la correspondance est solide. Règles modifiables comme toute règle.
- **Cibles de règles** « Équipements réseau (pare-feu et commutateurs) », « Pare-feu », « Commutateurs » : la check-list des fiches de revue de WerbAssets 1.31.0 les reprend.

## [1.29.4] — 2026-12

### Ajouté
- **Table de correspondance règle → politiques techniques** dans l'éditeur de règles (règle à contrôle « durcissement ») : liste facultative d'identifiants de politiques WerbOTHarden (vide = toute la famille du contrôle) et **couverture** (complète ou partielle : une preuve organisationnelle reste attendue). Publiées avec la règle (`groupe:politiques`, champs `techniques` et `couverture`), évaluées par WerbExploitation 1.57.0 ; nouveau contrôle « Durcissement : politiques listées pour cette règle ».

## [1.29.3] — 2026-12

### Ajouté
- **Contrôles automatiques « durcissement »** proposés dans l'éditeur de règles (supports amovibles, réseau, comptes, accès distant, journaux, services, système, mises à jour) : la règle est évaluée par WerbExploitation 1.56.0 sur les rapports de conformité de WerbOTHarden ; sans rapport récent, elle n'est jamais « appliquée ».

## [1.29.2] — 2026-12

### Corrigé
- **Citations IEC 62443-3-3 du catalogue de politiques** : la règle « correctif validé par l'éditeur ou testé » citait SR 2.2 (usage du sans-fil), remplacée par ISO 27001 A.8.8, A.8.32 et NIS2 21.2.e ; les règles « sessions d'administration par bastion journalisées » et « événements de sécurité journalisés » citaient SR 6.1 (accès aux journaux d'audit), remplacée par SR 2.8 (événements journalisés). Les politiques déjà créées dans un espace à partir du catalogue en gardent une copie : à corriger à la main si besoin.

## [1.29.1] — 2026-12

### Modifié
- **Nom du site ouvert dans le bandeau** : puce sombre cerclée de jaune, texte **jaune vif** gras (contraste supérieur à 8:1), lisible en thème clair comme en thème sombre (le bandeau reste bleu nuit dans les deux). Socle 1.17.1.

## [1.29.0] — 2026-12

### Ajouté
- **Import des politiques existantes depuis Excel** (menu Cadre › Importer des politiques) : modèle de classeur préformaté (mode d'emploi, feuilles « Politiques » et « Règles », listes déroulantes, feuille « Listes »), **rapport d'analyse avant toute écriture** (codes invalides ou en double, règles sans politique, nature, niveau, cibles ou contrôle inconnus, identifiants incohérents ou en double, dates JJ/MM/AAAA ou Excel, liens invalides), sélection des politiques à reprendre ; une politique approuvée dans le classeur est reprise comme approuvée (date, approbateur, version, lien du document, règles figées, historique « approbation reprise de l'existant ») si ses éléments sont renseignés, sinon en brouillon ; une politique déjà approuvée dans la base n'est jamais modifiée, un brouillon est complété ; export des politiques au même format ; bouton sur la liste des politiques.

## [1.28.0] — 2026-12

### Ajouté
- **Déploiement des politiques sur les sites** (lot 4) : lecture de `site:deploiementPolitiques` ; page « Déploiement des politiques » (menu Cadre) : indicateurs, application par site, matrice règles × sites avec état, écarts du contrôle automatique, échéance de dérogation, renforcement local et indicateur « à réévaluer » ; tableau des **dérogations** (motif, risque, mesure compensatoire, fonction, échéance, échues ou à moins de 30 jours) ; bouton « + Action » sur un écart ; carte « Déploiement sur les sites » dans la fiche d'une politique ; indicateur du tableau de bord ; points d'attention (dérogation échue ou proche, site sans publication) ; feuille Excel « Déploiement des politiques » ; origine « Déploiement des politiques » du plan d'actions.
- **Contrôle automatique d'une règle** : colonne du tableau des règles, publiée avec la règle (`controle`) ; six contrôles proposés (tests de restauration des sauvegardes, MFA et date de fin des accès externes, revue des comptes à privilège, matériels et logiciels hors support, certificats expirés), rattachés aux règles concernées des modèles.

## [1.27.0] — 2026-12

### Ajouté
- **Politiques thématiques** (menu Cadre) : une politique par thème (sauvegarde, accès, prestataires et télémaintenance, supports amovibles…), avec son cycle de vie (brouillon, validation, approbation, obsolète), son propriétaire (rôle), sa portée en sites, son document maîtrisé (approbation par six contrôles, empreinte SHA-256, historique) et ses **règles structurées** : identifiant stable `POL-<CODE>-NN` jamais réutilisé, nature (interdit, obligatoire, recommandé, information), niveau, cibles, preuve attendue, références normatives, dérogation possible.
- Création **depuis 12 modèles de thème**, **depuis le catalogue PSSI** (domaine, niveau, option « suivre les choix de l'assistant PSSI ») ou vierge ; règles complétables depuis le modèle ou le catalogue.
- **Texte approuvé figé** : toute modification passe par une nouvelle version ; le tableau des versions donne le différentiel (règles ajoutées, modifiées, retirées).
- **Document de la politique** en Word et en PDF au modèle de l'entreprise (objet, portée, rôles, règles par nature, dérogations, revue, historique).
- **Publication `groupe:politiques`** : règles actives des politiques approuvées, une ligne par règle (ni brouillon, ni règle retirée, ni commentaire, ni nom de personne) ; schéma, charte et manifeste mis à jour.
- Alertes, indicateur du tableau de bord, feuilles Excel « Politiques thématiques » et « Règles de politiques », guide « Rédiger et déployer les politiques thématiques », trois politiques dans l'exemple et dans la démonstration.

## [1.26.0] — 2026-12

### Ajouts

- **Import d'un questionnaire Word rempli** (« ⇧ Importer un questionnaire Word rempli ») : le document généré par « Version vierge » ou « Avec mes réponses », rempli à la main puis enregistré, est relu question par question (texte de la question, puis cadre de réponse). Les réponses reconnues sont proposées à la relecture : une réponse nouvelle est cochée, une réponse déjà saisie ne l'est pas (avertissement), une réponse identique est signalée. Les questions à choix se remplissent en remplaçant ☐ par ☒. Le niveau des questions monte si une réponse importée n'est visible qu'à un niveau supérieur. Fichier illisible ou sans question reconnue : message clair, rien n'est modifié. Chaque import est tracé au journal.
- Consigne du document Word : cases à cocher et texte des questions à ne pas modifier.
- Tests de l'aller-retour Word dans `tests/test_lancement.py`.

## [1.25.0] — 2026-12

### Ajouts

- **Questionnaire « Lancer la gouvernance »** (menu 🚀 Lancer) pour accompagner la direction au démarrage : 8 blocs de questions écrites (organisation, engagement de la direction, périmètre, rôles, exigences, prestataires, point de départ, pilotage), chacune avec une aide et un exemple de réponse, rédigées en données (`lancement-catalogue.js`).
- **Trois niveaux de questions** : Découverte (l'essentiel), Pratique, Expert ; le niveau transmis par le portail est repris.
- **Propositions relues avant écriture** : les réponses préparent le nom et le périmètre de l'organisation, le résumé de la politique, les rôles (direction, pilote, suppléant), les prestataires cadre, le plan d'actions (une action par sujet d'inquiétude), la fréquence de la revue de direction et l'assistant PSSI (cadrage, enjeux, interfaces, systèmes industriels, obligations applicables). Une zone vide est cochée d'office, une zone renseignée ne l'est pas ; chaque proposition est modifiable ; les listes sont ajoutées sans doublon ; chaque application est tracée au journal.
- **Questionnaire en document** : version vierge à imprimer ou à remplir en réunion (cadres de réponse, aides et exemples), ou version avec les réponses saisies ; PDF au modèle de l'entreprise et Word (.docx), tracés au journal ; nouveau bloc « reponse » du composant documents.
- **Assistant IA facultatif** : si l'assistant local est activé (trois verrous du portail), un bouton « ✨ Reformuler avec l'assistant » prépare dans son panneau une question limitée à UNE proposition (2 000 caractères au plus) ; l'utilisateur la relit, l'envoie et copie la réponse s'il la retient. Éteint par défaut : aucun bouton, aucune requête.
- **Reprise du cadrage saisi dans le portail** : les réponses écrites dans « Créons votre espace » (werbsmsi.groupe.json › parametres.lancement) sont proposées en un clic à l'ouverture du questionnaire (bandeau), puis relues comme les autres.
- Les réponses sont conservées dans la base (`lancement`) pour être rejouées à la revue suivante ; origine d'action « Questionnaire de lancement ».
- Guide « Lancer la gouvernance avec le questionnaire » à trois niveaux de lecture ; suggestion de démarrage au tableau de bord d'une base vierge.
- Test `tests/test_lancement.py`.

## [1.24.0] — 2026-12

### Ajouté
- Guides à **niveaux de lecture** (composant des guides 1.4.0, socle 1.17.0) : sélecteur 🌱 Découverte / 🧭 Pratique / 🛡️ Expert, zones « En termes simples », « Aller plus loin » et « Pour les experts » repliables selon le niveau, niveau repris du parcours choisi dans le portail.

## [1.23.6] — 2026-12

### Modifié
- Bandeau : Bandeau harmonisé entre les 17 modules (audit) : une seule ligne de 62 px, même fond bleu, titre 15 px gras, nom du site en puce sous le titre (tronquée avec infobulle), boutons 13 px dont les libellés sont masqués sous 1700 px de large (socle 1.16.0).

## [1.23.5] — 2026-12

### Modifié
- Bandeau : nom du site ouvert plus lisible dans le bandeau (puce claire, texte blanc gras de 15 px) (socle 1.16.0).

## [1.23.4] — 2026-12

### Corrigé
- Saisie d'une date au clavier corrigée : le champ calendrier ne réaffiche plus la page dès le premier chiffre de l'année (socle 1.16.0).

## [1.23.3] — 2026-12

### Corrigé
- Ralentissement des tables à beaucoup de lignes (performance : hauteur des zones de texte ajustée par lots (une seule mise en page) ; les champs de texte restent des champs d'une ligne tant que la largeur de la colonne n'est pas réglée).

## [1.23.2] — 2026-12

### Corrigé
- Socle 1.16.0 : la zone de texte d'une colonne réglée suit exactement la largeur de la colonne (largeur relative au lieu de pixels).

## [1.23.1] — 2026-12

### Modifié
- Socle 1.16.0 : dans une colonne dont on règle la largeur, le texte des champs passe sur plusieurs lignes (socle 1.16.0 : conversion automatique des champs de texte en zones extensibles, Entrée valide, Maj+Entrée retour à la ligne).

## [1.23.0] — 2026-12

### Modifié
- Socle 1.16.0 : le tableau passe le texte sur plusieurs lignes quand on règle la largeur d'une colonne (socle 1.16.0 : zones de texte extensibles, Entrée valide, Maj+Entrée retour à la ligne). Les identifiants et valeurs courtes restent sur une ligne.

## [1.22.2] — 2026-12

### Modifié
- **Nouveau logo WerbHat** dans le bandeau et les documents du module (socle de la charte : image intégrée, hors ligne).

## [1.22.1] — 2026-12

### Modifié
- **Nouvelle base non rattachée à un espace : ouverture sur Intégration WerbSMSI** (et non plus sur « Politique de sécurité »), comme WerbExploitation, WerbPresta, WerbRGPD, WerbRecette, WerbVeille, WerbAssets, WerbCartoSI, WerbPCR, WerbAcademie et WerbEBIOS : choisir l'espace, puis rattacher la base au groupe ou à un site.

## [1.22.0] — 2026-11

### Ajouts
- **Assistant IA optionnel** (socle 1.15.0, charte §5.12) : bouton « 🤖 Demander à l'assistant » quand l'assistant WerbSMSI.AI est déclaré dans l'espace et que sa passerelle prouve son identité ; questions suggérées et démarche guidée selon l'écran, réponse citée affichée en texte, sources, 👍/👎. Contexte transmis limité au module, à l'écran et au site de la base (aucune donnée de la base). **Sans déclaration, rien n'est affiché et aucune requête n'est émise.**

### Développement
- Socle 1.15.0 ; CSP : `connect-src` limité aux deux adresses de l'assistant (charte §1, §7).

## [1.21.0] — 2026-11

### Modifications
- **Comptes de l'espace** (socle 1.14.0, charte §5.11) : quand le module ouvre un espace qui a des comptes, le ticket transmis par le portail est vérifié ; sans ticket, une fenêtre de connexion s'affiche. Le compte connecté signe le journal et les publications. Une base d'un site sur lequel le compte n'est pas Éditeur s'ouvre en lecture seule (bandeau « Lecture seule · compte … ») ; une publication sans ce rôle est refusée. Hors espace, l'identification reste le nom seul.

### Développement
- Socle 1.14.0 ; tests : espace de démonstration copié sans ses comptes (identification par le nom), socle 1.14.0.

## [1.20.0] — 2026-11

### Ajouts — revue de direction : notes de préparation
- Carte **🧭 Préparer les éléments d'entrée** : zone **📝 Notes de préparation**, interne à la revue (points à vérifier, personnes à solliciter, chiffres à demander) — reprise ni dans les éléments d'entrée ni dans le compte rendu.
- **Note par élément** (a à g, formation) : pour les éléments à rédiger (b, c, e, g), la note devient le texte de l'élément (« b) Enjeux externes et internes : … ») et peut être ajoutée aux éléments d'entrée ; pour les éléments calculés (a, d, f, formation), elle complète la proposition (« … Note : … »). Chaque élément reste une ligne des éléments d'entrée (retours à la ligne remplacés).
- Notes enregistrées dans la base avec la revue ; chaque modification est tracée au journal ; non modifiables une fois la revue approuvée.

## [1.19.0] — 2026-11

### Ajouts — documents maîtrisés : politique et procédures (ISO/IEC 27001 § 7.5)
Le mécanisme des revues de direction (fichier lié, approbation après contrôles, empreinte SHA-256, historique) s'applique désormais à la **politique de sécurité** et à chaque **procédure** :
- **Politique et périmètre** : carte **📑 Document maîtrisé** — document de politique lié (espace `groupe/gouvernance/politique/`, https ou chemin réseau ; remplace l'ancien champ « Lien vers le document »), **approbation après les 7 contrôles d'ISO/IEC 27001 § 5.2** (adaptée à la mission, objectifs, engagements, information documentée, communication, parties intéressées), empreinte, vérifications, historique ; l'approbation pose la date d'approbation (et la prochaine revue à un an si elle manque), une nouvelle version l'efface.
- **Fiches de procédure** : même carte — document lié (espace `groupe/gouvernance/procedures/`…), **approbation après les 6 contrôles du § 7.5.2 et 7.5.3** (identification, format, revue et approbation, disponibilité, protection, maîtrise des modifications) ; l'approbation passe la procédure en « Validée », pose la date de validation et la prochaine revue selon la fréquence ; une nouvelle version la repasse en « Brouillon ».
- L'ancien lien texte de la politique et des procédures est repris comme lien du document (https ou chemin) ; il reste écrit dans le champ texte pour les anciennes versions.
- Points d'attention : politique approuvée ou procédure validée sans document lié, document introuvable dans l'espace, modifié depuis l'approbation, empreinte non relevée.

### Développement
- Le code des revues devient un mécanisme commun de **document maîtrisé** (fonctions `normDoc`, `lierDoc`, `approuverDoc`, `empreinteFichier`, `nouvelleVersionDoc`, cartes `fichierHtml`, `empreinteHtml`, `historiqueHtml`) adapté à chaque objet par un descripteur (`dRevue`, `dPolitique`, `dProcedure`). Test `tests/test_documents.py` ; `test_revues.py` suit les nouveaux sélecteurs.

## [1.18.0] — 2026-11

### Ajouts — revue de direction : actions décidées et éléments d'entrée
- **Plan d'actions relié aux revues** : colonne **Revue** (RD-xx) ; point d'attention pour une action issue d'une revue sans revue indiquée, ou rattachée à une revue introuvable.
- Fiche d'une revue : carte **🎯 Actions décidées lors de cette revue** (§ 9.3.3) — actions rattachées, modifiables sur place (action, responsable, échéance, statut), actions en retard signalées, bilan ; **+ Action décidée** crée l'action dans le plan, rattachée à la revue.
- Fiche d'une revue : carte **🧭 Préparer les éléments d'entrée** (§ 9.3.2), propositions à vérifier :
  - **a)** état des actions des revues précédentes (bilan, actions encore ouvertes et leurs échéances) ;
  - **d)** performance : actions issues d'audits, d'incidents et d'écarts au socle, conformité publiée par les sites, mesures du socle non appliquées par site ;
  - **f)** risques : synthèses publiées par les sites (WerbEBIOS : risques, résiduels élevés, sans traitement décidé) et actions issues des analyses de risques ;
  - compétences et sensibilisation (WerbAcademie) ;
  - **b), c), e), g)** : à rédiger, avec une aide.
  Chaque élément s'ajoute en une ligne des « Éléments d'entrée », mis à jour sans doublon par un nouvel ajout (« à jour » / « à mettre à jour ») ; la reprise est tracée à l'historique et au journal.

### Développement
- Composant **guides.js 1.3.0** de la charte (images dans les guides), à la place de la 1.2.0 : l'avertissement de l'audit disparaît.

## [1.17.0] — 2026-11

### Ajouts — revue de direction : compte rendu lié et traçabilité (comme les schémas de WerbCartoSI)
- **Fiche de chaque revue de direction** (bouton **📋 Fiche** de la nouvelle colonne *Compte rendu* du tableau) : date, version du compte rendu, statut (Brouillon, En validation, Approuvée), approbateur (fonction de direction), participants, éléments d'entrée, décisions.
- **Compte rendu lié** : fichier référencé, jamais copié dans la base, rangé dans l'espace WerbSMSI (`groupe/gouvernance/revues/`, choix dans la liste du dossier, création du dossier, vérification de présence), à une adresse https (ouverture dans un nouvel onglet) ou sur un chemin réseau.
- **Approbation** par la direction après les **contrôles d'ISO/IEC 27001 § 9.3** (éléments d'entrée a à g du § 9.3.2, décisions du § 9.3.3), tous exigés, avec l'approbateur et le compte rendu lié ; la fiche approuvée est verrouillée.
- **Empreinte SHA-256** du compte rendu relevée à l'approbation (espace) ou depuis un fichier du poste ; vérification dans l'espace à son ouverture ou à la demande, comparaison avec un fichier du poste ; **compte rendu modifié depuis l'approbation** signalé, avec **Approuver à nouveau…**.
- **Historique (traçabilité)** de chaque revue, enregistré dans la base : création, compte rendu lié ou remplacé, changements de statut, approbation (approbateur, liste des contrôles, empreinte), empreinte relevée, vérifications (identique ou modifié, espace ou poste), nouvelles versions (version précédente, nature du changement). Chaque action est aussi inscrite au journal.
- **📌 Nouvelle version…** : repasse la revue en brouillon, à faire approuver.
- Points d'attention : compte rendu non lié ou non approuvé pour une revue passée, introuvable dans l'espace, modifié depuis l'approbation, empreinte non relevée, adresse web invalide, dernière revue de direction de plus de 12 mois.

## [1.16.0] — 2026-11

### Modifications
- **Nommage des fichiers exportés** (socle 1.12.0, charte §7.8) : les rapports, classeurs, documents, CSV et PDF produits par le module commencent par le code du groupe et celui du site, « SIGLE-SITE_ » (« SIGLE_ » pour une base du groupe), par exemple `GDI-LYON_…` ; les codes déjà présents dans le nom ne sont pas répétés. Les fichiers de base gardent leur nom ; hors espace (sigle inconnu), les noms ne changent pas.

### Développement
- Socle 1.12.0 (`WerbSocle.nommage` : `contexte`, `fichier`, `nomSite`, `libelleSite`, `nomGroupe`).

## [1.15.0] — 2026-11

### Modifications
- **Ouverture directe de la base demandée par le portail** (socle 1.11.0, charte §5.5) : ouvert depuis la puce d'une base du portail WerbSMSI, l'espace étant chargé dans le portail (🔗 Raccourcis), le module ouvre la base aussitôt, sans le bouton « 📂 Ouvrir … ». Si l'espace n'est pas accessible sans fenêtre (raccourci désactivé, autorisation d'Edge à donner), le bouton reste proposé comme avant.

### Développement
- Socle 1.11.0 (`WerbSocle.lien.ouvrirSansClic()`).

## [1.14.0] — 2026-11

### Modifications
- **Identification unique depuis le portail** (socle 1.10.0, charte §5.5) : ouvert depuis le portail WerbSMSI 1.16.0 (bouton *Ouvrir* ou puce d'une base), le module reprend le nom saisi une fois dans le portail ; l'écran « Votre nom » ne s'affiche plus, le journal, les publications et le verrou de la base reçoivent ce nom. Ouvert seul, le module demande le nom comme avant.

### Développement
- Socle 1.10.0 (`WerbSocle.lien.utilisateur()`, nom transmis dans le lien `#werbsmsi=…`, champ `u`).

## [1.13.0] — 2026-11

### Ajouts
- **Guide « Les rôles de la sécurité : qui fait quoi, et comment »** (`guides/4-Les_roles_de_la_securite.md`) : principes de conduite communs (la sécurité au service de l'entreprise, les personnes d'abord, décider selon le risque, le risque appartient à la direction ; disponibilité, intégrité, confidentialité, défense en profondeur, moindre privilège, besoin d'en connaître, séparation des tâches, sécurité dès la conception ; prudence, diligence et preuve ; NIS2 article 20 ; quatre façons de traiter un risque et qui décide ; déontologie) ; pour chaque rôle du groupe (direction, comité de sécurité, RSSI, DPO, acheteur, RH), du site (directeur, correspondant, exploitation OT, administrateurs, propriétaire d'un système, utilisateurs) et transverse (propriétaire de procédure, responsable d'action, auditeur interne, cellule de crise) : mission, tâches clés par rythme, décisions, pièges, outils de WerbSMSI ; cumuls à éviter ; matrice RACI des activités clés.
- Écran **🏛️ Cadre › Rôles** : renvoi au guide ; guide « Piloter la sécurité du groupe » : renvoi au guide.

## [1.12.1] — 2026-11

### Changements
- Assistant PSSI, phase 2 : le **choix du mode** (essentiel ou complet) est mis en évidence en tête de la phase (encadré « Quels principes afficher ? », deux cartes) ; en mode essentiel, un bandeau indique le nombre de principes masqués, dont ceux ajoutés d'après l'ANSSI ; badge **« nouveau · ANSSI »** sur les 10 principes ajoutés en 1.12.0.

## [1.12.0] — 2026-11

### Ajouts
- **Catalogue PSSI confronté au référentiel de principes de l'ANSSI** (*Guide pour l'élaboration d'une PSSI*, section 3, DCSSI, 3 mars 2004 : 166 principes en 16 domaines) : chaque principe du catalogue porte ses **références ANSSI**, affichées dans l'assistant (phase 2), le document PSSI (règles de la partie II, annexe B) et l'export Excel. **161 principes de l'ANSSI repris, 5 écartés avec justification** (secret de défense, agrément, signaux compromettants TEMPEST) ; contrôle automatique à la génération du catalogue.
- **10 principes ajoutés** d'après l'ANSSI, proposés en mode complet (catalogue : 61 principes, mode essentiel inchangé à 28) : documentation de sécurité (GOV-5), vérification et homologation avant mise en service (RSK-4), conservation et destruction des informations (INV-4), postes sensibles (RH-4), verrouillage des sessions (ACC-5), procédures d'exploitation et de maintenance (SYS-6), messagerie (SYS-7), veille sur les menaces et vulnérabilités (LOG-3), visiteurs (PHY-3), réseaux sans fil (NET-4) ; règles aux niveaux essentiel et renforcé, références ISO/IEC 27001:2022, NIS2, IEC 62443-3-3.
- Guide « Élaborer la PSSI » : tableau de correspondance par domaine de l'ANSSI, principes non repris et leur justification.

### Format de données
- Aucun changement : les décisions des bases existantes sont conservées ; les nouveaux principes apparaissent « à décider » en mode complet.

## [1.11.1] — 2026-11

### Changements
- **Guides PSSI complétés d'après le texte de l'ANSSI** (*Guide pour l'élaboration d'une PSSI*, DCSSI, section 2 « Méthodologie », 3 mars 2004) :
  - « Accompagner chaque phase de la PSSI » : conditions de réussite de la démarche ; pour chaque phase, la fiche de synthèse de l'ANSSI (objectifs, acteurs, entrées, sorties, tâches, validateurs) ; le détail de chaque tâche (étape préliminaire du projet, contenu du référentiel, échelle de 0 à 4 et 1 à 3 impacts, valeur la plus élevée retenue, caractérisation des menaces, quatre filtres du choix des principes, consolidation des règles avec les responsables de la mise en œuvre, deux notes de synthèse, revue de cohérence en quatre points, contenu d'une action du plan) ; conseils et écueils de l'ANSSI ; les quatre suites d'une PSSI. Ce qui relève de l'ANSSI et ce qui est proposé par WerbSMSI (durées, exemples, questions, critères) est distingué.
  - « Élaborer la PSSI » : le plan type de l'ANSSI a deux parties, la partie III est présentée comme un complément ; révision : au moins tous les cinq ans selon l'ANSSI (2004), revue annuelle recommandée ; plan d'action : modalités de validation et deux volets ; quatre filtres du choix des principes ; caractérisation des menaces.
- Assistant, phase 3 : texte du plan type corrigé (plan type de l'ANSSI en deux parties, complété d'une partie III).

## [1.11.0] — 2026-11

### Ajouts
- **❓ Aide de la phase** dans l'assistant PSSI : bouton en haut à droite de chaque phase et de la charte utilisateur ; ouvre, dans une fenêtre à part placée sur la phase en cours, le nouveau guide **« Accompagner chaque phase de la PSSI »** (`guides/3-…`) : but et livrable, qui et combien de temps, pas à pas dans l'assistant, animation de l'atelier, exemple industriel, pièges, critères de validation. Même fenêtre réutilisée d'une phase à l'autre ; document autonome sans script ; panneau de repli si la fenêtre est bloquée.

## [1.10.0] — 2026-11

### Ajouts
- **Finalisation de la PSSI** (GOU-4, phase 3) : document PSSI selon le **plan type** du guide (page de garde, historique des validations, partie I éléments stratégiques, partie II règles par domaine avec leur niveau, partie III vie de la politique, annexes : principes écartés, correspondance avec le socle ; bloc de signature), en aperçu, en **PDF** et en **Word** habillés du **modèle de l'entreprise**.
- Partie III éditable (organisation, dérogations, diffusion, révision, documents d'application ; textes proposés), **relecture** en 5 points, **approbation** (phases 0 à 2 validées et relecture complète exigées) inscrite dans **Politique et périmètre** (référence, version, approbateur, date, prochaine revue à un an).
- **Plan d'actions** : chaque règle retenue qui n'est pas « déjà en place » devient une action (nouvelle origine **PSSI**), échéance déduite des impacts (« 6 mois », « 1 an », date) ; alerte si une règle n'est ni en place ni planifiée après l'approbation.
- **Charte utilisateur** (GOU-5, PSSI › Charte utilisateur) : engagements à la première personne tirés des règles retenues qui concernent les utilisateurs (catalogue 1.1), sections communes modifiables, bloc d'engagement ; PDF et Word au modèle ; diffusion avec WerbAcademie conseillée.
- **Modèle de l'entreprise** : carte de chargement (modèle commun de l'espace ou fichier), copié dans la base.
- Composants : `modele-word.js` (charte §7.2), `impression.js` (PDF au modèle), `pssi-document.js` (contenu commun aperçu / PDF / Word), bibliothèques JSZip 3.10.1 et docx 9.8.1 embarquées (`sources/vendor/`).

### Format de données
- Ajouts sans changement de schéma : `pssi.finalisation`, `pssi.charte`, `items[].applique`, `items[].actionId`, `modeles.word`. Les bases 1.9.0 s'ouvrent avec les textes proposés.

## [1.9.0] — 2026-11

### Ajouts
- **Assistant PSSI** (GOU-1 à GOU-3, lots A et B) : nouvelle catégorie **📜 PSSI** (Assistant PSSI, Synthèses des règles). Quatre phases selon la méthode du guide de l'ANSSI, barre de progression, validation de chaque phase par le comité (qui, quand, commentaire ; modification après validation signalée).
- Phase 0 **cadrage** (organisation du projet, référentiel documentaire) et phase 1 **éléments stratégiques** (périmètre et OT, enjeux, obligations, échelle de besoins, besoins D / I / C, origines des menaces), **pré-remplies** : périmètre et rôles de la base, échelle de gravité et sources de risque publiées par WerbEBIOS (`groupe:echelles`, `groupe:sourcesRisque`). Notes de cadrage et de stratégie rédigées, imprimables.
- Phase 2 **principes et règles** : catalogue de 51 principes en 16 domaines (`pssi-catalogue.js`, reformulé et aligné sur ISO/IEC 27001:2022, NIS2, IEC 62443-3-3), mode essentiel (28) ou complet, décision par principe (retenu, écarté avec justification obligatoire, déjà couvert), règle à deux niveaux modifiable, impacts ; synthèses des règles et des impacts imprimables.
- **Règle → socle de mesures**, règle par règle ou envoi groupé, avec mise à jour de la mesure quand la règle change.
- Alertes du tableau de bord, feuille Excel « PSSI principes et règles », rubrique d'aide.

### Format de données
- Ajout sans changement de schéma : `pssi`.

## [1.8.0] — 2026-11

### Ajouts
- **Guide « Élaborer la politique de sécurité (PSSI) »** (`guides/2-Elaborer_la_PSSI.md`), dans ❓ Aide : démarche en quatre phases du guide d'élaboration de PSSI de l'ANSSI (DCSSI, 2004), reformulée et mise à jour (ISO/IEC 27001 et 27002:2022, NIS2, RGPD, CRA, IEC 62443) — organisation du projet et note de cadrage ; éléments stratégiques (périmètre, enjeux, obligations, échelle de besoins alignée sur l'échelle EBIOS, besoins par domaine d'activité, menaces retenues et non retenues) et note de stratégie ; catalogue de principes modernisé en 16 domaines (dont systèmes industriels et prestataires), rédaction de règles précises, applicables, vérifiables et graduées (essentiel, renforcé), synthèses des règles et des impacts ; finalisation (relecture, plan type, signature, diffusion, plan d'action) ; vie de la PSSI et déclinaison par site ; erreurs fréquentes et check-list. Exemples industriels ; renvois vers les modules WerbSMSI. Premier pas de l'assistant PSSI prévu (GOU-1 à GOU-5).

## [1.7.0] — 2026-11

### Ajouts
- **Guides d'accompagnement** (charte §7.4) : lecteur commun `guides.js` (guides 1.2.0) ; une entrée par guide dans **❓ Aide**, cartes dans la page *Guide du module* et sur l'accueil (lisibles sans base ouverte).
- **Guide de débutant « Piloter la sécurité du groupe sans être expert »** (`guides/1-Piloter_le_SMSI.md`) : le SMSI et sa roue (planifier, faire, vérifier, agir), les rôles, la politique et le périmètre, le socle de mesures, les procédures, la revue de direction et le plan d'actions, les questions que le dirigeant doit suivre, erreurs fréquentes, prise en main du module.

### Changements
- `module.json › sources` : `guides.js` ajouté.

### Développement
- Test `tests/test_guides.py`.

## [1.6.0] — 2026-10

### Ajouts
- **Formation et sensibilisation** (ACA-10) : indicateurs publiés par WerbAcademie (`groupe:formations`, aucun nom) lus dans l'espace — carte du tableau de bord (taux de formations à jour par site et du groupe, à renouveler, en retard, jamais suivies, dirigeants à jour, sessions de l'année).
- **Revue de direction** : les indicateurs sont proposés comme **élément d'entrée** (ISO/IEC 27001 § 9.3) et s'ajoutent en un clic aux éléments d'entrée de la revue la plus récente (journalisé) ; déjà ajoutés : signalé.

### Changements
- `groupe:formations` ajouté aux objets lus (`module.json`).

### Développement
- Test `tests/test_formation.py`.

## [1.5.0] — 2026-10

### Ajouts
- **Sélection multiple et archivage** (TRV-4, charte §7.7) dans les rôles, le socle de mesures, les prestataires, le catalogue des procédures, les revues de direction et le plan d'actions : case par ligne, « tout sélectionner », barre **🗄 Archiver**, **♻ Désarchiver**, **🗑 Supprimer**, **✕ Désélectionner**. Une ligne archivée est déplacée dans la réserve de la base (`archives`, date et auteur) : hors publication pour les sites (socle, rôles, prestataires), alertes, tableau de bord et compteurs ; une procédure archivée garde ses fiches.
- **Chercher / remplacer** (TRV-5) : colonne de texte libre choisie (ou toutes), aperçu avant d'appliquer ; identifiants, listes de choix et dates exclus.
- **Largeur des colonnes à la souris** (TRV-6) : poignée au bord des en-têtes, double-clic pour la largeur automatique ; largeurs enregistrées dans la base (`largeurs`), « ↔ Largeurs par défaut ».

### Changements
- Mentions de **WerbIEC62443** (ex-WerbTools_IEC62443, renommé pour suivre WerbNIS2) dans l'aide et la documentation.
- Socle 1.9.0 (au lieu de 1.8.0).

### Développement
- Test `tests/test_tables.py`.

## [1.4.0] — 2026-10

### Ajouts
- **Bandeau commun** (charte §7.6, socle 1.8.0, TRV-7) : **☰** à droite du logo masque ou réaffiche le menu latéral (le contenu prend toute la largeur) ; boutons avec icône **📂 Ouvrir**, **💾 Enregistrer**, **📑 Enregistrer sous…**, **📊 Export Excel** (toute la base : feuille Informations (organisation, politique), rôles, socle de mesures, prestataires, catalogue et fiches de procédure, revues, plan d'actions), **🖨 PDF** (impression de la page affichée ou enregistrement en PDF par le navigateur), **⏏ Fermer**. Sous 1280 px de large, seules les icônes restent (libellé en infobulle).

### Changements
- Socle 1.8.0 (au lieu de 1.7.1).
- `xlsx.js` : version commune des modules WerbSMSI (dates au format date d'Excel, listes déroulantes, feuilles masquées).

### Développement
- Test `tests/test_bandeau.py` ; `tests/test_theme.py` : socle 1.8.0.

## [1.3.0] — 2026-10

### Ajouts
- **Thème clair / sombre** (charte §7.5, socle 1.7.1) : bouton 🖥️ / ☀️ / 🌙 du bandeau — **Auto** (suit Windows, par défaut), **Clair**, **Sombre** ; thème reçu du portail WerbSMSI dans le lien d'ouverture. Rien n'est mémorisé ; impression et exports toujours en clair.

### Changements
- Socle 1.7.1 (au lieu de 1.5.0).
- `style.css` : les couleurs écrites en dur passent en variables. Variables communes complétées (`--navy-fond` pour le bandeau et le bouton principal, `--info-bg`, `--th`, `--champ`) ; variables propres au module avec leur valeur sombre : rubriques, encadrés, voile des fenêtres ; fiche de procédure sur la couleur des cartes ; notifications sur teintes fixes.
- Fenêtres : texte sur la couleur de la carte (lisible en sombre).

### Développement
- Test `tests/test_theme.py` : base d'exemple avec Windows en sombre puis en clair, chaque entrée du menu sans fond clair ni texte sombre en sombre, fiches de procédure, valeurs claires inchangées, cycle du bouton, impression en clair, rien dans le stockage du navigateur.

## [1.2.0] — 2026-10

### Ajouts
- **Verrou commun des bases** (socle 1.5.0, charte §5.7) : à l'ouverture d'une base déjà ouverte par un collègue, choix entre **lecture seule** et **prise de main** ; bandeau permanent « 🔒 Ouvert par Prénom NOM depuis 14:32 » dans l'en-tête. Le fichier est relu à chaque enregistrement, au retour sur l'onglet et chaque minute : si un collègue a pris la main, le bandeau l'indique et l'enregistrement demande confirmation avant de remplacer son travail. Le verrou est retiré à la fermeture et expire 12 h après le dernier enregistrement.
- En lecture seule, les modifications restent possibles en mémoire, mais l'enregistrement demande de reprendre la main (« Enregistrer sous » produit une copie).

### Développement
- `socle.js` 1.5.0 de la charte WerbSMSI.

## [1.1.0] — 2026-10

### Changements
- **Menu latéral commun WerbSMSI** (socle 1.3.0, `WerbSocle.menu`) : les vues sont rangées en catégories repliables, avec emoji, chevron et titre sur **fond de couleur**, comme dans WerbMap et les autres modules. Le repli vaut pour la session : rien n'est conservé dans le navigateur.
- `socle.js` 1.4.0 de la charte WerbSMSI.
- **Ouverture depuis le portail** : le portail WerbSMSI affiche une puce par site (et pour le groupe) sous chaque module ; un clic ouvre ce module avec un lien vers la base. Un bouton « Ouvrir … » demande alors un dossier (espace, site ou dossier du module, au choix) puis ouvre la base, enregistrée ensuite à sa place. Déclaré par `module.json › ouvertureParLien`.
- Catégories : 📊 Tableau de bord, 🏛️ Cadre, 📘 Documentation, 🎯 Pilotage, ⚙️ Base.

### Ajouts
- Menu **❓ Aide › Guide du module** : démarrage, enregistrement et emplacement de la base, intégration WerbSMSI, bon à savoir.
- Bouton **🧪 Base d'exemple** sur l'accueil, à côté de *Ouvrir* et *Nouvelle base* : ouvre en mémoire la base d'exemple intégrée au livrable.
- Base d'exemple étoffée et rattachée au groupe de l'espace de démonstration : politique, 5 rôles, 8 mesures du socle, 3 prestataires, 4 procédures et leurs étapes, 2 revues, 5 actions.

### Développement
- Dépôt source reconstitué depuis le paquet 1.0.0 publié (livrable reconstruit identique octet pour octet).
- `tests/test_menu.py` (Playwright pour Python, Edge) : menu commun et absence d'erreur.

## [1.0.0] — 2026-10

Première version : module **Gouvernance SMSI** de WerbSMSI, au niveau du groupe (charte 1.0).

### Ajouts
- Politique et périmètre, rôles, socle de mesures, prestataires sous contrat cadre, catalogue et fiches de procédure (version rédigée imprimable), revues de direction, plan d'actions, journal des modifications.
- Tableau de bord : indicateurs et points d'attention (revues échues, procédures incomplètes, actions en retard, mesures sans référence, rôles sans titulaire).
- Import des procédures et de leurs étapes depuis une base WerbMap (schémas 3 et 4).
- Intégration WerbSMSI : publication du socle de mesures, des rôles et des prestataires cadre ; lecture des synthèses de conformité et de risques des sites ; application du socle par site et création d'une action corrective depuis un écart.
- Base d'exemple fictive, test de parcours Playwright / Edge (24 contrôles).

### Format de données
- `WERBGOUVERNANCE`, schéma 1, enveloppe WerbSMSI.

---

WerbGouvernance — Développé par @WerbHat
