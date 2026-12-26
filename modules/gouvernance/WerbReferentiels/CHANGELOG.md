# Changelog — WerbReferentiels

Toutes les évolutions notables de WerbReferentiels sont consignées ici.
Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), numérotation [SemVer](https://semver.org/lang/fr/).


## [1.17.2] — 2026-12

### Modifié
- Référence croisée mise à jour : la procédure PRO-INT-001 de WerbGouvernance 1.36.0 (intégration d'un nouvel actif) cite ISO/IEC 27001 (A.5.9, A.8.9, A.8.20, A.8.22, A.8.32) et IEC 62443-3-2.

## [1.17.1] — 2026-12

### Modifié
- **Socle 1.26.0 et guides 1.5.0** : images en Base64 affichées dans les guides et les textes Markdown (figure ou image en ligne ; une image externe en https reste un lien) ; éditeur Markdown commun prêt pour les images (🖼 Image, collage, glisser-déposer, jetons courts). Aucun changement dans la base ni dans les échanges.

## [1.17.0] — 2026-12

### Ajouts
- **Repères dans les tables (socle 1.25.0)** : dans toutes les listes, la ligne sélectionnée (clic ou saisie) est teintée sur toute sa largeur avec un liseré à gauche et le reste après chaque modification ; les flèches ↑ ↓ passent à la ligne précédente ou suivante (hors saisie dans un champ) ; lignes cochées et survol légèrement teintés ; l'en-tête reste visible au défilement vertical ; la case à cocher et la colonne d'identification restent visibles au défilement horizontal, et 📌 dans un en-tête fige les colonnes jusqu'à celle-ci (réglage de la session). Rien à l'impression.

## [1.16.0] — 2026-12

### Ajouts
- **Rangement automatique de la base (socle 1.23.0)** : au premier enregistrement d'une base rattachée à l'espace WerbSMSI, le module propose de la ranger à sa place — dossier de sa rubrique au groupe ou sur le site, nom normalisé comme « Créer les bases » du portail, jamais d'écrasement (suffixe _2, _3…) — puis la déclare dans `werbsmsi.site.json` ou `werbsmsi.groupe.json` (relu juste avant l'écriture). « Choisir un autre emplacement » ouvre le sélecteur dans le bon dossier.

## [1.15.0] — 2026-12

### Modifié
- **Socle 1.21.0 — base d'origine des publications** : chaque élément publié porte `base`, le chemin dans l'espace de la base qui l'a publié ; le portail écarte un élément dont la base a disparu ou a été renommée, et son outil « Nettoyage de l'espace » le retire après sauvegarde.

## [1.14.0] — 2026-12

### Modifié
- **Bandeau (socle 1.20.0)** : titre du module en 18 px, sans sous-titre dessous, bouton du thème tout à droite, comme dans les autres modules.

## [1.13.6] — 2026-12

### Modifié
- **Référence croisée régénérée** (`werb_charte.py exigences`) : WerbDocTech 0.1.0 publié ; mises à jour des guides de WerbExploitation 1.59.0 (sauvegardes, fiches, modes opératoires).

## [1.13.5] — 2026-12

### Modifié
- **Référence croisée régénérée** (`werb_charte.py exigences`) : citations des modules publiés le 2026-12-16 (WerbGouvernance 1.31.0, WerbExploitation 1.59.0, WerbPresta 1.17.0).
- **Bandeau sur le modèle WerbMap** (socle 1.18.0) : tout sur une ligne — logo, ☰, icône et nom du module, sous-titre à côté du nom (masqué sous 1700 px de large).

## [1.13.4] — 2026-12

### Corrigé
- **Assistant IA optionnel** : le module n'activait pas l'assistant (`WerbSocle.ia.activer`), contrairement aux autres modules ; le bouton « Demander à l'assistant » apparaît désormais quand un assistant est déclaré dans l'espace. Contexte transmis limité à l'écran (ni site, ni niveau). La politique de sécurité de la page (CSP) autorise, comme dans les autres modules, la seule adresse de l'assistant (`https://127.0.0.1:8443`, `https://werbsmsi-ai.interne:8443`). Rien sans déclaration.

## [1.13.3] — 2026-12

### Modifié
- **Référence croisée** régénérée (`werb_charte.py exigences`) : la politique modèle « Configuration des équipements réseau » de WerbGouvernance 1.30.0 cite des exigences IEC 62443-3-3 et des mesures de l'annexe A d'ISO/IEC 27001 ; aucun changement de contenu des référentiels.

## [1.13.2] — 2026-12

### Modifié
- **Référence croisée** régénérée (`werb_charte.py exigences`) après la publication du module **WerbExploitAD** (suivi Active Directory), qui ne cite aucun référentiel : liste des modules à jour, aucun changement de contenu des référentiels.

## [1.13.1] — 2026-12

### Modifié
- **Nom du site ouvert dans le bandeau** : puce sombre cerclée de jaune, texte **jaune vif** gras (contraste supérieur à 8:1), lisible en thème clair comme en thème sombre (le bandeau reste bleu nuit dans les deux). Socle 1.17.1.

## [1.13.0] — 2026-12

### Ajouté
- **ISO/IEC 27001 : guide approfondi en six fascicules** pour accompagner un novice : 1. enjeux, famille 27000, version 2022 ; 2. les clauses 4 à 10 (exigences, informations documentées, preuves, pièges) ; 3. gestion des risques selon l'**ISO/IEC 27005:2022** (deux approches, critères, options de traitement, déclaration d'applicabilité, plan de traitement, risque résiduel, registre, exemple complet) ; 4 et 5. **les 93 mesures de l'Annexe A, une par une** (en clair, preuves typiques, correspondance avec la version 2013 relevée dans le guide ISACA, 11 mesures nouvelles signalées, recoupements avec ANSSI, IEC 62443, ReCyF) ; 6. mise en œuvre, audit interne, revue de direction, certification, transition 2013 → 2022, cas pratique, questionnaire, glossaire, sources et limites. Carte et sources ISO 27001 complétées.

