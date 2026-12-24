# Changelog — WerbCyberDoc

Toutes les évolutions notables de WerbCyberDoc sont consignées ici.
Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), numérotation [SemVer](https://semver.org/lang/fr/).

## [0.6.0] — 2026-12

### Ajouts
- **Images dans l'éditeur de fiches** (analyse `docs_build/conception/Analyse_images_markdown.md`, décisions du 2026-12-24) : bouton **🖼 Image**, **coller** une capture, **glisser** un fichier ; image réduite à 1 600 px de large et recompressée (PNG pour les captures et schémas, JPEG pour les photos), 2 Mo par image et 10 Mo par fiche au plus ; écrite dans la fiche en Base64. Dans la zone de saisie, la donnée est remplacée par un **jeton court** (`«ab12cd»`) ; **⟷ Base64 complet** montre les données réelles. La fiche enregistrée contient toujours les données complètes.
- **Export Word d'une fiche** (éditeur et catalogue) : cartouche (identifiant, version, statut, type, propriétaire), texte et images, habillé du **modèle de l'entreprise** (Intégration WerbSMSI › Modèle de l'entreprise : modèle commun de l'espace ou fichier, gardé dans la base ; balises TITRE, REFERENCE, VERSION, DATE, ORGANISATION, SITE, PROJET, MOA). Bibliothèques Word embarquées.
- **Export PDF** : images de la fiche intégrées (converties en JPEG).
- **Socle 1.26.0 et guides 1.5.0** : les images en Base64 d'une fiche Markdown (`![légende](data:image/png;base64,…)`) s'affichent, en figure légendée agrandie au clic ou dans une phrase ; une image web n'est jamais chargée et devient un lien « image externe non affichée ».

### Corrigé
- Éditeur : un document validé ou obsolète dont le fichier est introuvable n'affiche plus le modèle de départ comme une « modification non enregistrée » : message « Fichier introuvable », fiche figée.

## [0.5.0] — 2026-12

### Ajouts
- **Repères dans les tables (socle 1.25.0)** : dans toutes les listes, la ligne sélectionnée (clic ou saisie) est teintée sur toute sa largeur avec un liseré à gauche et le reste après chaque modification ; les flèches ↑ ↓ passent à la ligne précédente ou suivante (hors saisie dans un champ) ; lignes cochées et survol légèrement teintés ; l'en-tête reste visible au défilement vertical ; la case à cocher et la colonne d'identification restent visibles au défilement horizontal, et 📌 dans un en-tête fige les colonnes jusqu'à celle-ci (réglage de la session). Rien à l'impression.

## [0.4.0] — 2026-12

### Ajouts
- **Propositions reçues** (menu **📝 Fiches Markdown**, compteur des fiches en attente) : fiches techniques rédigées par une IA dans WerbDocTech à partir de la documentation officielle, validées techniquement par un éditeur du groupe (`groupe:propositionsDocs`, lu à chaque connexion de l'espace). **👁 Lire** ; **✅ Accepter** : document de niveau 4 créé en **brouillon** (type selon la fiche, groupe, origine « WerbDocTech · fiche générée », validation et sources dans le commentaire et l'historique), texte rangé dans `groupe/documents/4-documents-techniques/DOC-4-<nnnn>.md` sans l'en-tête de provenance, fichier proposé retiré de `_a_valider/` ; une fiche reprise pour une version plus récente devient une **nouvelle version** du même document ; acceptation refusée si le fichier a changé depuis sa validation (empreinte). **✖ Refuser** avec un motif : la fiche reste proposée et revient en correction dans WerbDocTech.
- Décisions publiées à chaque décision et à chaque enregistrement : `groupe:propositionsDocsRetours` (acceptée avec l'identifiant du document, ou refusée avec le motif).
- Guide « Recevoir les fiches de WerbDocTech ».

### Modifié
- **Socle 1.24.0** : l'éditeur des fiches (texte brut et aperçu), leur rendu et leur conversion PDF passent au socle (`WerbSocle.markdown`), partagés avec WerbDocTech ; suppression limitée aux fiches `.md` de `groupe/documents/_a_valider/`.
- Choix du fichier d'un document dans l'espace : le dossier `groupe/documents/_a_valider/` n'est pas proposé.
- Aperçu de l'éditeur : titres des sections et encadrés affichés avec les couleurs des guides.

## [0.3.0] — 2026-12

### Ajouts
- **Rangement automatique de la base (socle 1.23.0)** : au premier enregistrement d'une base rattachée à l'espace WerbSMSI, le module propose de la ranger à sa place — dossier de sa rubrique au groupe ou sur le site, nom normalisé comme « Créer les bases » du portail, jamais d'écrasement (suffixe _2, _3…) — puis la déclare dans `werbsmsi.site.json` ou `werbsmsi.groupe.json` (relu juste avant l'écriture). « Choisir un autre emplacement » ouvre le sélecteur dans le bon dossier.
- Formulaire d'un document : case « Rangé dans » retirée (et sa colonne du registre) ; la valeur des bases existantes est gardée.

## [0.2.0] — 2026-12

### Ajouts
- **Fiches Markdown** : nouvel emplacement « 📝 Fiche Markdown (rédigée ici) » (par défaut pour un nouveau document). Le texte est un fichier `.md` de l'espace, nommé par l'identifiant (`groupe/documents/<niveau>/DOC-3-0007.md`, dossier et sous-dossiers de niveau créés dès la connexion à l'espace, état affiché dans Intégration WerbSMSI), jamais dans la base : les bases restent légères. Un fichier par document, réécrit à chaque enregistrement ; l'historique du registre et l'empreinte SHA-256 relevée à l'approbation gardent la trace.
- **Éditeur Markdown brut avec aperçu** côte à côte (rendu des guides WerbSMSI), modèle de départ, enregistrement (💾 ou Ctrl+S), rappel des modifications non enregistrées ; fiche figée une fois le document validé (nouvelle version pour la modifier).
- **Section de menu « 📝 Fiches Markdown »** : *Éditeur* (ouvrir une fiche ou en créer une : niveau, groupe ou site, type, libellé) et *Catalogue des fiches* (filtres niveau, statut, groupe ou site ; lire, éditer, PDF ; recherche dans le texte des fichiers, avec extrait).
- **Export PDF** d'une fiche (A4, produit dans la page, sans fenêtre d'impression) : identifiant, version, statut, propriétaire, puis le texte.
- **Reconnexion automatique de l'espace** à l'ouverture d'une base rattachée au groupe (raccourci du portail) ; sinon un bandeau « Reconnecter l'espace » en un clic.
- Les sites lisent la fiche depuis leurs modules (pastille du document : fenêtre de lecture).

### Modifié
- **Socle 1.22.0** : ouverture d'un document cité (fiche Markdown rendue comme un guide, PDF ou texte dans un onglet) depuis sa pastille ; écriture des fiches `.md` réservée à `groupe/documents/` (WerbCyberDoc).

## [0.1.0] — 2026-12

### Ajouts
- Création du module (lot 4 des évolutions de décembre 2026) : registre unique des documents du SMSI, au groupe.
- **Pyramide documentaire** : une page par niveau (politique ; politiques thématiques et normes ; procédures ; documents techniques), rôles du groupe et des sites, onglet Groupe et un onglet par site, sous-sections par type de document, documents du groupe applicables rappelés dans l'onglet d'un site.
- **Formulaire unique** : type, nom, libellé, rangé dans, emplacement et lien dynamique (fichier choisi dans l'espace, partage réseau, https, papier), version, date, propriétaire, approbateur, prochaine revue, sites concernés, document parent, dérogation justifiée.
- **Identifiant unique** `DOC-<niveau>-<nnnn>`, jamais réutilisé.
- **Cycle de vie** : brouillon, en revue, validé, obsolète ; approbation avec empreinte SHA-256 du fichier de l'espace ; révision ou nouvelle version ; historique par document.
- **Registre** trié, filtré, colonnes redimensionnables ; export Excel ; tableau de bord (pyramide, À traiter, vérification des fichiers).
- **Publication `groupe:documents` à chaque enregistrement** (documents non brouillons), filtrée par chaque site.
- **Reprise des documents existants** depuis les publications de WerbGouvernance et WerbExploitation, avec table de correspondance et détection des doublons.
- Guides : Premiers pas, Organiser la pyramide documentaire, Reprendre les documents existants.
- **Sources reprises publiées** (`reprisDe` de `groupe:documents`) : le module d'origine (WerbGouvernance) affiche l'identifiant WerbCyberDoc de son document.

### Format de données
- `WERBCYBERDOC`, schéma 1.

---

WerbCyberDoc — Développé par @WerbHat
