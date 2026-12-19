# WerbSMSI

> Environnement modulaire de gestion d'un SMSI orienté OT, hors ligne, sur bases JSON
> Version **0.45.0** — portail 1.33.0, socle 1.19.0, 19 modules publiés — Développé par **@WerbHat**

> 🛣️ **Première utilisation ?** Suivez [En route avec WerbSMSI](portail/guides/2-En_route_avec_WerbSMSI.md) : du dossier vide au tableau de bord, station par station (articulation de WerbSMSI, espace, comptes et droits, premières bases, publications). Deuxième guide du menu ❓ Aide du portail, après *Démarrer avec WerbSMSI*.
>
> 🧭 **Dirigeant, ou nouveau dans la cybersécurité ?** Commencez par le guide [Démarrer avec WerbSMSI](portail/guides/1-Demarrer_avec_WerbSMSI.md) : le SMSI en termes simples, qui fait quoi, et une feuille de route réaliste sur douze mois. Il se lit aussi dans le portail (❓ Aide).

---

## Principe

WerbSMSI réunit des outils HTML autonomes sous six rubriques, sur deux niveaux : le **groupe** pilote le SMSI, chaque **site** gère ses actifs, ses analyses, ses exigences et son exploitation.

| Rubrique | Groupe | Site | Modules | État |
|---|:-:|:-:|---|---|
| **Gouvernance SMSI** | ✅ | — | WerbGouvernance : politique (assistant PSSI : document en PDF et Word, approbation, charte utilisateur), rôles, socle de mesures, politiques et leurs règles (dont la politique de configuration), procédures publiées aux sites (`groupe:procedures`), revues, plan d'actions, questionnaire « Lancer la gouvernance » pour la direction | **publié (1.31.0)** |
| | | | WerbReferentiels (module de lecture) : ANSSI, NIST, NIS2, ISO 27001, IEC 62443, CRA, RGPD — cartes, synthèses, sources officielles, tableau de correspondances, réf. croisée exigences × modules WerbSMSI | **publié (1.13.6)** |
| **Analyse des risques** | ✅ | ✅ | WerbEBIOS : EBIOS Risk Manager (5 ateliers, MITRE ATT&CK, rapport Word), échelles fixées par le groupe, biens supports par valeur métier et par SI, analyse d'entreprise au groupe, analyses déclinées par site | **publié (1.28.0)** |
| **Inventaires ICS** | — | ✅ | WerbMap : VLAN, adressage, actifs, flux, points d'entrée, liste des SI et fiche de synthèse (RACI, D / I / C, sauvegardes, risques, schémas, documents), matériel repris des inventaires, versions et mises à jour à appliquer, pastille LEGACY, procédures du groupe, accès aux fiches de dépannage 🛟 | **publié (1.51.0)** |
| | | | WerbAssets : fiches de configuration des assets réseau par type et par zone (pare-feu, switch, brassage des baies, autres équipements et machines), règles de configuration, revues, saisie Excel | **publié (1.31.2)** |
| | | | WerbCartoSI : registre des schémas d'architecture d'un site (exigences couvertes, versions, revues, approbation), modèles Visio de l'entreprise, liens WerbMap, publication `site:cartographies` | **publié (1.18.2)** |
| **Conformité & exigences** | ✅ | ✅ | WerbIEC62443 au groupe (exigences cadre) et par site (zones et conduits, SL, exigences SR/RE) | **publié (1.22.2)** |
| | | | WerbNIS2 : conformité NIS2 d'une entité ou d'un site selon le **référentiel NIS2** (20 objectifs, 152 mesures EI / EE en 28 rubriques), couverture, preuves reprises des autres modules, plan d'actions, rapport, campagnes du groupe | **publié (1.20.0)** |
| | | | WerbPresta : prestataires du site et du groupe — périmètre et actifs, accès, criticité, cahier d'exigences cyber (IEC 62443-2-4, NIS2, ISO 27001), évaluation signée électroniquement (évaluateur et prestataire), consolidation | **publié (1.18.0)** |
| | | | WerbRGPD : registre des traitements, violations de données (72 h), demandes d'exercice des droits, sous-traitants | **publié (1.8.2)** |
| **Exploitation (MCO/MCS)** | ✅ | ✅ | WerbExploitation : registres FWKSI, sauvegardes (solutions, inventaire par SI, fiches, modes opératoires), comptes et profils d'accès, demandes de flux (point d'entrée, pare-feu), matériel et logiciels (PLM, catalogue du groupe, notices, versions de firmware et d'OS), fiches réflexes et de dépannage (PDF direct), coûts MCO/MCS ; au groupe : catalogue, annuaire, campagnes | **publié (1.59.0)** |
| | | | WerbPentest : rapport de test d'intrusion autorisé (mandat, périmètre, vulnérabilités CVSS 3.1, plan de remédiation, rapport Word) | **publié (1.14.2)** |
| | | | WerbRecette : recette réseau et contrôles de non-régression (tests entre machines WerbMap, scripts PowerShell et bash, rapport) | **publié (1.15.2)** |
| | | | WerbExploitAD : suivi d'un annuaire Active Directory — relevés de WerbADHarden (comptes, santé du domaine, GPO), écarts justifiés, évolution dans le temps, ouverture depuis le portail | **publié (0.2.0)** |
| | | | WerbDocTech (niveau groupe) : documentation des constructeurs et éditeurs des produits installés — liste à chercher, prompts par lots pour une IA externe, bibliothèque commune rangée par l'outil, couverture, état publié par modèle (icône 📄 dans les inventaires WerbMap) | **publié (0.2.0)** |
| **Continuité & résilience** | ✅ | ✅ | WerbPCR : plan de continuité informatique (PCI) et plan de reprise informatique (PRI) d'un site | **publié (1.14.2)** |
| | | | WerbVeille : veille sur les menaces et vulnérabilités d'un site — sources RSS, mots-clés tirés des inventaires, kit de collecte, tri des alertes, CISA KEV | **publié (1.16.2)** |
| | | | WerbAcademie : formation et sensibilisation — catalogue, slides HTML et PowerPoint, quiz, sessions, renouvellements, indicateurs publiés sans nom (`groupe:formations`) | **publié (1.13.2)** |
| | | | WerbCyberArcade : jeu de quiz de sensibilisation cyber (guides ANSSI, Cybermalveillance.gouv.fr), défis de l'entreprise publiés par l'équipe SMSI (`groupe:defisCyber`) | **publié (1.11.2)** |

Le portail range aussi les modules selon un **parcours en 7 étapes** : gouverner, connaître son SI, comprendre les risques, maîtriser les exigences, contrôler le terrain, assurer la résilience, faire vivre le SMSI (formation, sensibilisation).

### Outils compagnons et services optionnels

| Outil | Rôle | État |
|---|---|---|
| **WerbOTHarden** | Durcissement des machines OT isolées (PowerShell, hors ligne, sans Active Directory). Autonome ; seul lien : un contrat de données (rapport et plan, schémas dans `charte/schemas`) et les références normatives exportées de WerbReferentiels. Livrable signé dans `outils/WerbOTHarden`. | **publié (0.8.1)** |
| **WerbADHarden** | Annuaires Active Directory (PowerShell 5.1, RSAT, hors ligne) : audit (31 indicateurs), administration encadrée des comptes, catalogue de GPO de durcissement, sauvegardes de GPO ; rapports lus par WerbExploitAD. Validé sur données simulées : essai sur un domaine de test requis avant la production. | **publié (0.1.0)** |
| **WerbSMSI.AI** | Assistant IA local (RAG) : répond sur la démarche SMSI, les modules et les référentiels en citant ses sources. Livré séparément ; **éteint** tant qu'il n'est pas déclaré dans l'espace (`werbsmsi.ia.json`). WerbSMSI reste complet sans IA. | optionnel (0.1.0) |

Le groupe **diffuse** aux sites ses échelles de cotation, ses événements redoutés et son socle de mesures. Les sites **remontent** au groupe des synthèses (niveaux de risque, taux de conformité), jamais leurs détails.

- Chaque module s'ouvre seul dans Edge, a **son propre dépôt git** et **se met à jour indépendamment** des autres.
- Les données sont des fichiers JSON sur un **drive protégé** : la sécurité est celle des dossiers, avec un dossier par site pour cloisonner les droits.
- Le navigateur **ne conserve rien** : pas de cache applicatif, pas de stockage local.
- Les **fichiers exportés** (rapports, classeurs, documents, CSV, PDF) commencent par le code du groupe et celui du site, `SIGLE-SITE_…` (`GDI-LYON_Rapport_EBIOS_2026-11-21.docx`), ou `SIGLE_…` au niveau du groupe ; les titres des documents donnent le **nom** du site plutôt que son code (charte §7.8, socle 1.12.0).
- Les modules échangent par des **fichiers de publication**, un par module (`publications/<module>.json`), écrits seulement sur action *Publier*.
- Les modules @WerbHat partagent le **même menu latéral** (socle de la charte) : catégories repliables avec emoji, chevron et titre sur fond de couleur.
- **Thème clair / sombre** commun (charte §7.5) : bouton 🖥️ / ☀️ / 🌙 du bandeau, Auto suit Windows ; le portail transmet le thème au module qu'il ouvre ; impression toujours en clair.
- Les **listes de choix métier** (types d'actif, périodicités…) peuvent être fixées au groupe et sont héritées par les sites, qui gardent leurs valeurs propres (charte §5.9, socle 1.6.0).

Les règles communes sont dans la **[charte](charte/CHARTE.md)**.

La **table des exigences** (`charte/exigences/`, charte §5.10) dit où chaque identifiant de référentiel (mesure du référentiel NIS2, catégorie `EX-…`, page de WerbReferentiels) est cité dans les modules : à consulter avant de faire évoluer un référentiel (`werb_charte.py impacts` : identifiants supprimés ou modifiés, fichiers et modules à reprendre), à tenir à jour avec `werb_charte.py exigences` ; `werb_charte.py audit` signale une référence cassée ou une citation non déclarée. Sa vue visuelle est le bouton **🔀 Réf. croisée WerbSMSI** de WerbReferentiels (exigences × modules, produite par `exigences`).

---

## Portail

Ouvrir **`portail/WerbSMSI.html`** dans Edge. À l'arrivée, sans espace ouvert, une fenêtre propose d'ouvrir l'**espace de démonstration** livré avec WerbSMSI (`demo/SMSI_GROUPE_DEMO`, groupe fictif, sites LYON et NANTES) : le portail en connaît l'emplacement, affiche et copie son chemin complet, puis ouvre le sélecteur de dossier où il suffit de le coller (un navigateur ne peut pas ouvrir un dossier par son chemin). Le bouton **🧪 Espace de démonstration…** de l'accueil la rouvre.

| Vue | Contenu |
|---|---|
| **👤 Identification** (portail 1.16.0) | À l'ouverture du portail, votre nom (« Prénom NOM ») est demandé **une seule fois** ; le bouton **👤** du bandeau permet de le changer. Les modules ouverts depuis le portail (bouton *Ouvrir* ou puce d'une base) le reprennent pour leur journal, leurs publications et le verrou des bases, **sans afficher leur écran « Votre nom »** (socle 1.10.0, charte §5.5). Espace chargé dans le portail (🔗 Raccourcis), un clic sur la puce d'une base **ouvre directement le module sur cette base**, sans bouton « Ouvrir cette base » à confirmer (portail 1.17.0, socle 1.11.0). Gardé en mémoire seulement, jamais enregistré ; identification déclarative : l'accès aux données reste celui des dossiers du drive. WerbMap garde ses comptes (identifiant et mot de passe) |
| **Accueil : parcours et modules** | Le **parcours en 7 étapes** (portail 1.12.0, d'après l'infographie « Démarrer avec WerbSMSI » : gouverner, connaître son SI, comprendre les risques, maîtriser les exigences, contrôler le terrain, assurer la résilience, faire vivre le SMSI) puis les modules rangés par étape ; l'infographie dans ❓ Aide ; le guide « Démarrer avec WerbSMSI » proposé aux dirigeants et aux débutants, l'état et la version de chaque module, bouton *Ouvrir* vers le livrable publié |
| **🔐 Connexion** (portail 1.22.0) | À l'ouverture d'un espace : identifiant et mot de passe ; un espace sans comptes demande d'abord de **créer le compte administrateur** (administrateur du groupe et de tous les sites). Session de 12 h en mémoire ; les modules ouverts depuis le portail reçoivent un **ticket signé** et ne redemandent rien. Le menu et les pages suivent les droits du compte. Sans espace, le nom seul suffit. Comptes de démonstration : `admin.demo` / Demo-Admin-2026, `tech.demo` / Demo-Tech-2026, `audit.demo` / Demo-Audit-2026. |
| **👥 Comptes et droits** (Administration, administrateur du groupe) | **Matrice** compte × colonne (Groupe, chaque site) : Lecteur, Éditeur ou Administrateur par case, cases colorées, totaux par colonne, contrôles (au moins un administrateur du groupe, site sans éditeur, compte sans droit) ; ajout de compte, nouveau mot de passe, désactivation (jamais de suppression) ; **impression** et **export CSV** pour l'audit ; **journal** des modifications. Fichier `werbsmsi.comptes.json` à la racine (charte §5.11). |
| **📊 Tableau de bord GRC** (portail 1.21.0, menu 📊 Pilotage et audit) | Gouvernance, risques et conformité consolidés à partir des publications, pour le groupe ou un site : chiffres clés, **à traiter** (bloquants puis à surveiller, règles dans le guide *Tableau de bord GRC*), conformité par référentiel (socle, NIS2, IEC 62443), hygiène et exploitation par site, **matrice gravité × vraisemblance** (résiduel ou brut, filtre par case) et fraîcheur des publications. Lecture seule. |
| **🚀 Premiers pas** (portail 1.27.0) | Sans espace ouvert : page épurée (**Ouvrir l'espace** ou **Je commence**) ; questionnaire de profil (néophyte, quelques bases, expérimenté), **feuille de route** visuelle, création guidée de l'espace avec les seuls modules du parcours et, en option, le **cadrage de la direction** (1.30.0). L'espace de démonstration s'ouvre sans mot de passe (1.29.0). |
| **📚 Référentiel documentaire** (portail 1.33.0, menu 📊 Pilotage et audit) | Par site, les documents du SMSI rangés par fonction — *Prescriptif* (politiques, procédures, fiches réflexes, modes opératoires, standards), *Descriptif* (fiches de dépannage, sauvegardes, schémas, applications), *Externe* (prestataires, documentation constructeur) — avec ce qui est publié et un raccourci vers le module qui le tient. Lecture seule. |
| **🗂️ Préparer un audit** (portail 1.33.0, menu 📊 Pilotage et audit) | Profils **NIS2** (entité essentielle ou importante) et **hygiène ANSSI** ; périmètre groupe et sites ; 10 familles de preuves avec éléments publiés et fraîcheur. Produit **un PDF A4 par famille**, accompagné du **détail de chaque base** du périmètre (classeur Excel lu directement dans l'espace, sans ouvrir les modules) et des **pièces complémentaires** ajoutées (procédures signées, exports des modules — WerbNIS2, WerbEBIOS, WerbGouvernance, WerbExploitation et WerbMap les envoient eux-mêmes en un clic, socle 1.19.0 : copiés dans le dossier de la famille), une **synthèse** avec la correspondance exigences → preuves et un **bordereau** (empreintes SHA-256), habillés de l'en-tête et du pied de page du **modèle Word** du groupe (logo, balises `{{…}}`), classification « Diffusion restreinte » par défaut. Écrit, après autorisation, dans le dossier choisi **hors de l'espace**, par défaut en **une seule archive .zip chiffrée AES-256** (mot de passe tiré au hasard, à donner à l'auditeur par un autre canal ; empreinte et fiche de transmission fournies), sur deux niveaux au plus, sans jamais remplacer un fichier (charte §5.6). Guide *Préparer un audit*. |
| **Groupe** (après *Ouvrir l'espace…*) | **Accès rapide aux bases du groupe** en tête de page (cases colorées par étape), sites (lisibles ou fermés par les droits), conformité par site, risques résiduels par site et les plus élevés, socle de mesures × sites, publications et bases du groupe, **bases par module et par site** |
| **Site** | Raccourcis vers les bases du site regroupés par étape (couleur de l'étape), **fiches réflexes** du site (mini-liste triée par priorité, recherche, résumé A4), chiffres clés, bases déclarées (version, dernier auteur, **verrou « ouvert par… »**), bases présentes mais non déclarées (bouton **Déclarer**), base absente à **Retirer** de la déclaration, publications, zones |
| **🚀 Créer mon espace** (Accueil, sans espace ouvert) | Formulaire guidé : organisation, sigle, sites ; crée `SMSI_<SIGLE>` sur le drive (dossiers de rubrique, `werbsmsi.groupe.json`, un `werbsmsi.site.json` par site, `DROITS.md`) |
| **🧱 Créer les bases** (Accueil, administrateur, portail 1.33.0) | Tableau **modules × groupe et sites** regroupé par étape du parcours, avec une ❓ de rappel par module : cocher les bases à créer (case, ligne, colonne ou *modules de mon parcours*), puis **Créer** — le portail vérifie qu'aucune base du module n'existe déjà, écrit la base vide dans le dossier de rubrique (`<Module>_<SITE>.<ext>`), la rattache au groupe et au site, la déclare avec un libellé ; jamais de remplacement. Bouton **📍 Ajouter un site** |
| **❓ Aide** | Les guides du portail dans l'ordre du parcours : **1. Démarrer avec WerbSMSI** (comprendre — dirigeants et débutants : le SMSI en termes simples, rôles, feuille de route sur douze mois), **2. En route avec WerbSMSI** (mettre en place — sept stations : espace, comptes et droits, création des bases, raccourcis, publications), **3. Tableau de bord GRC** (piloter — sources, règles et seuils), **4. Préparer un audit** (auditer — profils, PDF, détail des bases, archive chiffrée), **5. L'assistant IA (optionnel)** ; puis l'infographie, le **📚 Recueil de tous les guides** (portail et modules, `docs/guides/Recueil_guides_WerbSMSI.html`) et À propos. Chaque guide s'ouvre aussi dans un nouvel onglet ; sources dans `portail/guides/` |
| **Vérifier les modules** | Choisir le dossier WerbSMSI : l'empreinte SHA-256 de chaque livrable est comparée à celle enregistrée dans le portail |
| **🛠️ Outils › Modèles de documents** | Inventaire des modèles Word, Visio et Excel (`Modeles_docs/modeles.json`, portail 1.13.0) : rôle, modules qui les utilisent, balises, emplacement dans l'espace, **présent** ou **absent** dans `modeles/` et `modeles/schemas/`. **🛠 Préparer** (portail 1.33.0) : modèle de départ, **génération de l'en-tête Word** (logo, couleur, devise, balises en place), **vérification** d'un fichier (balises trouvées, manquantes, inconnues ; en-tête, pied, logo, numéros de page), **aperçu PDF**, puis **dépôt dans l'espace** par l'administrateur, la version en place archivée dans `modeles/_archives/` |
| **⚙️ Administration › Sauvegarde et restauration** | **Sauvegarder** l'espace complet, le groupe seul ou un site dans une archive `.zip` avec manifeste d'empreintes ; **vérifier** une archive ; **restaurer** fichier par fichier, avec aperçu des écarts, copie préalable des fichiers remplacés et refus sur une base verrouillée (charte §5.8) Bouton **💾 Sauvegarder l'espace** dans le bandeau (portail 1.10.0) : même sauvegarde, en évidence tant qu'aucune archive n'a été créée dans la session, puis « Sauvegardé à hh:mm » ; il lance l'archive directement quand « Réalisée par » (et, si l'archive est chiffrée, le mot de passe) est déjà renseigné, sinon il ouvre la page. **Chiffrement** (portail 1.14.0) : proposé par défaut, archive zip **AES-256** (format WinZip, s'ouvre aussi avec 7-Zip) avec un mot de passe de 12 caractères au moins, gardé en mémoire le temps de la session et jamais enregistré ; mot de passe demandé à la lecture d'une archive chiffrée ; noms des fichiers lisibles, contenu chiffré. |
| **⚙️ Administration › Listes de choix du groupe** | Listes de choix métier déclarées par les modules : ajouter, retirer, renommer des valeurs, puis **publier** `groupe:listes` pour tous les sites (charte §5.9) ; une valeur retirée reste dans un site qui l'emploie, un renommage y est proposé |
| **🛠️ Outils › Outils compagnons** | WerbOTHarden et WerbADHarden : rôle, version, empreinte, emplacement du livrable signé dans `outils/` |
| **⚙️ Administration › Sources publiques** (portail 1.19.0) | Sources publiques du groupe (normes, guides, référentiels, textes, articles) : identifiant `SRC-nnn`, type, éditeur, version, lien ; catalogue de départ repris de WerbReferentiels et WerbIEC62443 ; publication `groupe:sourcesPubliques` |
| **⚙️ Administration › Assistant IA** (portail 1.25.0) | Déclaration facultative de l'assistant WerbSMSI.AI (passerelle locale), test de connexion ; tant qu'il n'est pas déclaré, aucun bouton ni appel réseau |
| **⚙️ Administration › Paramètres** | Réglages du portail communs à l'organisation, enregistrés dans `werbsmsi.groupe.json` (portail 1.11.0). **Modules affichés** : décocher les modules que l'organisation n'utilise pas pour les retirer des pages Accueil, Groupe et Site (une rubrique entièrement masquée disparaît, un renvoi indique le nombre de modules masqués) ; tout est affiché par défaut. Un module masqué reste installé : ses bases restent listées et signalées, la vérification et la sauvegarde l'incluent. Enregistrement explicite, réservé à qui peut écrire `werbsmsi.groupe.json` (équipe du groupe). |

- Menu commun à tous les modules : catégories 🏠 Accueil, 🏢 Groupe et sites (vue d'ensemble du groupe en premier, puis un lien par site), 📊 Pilotage et audit (tableau de bord GRC, référentiel documentaire, préparer un audit), 🛠️ Outils, ⚙️ Administration, ❓ Aide, sur fond de couleur ; titres de cartes et rubriques repérés par un emoji et une couleur.
- **Une puce par site sous chaque module** : 📍 la base du site (un clic ouvre le module sur cette base), grisée si le site n'en a pas, 🔒 si son dossier n'est pas accessible. Avec l'option **🔗 Raccourcis** (barre du portail, active par défaut), le module reçoit le dossier de l'espace et ouvre la base directement ; sinon il demande un dossier (espace, site ou module). La base s'enregistre ensuite à sa place (charte §1 et §5.5).
- Le portail n'écrit que sur action explicite : création d'un espace ou d'un site, déclaration d'une base, restauration choisie fichier par fichier, publication des listes de choix et des sources publiques du groupe dans sa propre publication `publications/werbsmsi.json`, comptes de l'espace, et **dossier d'audit hors de l'espace** après autorisation (charte §5.6, §5.8 et §5.9). Il ne modifie jamais une base ni la publication d'un module hors restauration. L'espace est créé directement par le portail (mêmes fichiers que `werb_charte.py groupe` et `site`).
- Le registre et les manifestes des modules sont **intégrés au portail** à l'assemblage (`werb_charte.py portail`, relancé automatiquement par `publier`). Son empreinte est publiée dans `portail/WerbSMSI.sha256`. Vérifier le portail puis, depuis le portail, les modules forme une chaîne de confiance.
- Comme les modules : hors ligne, CSP stricte, rien dans le navigateur, dossier de l'espace redemandé à chaque session.
- Tests : 15 scénarios Playwright dans `portail/tests/` (Edge installé), sur l'espace de démonstration : `test_portail` (consolidation, puces, ouverture et enregistrement d'une base, création d'espace et de site, déclaration, verrous), `test_debut` (premiers pas et profils), `test_comptes`, `test_grc`, `test_reflexes` (raccourcis, fiches réflexes, référentiel documentaire), `test_audit` (dossier d'audit : modèle Word, PDF, détail des bases, archive chiffrée, rien de remplacé), `test_bases` (création des bases : vérification, dossiers, déclaration, ouverture dans chaque module), `test_sauvegarde`, `test_listes`, `test_sources`, `test_parametres`, `test_modeles`, `test_theme`, `test_guides_niveaux`, `test_assistant`. Tous les tests : `werb_charte.py tester`.

---

## Arborescence

```
WerbSMSI/                       ← code : partage en lecture seule
├── README.md · CHANGELOG.md
├── registre_modules.json       ← rubriques, niveaux, modules (chemin, dépôt, état, version)
├── charte/
│   ├── CHARTE.md               ← règles communes (identité, signature, données, publications, git…)
│   ├── schemas/                ← module, enveloppe, groupe, site, comptes, ia, publication_groupe, publication_site, contrats des outils compagnons
│   ├── exigences/              ← table des exigences : catalogue des référentiels, usages déclarés (charte §5.10)
│   ├── donnees/                ← références normatives exportées pour les outils compagnons
│   ├── modeles/module/         ← squelette d'un module conforme (dont socle.js : fichiers, espace, liens, menu commun, verrou, listes du groupe, thème)
│   └── outils/werb_charte.py   ← nouveau · construire · empreinte · audit · publier · portail · recueil · exigences · impacts · tester · groupe · site · espace
├── portail/                    ← WerbSMSI.html (assemblé), WerbSMSI.sha256, src/ (dont audit.js et audit_correspondances.json), tests/, guides/
├── outils/                     ← outils compagnons signés : WerbOTHarden, WerbADHarden
├── demo/SMSI_GROUPE_DEMO/      ← espace de démonstration fictif (1 groupe + 2 sites, modèles), ouvert depuis le portail
├── Modeles_docs/               ← référence des modèles Word, Visio et Excel, avec leur inventaire (README.md) et synchroniser.py (copies)
├── APK/                        ← application Android WerbVeille Droid signée, son empreinte et un README (mise à disposition ; projet ../WerbVeilleDroid, outils/publier_apk.sh)
├── docs/                       ← supports publics (présentations, guide technique, cartographie des échanges, recueil des guides) ; produits par docs_build/ (non versionné)
└── modules/<rubrique>/<Produit>/   ← paquets publiés (livrable, documentation, empreinte, exemples)

SMSI_<GROUPE>/                  ← données : drive protégé
├── werbsmsi.groupe.json        ← groupe, sites, bases du groupe          (lu par tous)
├── publications/               ← diffusé par les modules du groupe       (lu par tous)
├── DROITS.md                   ← droits d'accès à appliquer
├── werbsmsi.comptes.json       ← comptes et droits de l'espace (charte §5.11)
├── modeles/                    ← modèle Word commun (Modele_entete.docx), modèles Visio (schemas/)
├── groupe/                     ← équipe SMSI groupe seulement
│   └── gouvernance/ · risques/ · conformite/ · exploitation/ · continuite/
└── sites/
    └── <CODE>/                 ← équipe du site (+ lecture groupe)
        ├── werbsmsi.site.json
        ├── publications/       ← partagé dans le site et remonté au groupe
        └── inventaires/ · risques/ · conformite/ · exploitation/ · continuite/
```

---

## Utilisation de l'outil de charte

Prérequis : Python 3.10 ou plus récent, sans bibliothèque supplémentaire.

```powershell
# Créer un module conforme (dans son propre dépôt)
python charte\outils\werb_charte.py nouveau --id werbexemple --produit WerbExemple --rubrique exploitation --description "…" --dest D:\Git\WerbExemple

# Dans le dépôt du module : assembler, signer, contrôler, publier dans WerbSMSI
python charte\outils\werb_charte.py construire D:\Git\WerbExemple
python charte\outils\werb_charte.py empreinte  D:\Git\WerbExemple
python charte\outils\werb_charte.py audit      D:\Git\WerbExemple
python charte\outils\werb_charte.py publier    D:\Git\WerbExemple

# Contrôler tous les paquets publiés
python charte\outils\werb_charte.py audit

# Table des exigences : catalogue des référentiels et réf. croisée (reconstruire WerbReferentiels si elle change)
python charte\outils\werb_charte.py exigences

# Lancer les tests du portail et de tous les dépôts de modules (ou : tester portail werbmap ../WerbEBIOS)
# Prérequis : python -m pip install playwright (les tests pilotent Microsoft Edge)
python charte\outils\werb_charte.py tester

# Créer l'espace de données du groupe, ajouter les sites, contrôler la cohérence
python charte\outils\werb_charte.py groupe --dest "D:\Drive\SMSI_GDI" --organisation "Groupe …" --sigle GDI
python charte\outils\werb_charte.py site   "D:\Drive\SMSI_GDI" --code LYON --nom "Usine de Lyon"
python charte\outils\werb_charte.py espace "D:\Drive\SMSI_GDI"
```

---

## Feuille de route

1. ✅ Charte, schémas, modèles et outil d'audit ; organisation groupe / sites ; publications par module.
2. ✅ WerbIEC62443 1.3.0 : module de référence, publié.
3. ✅ Portail `WerbSMSI.html` 1.0.0 (lecture seule) : rubriques, vue groupe et consolidation, vues site, vérification des empreintes.
4. ✅ WerbMap 1.2.0 : rien dans le navigateur, CSP, base au schéma 4 (chaîne d'intégrité conservée), publication des zones (SL-T), conduits et actifs, reprise par WerbIEC62443.
   Reste : transférer les procédures SMSI à WerbGouvernance.
5. ✅ WerbGouvernance 1.0.0 : politique, rôles, socle de mesures publié pour tous les sites, procédures (import depuis WerbMap), revues, plan d'actions alimenté par les écarts des sites.
6. ✅ Menu latéral commun (socle 1.3.0) dans WerbMap 1.3.0, WerbGouvernance 1.1.0 et WerbIEC62443 1.4.0 ; dépôts sources reconstitués depuis les paquets publiés.
7. ✅ WerbExploitation 1.0.0 : les huit registres FWKSI, actifs publiés par WerbMap (enrichis : famille, emplacement, OS) proposés par thème.
   Reste : retrait des procédures de WerbMap au profit de WerbGouvernance.
8. ✅ Portail 1.1.0 : mise en place guidée (espace, sites, nouveau module), bases par site sous chaque module avec ouverture directe dans le module, déclaration des bases.
9. ✅ WerbEBIOS 1.0.0 : EBIOS Risk Manager conforme à WerbSMSI (menu commun, aide, liens du portail, rapport Word, MITRE ATT&CK).
10. ✅ WerbReferentiels 1.0.0 : premier module de lecture (sans base) ; un dossier par référentiel, carte mentale, tableau de correspondances. Portail 1.1.1, lecteur de guides 1.1.0 (dossiers, liens entre pages).
    Plus tard : base groupe des référentiels applicables par entité (NIS2 : entité essentielle ou importante), reprise par WerbGouvernance.
11. ✅ WerbNIS2 1.0.0 : audit NIS2 repris du classeur « Règles et audits NIS2 » (fiche entité et site, 20 règles, grille cotée, couverture, plan d'actions, rapport).
    Reste : remontée de la conformité NIS2 au groupe (objet d'échange dédié dans la charte).
12. ✅ WerbPentest 1.0.0 : rapport de test d'intrusion autorisé (rubrique Exploitation), outil de reporting — mandat, vulnérabilités CVSS 3.1, remédiation, rapport Word, aide-mémoire de méthodologie (sans exécution).
13. ✅ WerbAssets 1.0.0 : fiches de configuration reprises du classeur « Fiche configuration asset » (pare-feu, switch, brassage des baies, autres assets), assets publiés par WerbMap rangés par type et par zone, procédure de sécurisation, saisie Excel avec rapport d'import.
14. ✅ WerbRecette 1.0.0 : recette réseau reprise du classeur « État des lieux des tests réseau » ; tests entre machines WerbMap (dont les flux qui doivent être bloqués), modèles par rôle, référence et contrôles comparés, scripts de test PowerShell et bash générés pour les lignes choisies, import des résultats, rapport.
    Plus tard : tests proposés depuis la matrice de flux de WerbMap (objet d'échange à publier).
15. ✅ Listes de choix du groupe héritées par les sites : ✅ charte §5.9, `module.json › listes`, fusion dans le socle 1.6.0 ; ✅ portail 1.4.0 (⚙️ Administration › Listes de choix du groupe).
    ✅ WerbExploitation 1.2.0, WerbMap 1.6.0, WerbAssets 1.1.0 et WerbPentest 1.2.0 (avec une page Référentiels), WerbRecette 1.1.0 (rôles des machines).
16. ✅ Thème clair / sombre : socle 1.7.1, charte §7.5, portail 1.5.1, lecteur de guides 1.2.0 ; les 10 modules (WerbGouvernance 1.3.0, WerbReferentiels 1.1.0, WerbEBIOS 1.3.0, WerbMap 1.7.0, WerbAssets 1.2.0, WerbIEC62443 1.8.0, WerbNIS2 1.2.0, WerbExploitation 1.3.0, WerbPentest 1.3.0, WerbRecette 1.3.0).
17. ✅ WerbMap 1.8.0 : zone d'un actif réseau (référence, conflits avec la Matrice VLAN signalés). WerbMap 1.9.0 : Inventaires › Liste des SI, fiche de synthèse d'un SI (VLAN, D / I / C sur l'échelle EBIOS du groupe, flux et VLAN en échange calculés, RACI, risques, priorités), export Word au modèle d'entreprise ; base au schéma 5.
    ✅ Fiche SI alimentée par les autres modules (MAP-7.4) : risques EBIOS (WerbMap 1.13.0, WerbEBIOS 1.4.0), registre des sauvegardes (WerbExploitation 1.7.0, WerbMap 1.18.0), remédiations des tests d'intrusion (WerbPentest 1.6.0, WerbMap 1.19.0), par le TAG des actifs. Plus tard : score de risque calculé (MAP-8).
18. ✅ WerbCartoSI 1.0.0 : registre des schémas d'architecture d'un site, classé par catégorie d'exigence (couverture, revue, approbation, liens vers les fichiers).
    ✅ WerbCartoSI 1.1.0 : modèles Visio (groupe et site) et création d'un schéma depuis un modèle. 1.2.0 : liens WerbMap, couverture des SI, historique des versions. 1.3.0 : publication `site:cartographies`, lue par le portail 1.9.0.
    ✅ WerbMap 1.24.0 : schémas d'architecture dans la fiche SI (`site:cartographies`).
    ✅ WerbNIS2 1.7.0 : couverture des schémas proposée en preuve de 18 points de la grille d'audit d'un site.
    Non retenu pour l'instant : WerbIEC62443 (exigences par projet).
19. ✅ WerbRGPD 1.0.0 : conformité RGPD d'un site (registre, violations, demandes, sous-traitants) ; référentiel RGPD dans WerbReferentiels 1.4.0.
    Plus tard : analyse d'impact structurée, consolidation pour le DPO du groupe.
20. ✅ Parcours en 7 étapes, premiers pas par profil, guides « En route » et « Démarrer », recueil de tous les guides (portail 1.12.0 à 1.27.0).
21. ✅ Comptes et droits de l'espace, tickets signés transmis aux modules (portail 1.22.0, socle 1.13.0, charte §5.11).
22. ✅ Tableau de bord GRC (portail 1.21.0) ; référentiel documentaire et dossier d'audit NIS2 / ANSSI en PDF (portail 1.33.0).
23. ✅ Assistant IA optionnel WerbSMSI.AI, éteint par défaut (portail 1.25.0 à 1.26.2, charte §5.12).
24. ✅ Outils compagnons WerbOTHarden et WerbADHarden (contrats de données), module WerbExploitAD.
25. ✅ WerbDocTech 0.1.0 : bibliothèque commune de documentation constructeur.
    Plus tard : script de téléchargement (0.2.0), publication des comptages (objet de charte à autoriser).
26. Export par module au format audit, pour joindre les pièces détaillées au dossier d'audit.

---

**WerbSMSI** — Développé par **@WerbHat**