## [1.12.1] — 2026-12

### Corrigé
- ANSSI : les pages sur les systèmes industriels avaient toutes le même intitulé dans le menu (le lecteur ne garde que le texte avant le tiret). Titres distincts ; panorama des publications placé juste après l'hygiène ; détection, IIoT et prestataires regroupés avec les pages industrielles.

## [1.12.0] — 2026-12

### Ajouté
- **ANSSI, systèmes industriels : les autres guides** : panorama des publications (référence, date, statut, quel guide lire pour quoi, guides remplacés), **doctrine de détection** (ANSSI-PA-084), **approche SSI pour l'IIoT** (ANSSI-PG-109, 2025), **prestataires d'intégration et de maintenance** (2016), guide de **formation** (2015). Carte et sources ANSSI complétées.

## [1.11.1] — 2026-12

### Modifié
- IEC 62443 : titres des cinq fascicules du guide approfondi raccourcis et distincts dans le menu.

## [1.11.0] — 2026-12

### Corrigé
- **ANSSI, systèmes industriels** : la page de classification décrivait la méthode de 2014 (trois classes, gravité et vraisemblance). Elle est réécrite d'après la **version 2.0** (ANSSI-PA-107, mars 2025) : quatre classes, gravité maximale sur quatre échelles, trois activités, surclassement, dépendances fonctionnelles, lien avec EBIOS Risk Manager et l'IEC 62443.

### Ajouté
- **ANSSI, systèmes industriels** (guide de mesures détaillées v2.0, ANSSI-PA-108, novembre 2025) : faiblesses courantes d'une installation, mesures organisationnelles et mesures techniques par thème, **liste de contrôle des 223 entrées (214 recommandations et 9 variantes) par classe C1 à C4**, correspondance ANSSI ↔ IEC 62443 (parties 2-1 et 3-3).
- **ANSSI, bases de l'informatique** : les 42 mesures d'hygiène une par une (standard, renforcé, recoupements), sauvegarde (fondamentaux), journalisation, ordinateurs reconditionnés et fin de vie, fiches réflexes CERT-FR (index, licence CC BY-NC-SA respectée).
- **NIS2** : **ReCyF** (référentiel cyber France v2.5 du 17/03/2026 : 20 objectifs, 152 moyens acceptables de conformité, piliers, entités importantes et essentielles) et fiches « ReCyF en pratique » (gestion des identités, architectures sécurisées).
- Cartes ANSSI et NIS2 et pages de sources mises à jour (licences, exceptions).

## [1.10.0] — 2026-12

### Ajouté
- **IEC 62443 : guide approfondi en cinq fascicules** pour accompagner un novice jusqu'au détail de chaque partie (1-1, 2-1, 2-3, 2-4, 3-1, 3-2, 3-3, 4-1, 4-2), des 7 exigences fondamentales et des 51 exigences système, avec certifications, cas pratique, questionnaire et glossaire ; trois schémas ; liens ajoutés à la carte et aux sources de la page IEC 62443.

## [1.9.3] — 2026-12

### Modifié
- Socle 1.17.0 : niveau de lecture des guides transmis par le portail.

## [1.9.2] — 2026-12

### Modifié
- Bandeau : Bandeau harmonisé entre les 17 modules (audit) : une seule ligne de 62 px, même fond bleu, titre 15 px gras, nom du site en puce sous le titre (tronquée avec infobulle), boutons 13 px dont les libellés sont masqués sous 1700 px de large (socle 1.16.0).

## [1.9.1] — 2026-12

### Modifié
- Bandeau : nom du site ouvert plus lisible dans le bandeau (puce claire, texte blanc gras de 15 px) (socle 1.16.0).

## [1.9.0] — 2026-12

### Modifié
- Socle de la charte aligné sur la version 1.16.0 (1.14.0 auparavant).

### Corrigé
- Saisie d'une date au clavier : le champ calendrier ne réaffiche plus la page dès le premier chiffre de l'année (retour à l'an 2).

## [1.8.1] — 2026-12

### Modifié
- **Nouveau logo WerbHat** dans le bandeau et les documents du module (socle de la charte : image intégrée, hors ligne).

## [1.8.0] — 2026-11

### Modifications
- Socle 1.14.0 (comptes de l'espace, charte §5.11) : module de lecture sans base, rien ne change pour l'utilisateur ; s'il ouvre un espace qui a des comptes, la connexion est demandée comme dans les autres modules.

### Développement
- Socle 1.14.0 ; tests : espace de démonstration copié sans ses comptes (identification par le nom), socle 1.14.0.

## [1.7.2] — 2026-11

### Changements
- **Réf. croisée WerbSMSI** régénérée : WerbCyberArcade 1.8.0 — mesures du guide d'hygiène citées par ses défis et par son attestation de sensibilisation (mesure 2), NIS2 4.2-EI/EE (programme de sensibilisation), ISO/IEC 27001 A.6.3.

## [1.7.1] — 2026-11

### Changements
- **Réf. croisée WerbSMSI** régénérée : le nouveau module **WerbCyberArcade** (jeu de sensibilisation) reprend des mesures du guide d'hygiène de l'ANSSI dans ses défis « au travail ».

## [1.7.0] — 2026-11

### Ajouts
- **Sections selon la nature des exigences** : **⚖️ Réglementation** — obligatoire (NIS2, CRA, RGPD), **📐 Normes** — volontaires et certifiables (ISO/IEC 27001, IEC 62443), **🧰 Guides et cadres** — recommandés (ANSSI, NIST). L'accueil s'ouvre sur un bandeau des trois natures (clic : défilement jusqu'à la section) ; chaque section rappelle sa portée et la question à se poser (« Suis-je concerné ? », « Comment le démontrer à un tiers ? », « Par où commencer ? ») ; le menu porte les mêmes en-têtes.
- **Référentiel IEC 62443** (`referentiels/5-IEC_62443/`), juste après ISO/IEC 27001 : carte (séries 1-x à 4-x, notions de zone, conduit, SL-T / SL-C / SL-A, 7 exigences fondamentales, qui fait quoi et où dans WerbSMSI), guide complet, checklist d'audit, plan de mise en œuvre, modèles et registres (repris des guides de WerbIEC62443), sources officielles. Liens depuis le tableau de correspondances.

### Changements
- **Dossiers renumérotés dans l'ordre des sections** : 1-NIS2, 2-CRA, 3-RGPD, 4-ISO_27001, 5-IEC_62443, 6-ANSSI, 7-NIST. Les adresses des pages changent (`#guide:3-rgpd-…` au lieu de `#guide:6-rgpd-…`) : liens de WerbRGPD (1.4.1) et table des exigences de la charte mis à jour ; réf. croisée régénérée.

## [1.6.3] — 2026-11

### Changements
- **Réf. croisée WerbSMSI** régénérée : WerbIEC62443 1.15.0 cite désormais les catégories de schémas de WerbCartoSI (EX-CARTO, EX-RESEAU, EX-ZONES, EX-FLUX, EX-ACCES, EX-REPRISE) pour proposer des éléments de preuve aux exigences IEC 62443-3-3.

## [1.6.2] — 2026-11

### Changements
- Réf. croisée WerbSMSI : le référentiel est affiché « NIS2 », sans numéro de version (tuile et titre de la matrice) ; la tuile n'a plus de sous-titre quand il répète son nom.

## [1.6.1] — 2026-11

### Changements
- Réf. croisée WerbSMSI : le référentiel des mesures EI / EE est nommé **NIS2** (tuile, matrice, aide), clé `nis2` de la table des exigences.

## [1.6.0] — 2026-11

### Ajouts
- **🔀 Réf. croisée WerbSMSI** (bouton de l'accueil et entrée du menu 🧭 Référentiels) : où chaque exigence est utilisée dans les modules WerbSMSI, pour le référentiel NIS2, l'annexe A d'ISO/IEC 27001:2022, IEC 62443-3-3 (SR, RE), IEC 62443-3-2 (ZCR), le guide d'hygiène de l'ANSSI et les catégories `EX-…` de WerbCartoSI.
  - **Vue d'ensemble** : carte de chaleur modules × référentiels (nombre d'identifiants utilisés, ◆ référentiel embarqué ou défini par le module) ; un clic ouvre la matrice filtrée sur le module.
  - **Tuiles** par référentiel avec la part des exigences reprises dans les modules.
  - **Matrice** exigences × modules, groupée par objectif, thème ou FR : ◆ référentiel embarqué, ● citation déclarée, ○ repère cité dans un texte ; colonne Σ (modules qui reprennent l'exigence) ; filtres texte, reprises / non reprises, module, attendu EI / EE (NIS2) ; une ligne se déplie sur le texte de l'exigence et les fichiers qui la citent (lien direct vers les pages de WerbReferentiels).
  - Données : `sources/src/croisee.js`, **produit** par la charte WerbSMSI (`werb_charte.py exigences`, table des exigences §5.10) et figé à la construction : le module reste autonome, sans lecture de fichier à l'exécution.

## [1.5.1] — 2026-11

### Changements
- CRA — *Résumé des articles* : chaque article ou groupe d'articles devient un **sous-titre** (« Article 1 — Objet »), séparé de son texte descriptif, et apparaît dans le sommaire de la page.

## [1.5.0] — 2026-11

### Ajouts
- **CRA — Résumé des articles** (`referentiels/5-CRA/7-Resume_des_articles.md`) : table des 8 chapitres ; résumé chapitre par chapitre (articles 1 à 71 : objet, champ, catégories de produits, obligations des fabricants, signalement 24 h / 72 h / rapport final, importateurs et distributeurs, logiciels libres, conformité et marquage CE, organismes notifiés, surveillance du marché, actes délégués, sanctions, dispositions transitoires et calendrier) ; les 8 annexes ; les articles qui comptent pour un site industriel ; résumé en une phrase. Ajouté à la carte CRA.

## [1.4.0] — 2026-11

### Ajouts
- **Référentiel RGPD** (`referentiels/6-RGPD/`, règlement (UE) 2016/679) : carte ; *Comprendre le RGPD* (donnée personnelle, traitement, responsable, sous-traitant, CNIL, sanctions, principe de responsabilité, liens avec NIS2, ISO 27001 et 27701) ; *Principes et bases légales* (article 5, article 6 avec exemples industriels, données sensibles, durées de conservation recommandées) ; *Droits des personnes* (information, droits des articles 15 à 22, délai d'un mois, cas fréquents) ; *Obligations du responsable* (registre article 30, protection dès la conception, AIPD et neuf critères, violations et 72 h, sous-traitants article 28, transferts, DPO) ; *Sécurité des données et cybersécurité* (article 32, double notification CNIL et ANSSI, correspondance ISO 27001 et 27701, modules WerbSMSI) ; *Cas industriels* (badges, vidéosurveillance, biométrie, journaux des opérateurs, géolocalisation, télémaintenance, visiteurs, santé au travail) ; *Modèles et check-lists* (fiche du registre, check-list de site, procédure de violation, réponse aux demandes, contrat de sous-traitance) ; sources officielles. Renvois vers le module WerbRGPD.

## [1.3.0] — 2026-11

### Ajouts
- **Référentiel CRA** (`referentiels/5-CRA/`, règlement (UE) 2024/2847 sur la cyberrésilience) : carte ; *Comprendre le CRA* (produits concernés et exclus, calendrier — signalement depuis le 11 septembre 2026, application complète le 11 décembre 2027 —, sanctions, liens avec NIS2, IEC 62443, règlement « machines ») ; *Qui est concerné, et comment* (fabricant, importateur, distributeur ; intégrateur ou constructeur de machines : quand devient-on fabricant ; acheteur et exploitant ; classes par défaut, importante I et II, critique ; évaluation de la conformité) ; *Les exigences essentielles* (annexe I parties I et II expliquées avec les preuves attendues, signalement 24 h / 72 h / rapport final, correspondance IEC 62443-4-1 et 4-2) ; *Mettre en œuvre : le fabricant* (feuille de route en 10 étapes, documentation technique, période de support) ; *Mettre en œuvre : l'acheteur et l'exploitant* (inventaire, exigences d'achat, suivi avec les modules WerbSMSI, indicateurs) ; *Modèles et check-lists* (fiche produit, registre, check-lists, clause contractuelle, plan de signalement, tableau de bord) ; sources officielles.

### Changements
- Socle 1.9.0 (au lieu de 1.8.0).

### Développement
- `tests/test_theme.py` : socle 1.9.0 ; le référentiel CRA est contrôlé par `tests/test_referentiels.py` (une catégorie et des pages par dossier).

## [1.2.0] — 2026-10

### Ajouts
- **Bandeau commun** (charte §7.6, socle 1.8.0, TRV-7) : **☰** à droite du logo masque ou réaffiche le menu latéral ; **🖨 PDF** imprime la page affichée ou l'enregistre en PDF (module de lecture : ni base à ouvrir, ni export Excel). Recherche et thème restent dans le bandeau.

### Changements
- Mentions de **WerbIEC62443** (ex-WerbTools_IEC62443, renommé pour suivre WerbNIS2) dans l'aide et la documentation.
- Socle 1.8.0 (au lieu de 1.7.1).

### Développement
- Test `tests/test_bandeau.py` ; `tests/test_theme.py` : socle 1.8.0.

## [1.1.0] — 2026-10

### Ajouts
- **Thème clair / sombre** (charte §7.5, socle 1.7.1) : bouton 🖥️ / ☀️ / 🌙 du bandeau — **Auto** (suit Windows, par défaut), **Clair**, **Sombre** ; thème reçu du portail WerbSMSI dans le lien d'ouverture. Rien n'est mémorisé ; impression et exports toujours en clair.

### Changements
- Socle 1.7.1 (au lieu de 1.4.0) et lecteur de guides 1.2.0 (thème sombre du lecteur, charte §7.4).
- Bouton du thème placé dans le bandeau (`#werb-theme`), à côté de la recherche : ce module de lecture n'a pas de bandeau de verrou.
- `style.css` : les couleurs écrites en dur passent en variables, avec leur valeur sombre : champ de recherche du bandeau, code, surlignage des résultats (`--surligne`), cartes des référentiels, puces, carte mentale et arborescence (nœuds de tête sur `--navy-fond` sous texte blanc, nœuds de second niveau `--rf-bord-2`, traits `--rf-trait`).
- Teintes des référentiels (accueil, fil d'Ariane) : `WerbSocle.teinteCss`, qui suit le thème, au lieu de `WerbSocle.TEINTES`.

### Développement
- Test `tests/test_theme.py` : module ouvert avec Windows en sombre puis en clair, chaque entrée du menu (accueil, cartes et pages des référentiels) sans fond clair ni texte sombre en sombre, carte mentale et arborescence, valeurs claires inchangées, cycle du bouton, impression en clair, rien dans le stockage du navigateur.

## [1.0.0] — 2026-10

### Ajouts
- Premier module de lecture de WerbSMSI (rubrique Gouvernance, niveau groupe) : aucune base, aucune publication.
- Référentiels **ANSSI** (carte, 42 mesures d'hygiène, classification des systèmes industriels, sources), **NIST** (carte du CSF 2.0 et ses 22 catégories, guide, checklist d'audit, plan de mise en œuvre, modèles et registres, sources), **NIS2** (carte, obligations des articles 20, 21 et 23 avec preuves attendues, sources) et **ISO/IEC 27001** (carte, guide ISO/IEC 27000, sources).
- **Tableau de correspondances** NIS2 ↔ ISO/IEC 27001:2022 ↔ NIST CSF 2.0 ↔ IEC 62443 ↔ ANSSI, avec le module WerbSMSI où se trouve la preuve, et vue par domaine pour un site industriel.
- Menu à une catégorie par dossier de `referentiels/` ; carte de chaque référentiel en carte mentale, arborescence ou liste ; liens entre pages ; recherche plein texte ; bouton Précédent du navigateur.
- Test Playwright `tests/test_referentiels.py`.

---

WerbReferentiels — Développé par @WerbHat
