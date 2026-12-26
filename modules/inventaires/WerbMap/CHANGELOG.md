# Changelog — WerbMap

Toutes les évolutions notables de WerbMap sont consignées ici.
Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), numérotation [SemVer](https://semver.org/lang/fr/).



## [1.56.0] — 2026-12

### Ajouts
- **Projets : intégrer de nouveaux actifs** (Pilotage › Projets) : assistant en étapes pour un projet neuf, saisi **dès la conception** (actifs et VLAN au statut « Réservé ») :
  - 0 **projet** (nom, responsable, date de mise en service visée) ;
  - 1 **schéma réseau** : schémas WerbCartoSI liés au SI ou aux actifs du projet, absence signalée sans bloquer ;
  - 2 **système d'information** : recherche dans la Liste des SI, sinon création avec les informations essentielles (nom, fonction, périmètre, D / I / C ; nom en double refusé) ;
  - 3 **actifs** : le type range l'actif dans la bonne table (actifs réseau, machines physiques, machines virtuelles, coffrets), TAG en double refusé, rattachement d'un actif déjà inventorié ;
  - 4 **VLAN calculés** par famille d'actifs (process : ligne rouge ; administration : périmètre « admin » ; métier : orange si D / I / C ≥ 3, sinon jaune ; sûreté : vert ; réseau isolé), VLAN du SI de la même famille réutilisé d'abord, masque avec marge ; **réservés après validation** dans la matrice (ou en réseau isolé) et ajoutés au SI ;
  - 5 **adressage** : bloc d'adresse et masque (Table IP VLAN), puis lignes du **Plan IP** générées (une par actif, plus l'interface d'administration des serveurs, hyperviseurs et stockages, décochable), adresse libre proposée ;
  - 6 à 10 **suite de la démarche** à cocher : flux, sécurisation, sauvegardes et documentation, recette et schéma, risques et suivi ;
  - **mise en service** du projet en une fois : actifs, adresses et VLAN « En service ».
- **Familles d'actifs** (Référentiels, administrateurs) : famille réseau de chaque type d'actif, de machine et de VM, et interface d'administration séparée ; valeurs par défaut, type sans famille « à classer ».
- Guide **« Intégrer un nouvel actif ou un projet »** (❓ Aide).
- Le projet garde la liste de ses actifs, VLAN et adresses : aucune colonne ajoutée aux tables.
- **Raccordement publié** pour la page Dépendances du portail (vue Échanges) : `site:vlans` donne le TAG des équipements passerelles de chaque VLAN (case « Actif passerelle » du Plan IP, ou adresse égale à la passerelle du VLAN) et `site:actifs` les VLAN de chaque actif. Aucune adresse IP publiée. Republier la base pour en profiter.

## [1.55.1] — 2026-12

### Modifié
- **Socle 1.26.0 et guides 1.5.0** : images en Base64 affichées dans les guides et les textes Markdown (figure ou image en ligne ; une image externe en https reste un lien) ; éditeur Markdown commun prêt pour les images (🖼 Image, collage, glisser-déposer, jetons courts). Aucun changement dans la base ni dans les échanges.

## [1.55.0] — 2026-12

### Ajouts
- **Repères dans les tables (socle 1.25.0)** : dans toutes les listes, la ligne sélectionnée (clic ou saisie) est teintée sur toute sa largeur avec un liseré à gauche et le reste après chaque modification ; les flèches ↑ ↓ passent à la ligne précédente ou suivante (hors saisie dans un champ) ; lignes cochées et survol légèrement teintés ; l'en-tête reste visible au défilement vertical ; la case à cocher et la colonne d'identification restent visibles au défilement horizontal, et 📌 dans un en-tête fige les colonnes jusqu'à celle-ci (réglage de la session). Rien à l'impression.

## [1.54.0] — 2026-12

### Ajouts
- **Rangement automatique de la base (socle 1.23.0)** : au premier enregistrement d'une base rattachée à l'espace WerbSMSI, le module propose de la ranger à sa place — dossier de sa rubrique au groupe ou sur le site, nom normalisé comme « Créer les bases » du portail, jamais d'écrasement (suffixe _2, _3…) — puis la déclare dans `werbsmsi.site.json` ou `werbsmsi.groupe.json` (relu juste avant l'écriture). « Choisir un autre emplacement » ouvre le sélecteur dans le bon dossier.

## [1.53.0] — 2026-12

### Modifié
- **Socle 1.21.0 — base d'origine des publications** : chaque élément publié porte `base`, le chemin dans l'espace de la base qui l'a publié ; le portail écarte un élément dont la base a disparu ou a été renommée, et son outil « Nettoyage de l'espace » le retire après sauvegarde.
- **Veille des publications (socle 1.21.0)** : au changement de page, au retour sur l'onglet et chaque minute (au plus toutes les 20 s), le module vérifie, sans les lire, si les publications de l'espace ont changé ; si oui, il relit ce qu'il reçoit et redessine la page (pas pendant une saisie). Plus besoin de rouvrir la base pour voir une publication d'un autre module.

### Ajouts
- Procédures du groupe : texte d'aide mis à jour (rédaction dans WerbGouvernance, registre et diffusion dans WerbCyberDoc).

## [1.52.0] — 2026-12

### Modifié
- **Bandeau allégé (socle 1.20.0)** : titre 18 px, puce du site entière (fichier, version et état d'enregistrement dans son infobulle), à droite le verrou au-dessus de l'utilisateur, puis seulement 💾 Enregistrer (en couleur, avec le nombre de modifications, tant que la base n'est pas enregistrée), 🖨 PDF, ⏏ Fermer et le bouton du thème. La ligne d'information grise disparaît ; sous 1400 px, icônes seules.
- **Page « Fichier et échanges »** (menu Administration) : fichier, version, modifications en cours, et les actions sorties du bandeau (Ouvrir, Enregistrer sous, Import / Export Excel…).
- **Versions vN.x** : 💾 Enregistrer propose une **révision vN.x** (modifications faites à un autre moment de la journée) ou une **nouvelle version vN+1**, avec un commentaire facultatif ; **Ctrl+S** enregistre directement une révision. Chaque ligne du journal porte sa version ; une base existante démarre en v1.
- **Page « Journal »** commune : filtres (version, action, recherche), versions condensées (une ligne par version, clic = filtre), puis modifications détaillées par 50 lignes. Menu Administration dans l'ordre Intégration WerbSMSI, Fichier et échanges, référentiels, Journal.
- Bandeau ramené au modèle commun (sous-titre « Cartographie VLAN · IP · Actifs · Flux » retiré, gardé en infobulle du titre) : Enregistrer sous, Relire la base, Import / Export Excel, Mon identité et Verrouiller la session passent sur la page Fichier et échanges. Versions vN.x avec la fenêtre commune (Ctrl+S ajouté : révision directe) ; la chaîne d'intégrité et le contrôle des enregistrements concurrents suivent les versions vN.x ; l'Historique devient la page Journal commune.

### Ajouts
- **Colonne « Fiche réflexe usager »** des points d'entrée (*Liaisons et échanges extérieurs*) : 🆘 nombre de fiches réflexes de WerbExploitation qui citent le point d'entrée (`site:reflexesPoints`), ⚠ si l'une est à revérifier, « aucune » sinon ; titres en infobulle ; un clic ouvre la fiche dans WerbExploitation.
- **Colonne « 🛟 Dépannage »** des actifs réseau, machines physiques et machines virtuelles : nombre de fiches de dépannage technique qui citent l'actif (`site:fichesDepannage`), « aucune » sinon ; un clic ouvre la fiche. L'icône 🛟 devant le TAG est inchangée. Colonnes calculées : hors import / export Excel.

## [1.51.0] — 2026-12

### Ajouts
- **Documentation constructeur** (`groupe:documentationTech`, WerbDocTech 0.2.0) : icône **📄** dans les inventaires (actifs réseau, machines physiques et virtuelles) quand le modèle de l'actif (marque et modèle) ou son système d'exploitation a au moins un document dans la bibliothèque du groupe ; infobulle avec les types de documents et les versions documentées (à titre indicatif, sans suivi des écarts) ; un clic copie le chemin du dossier du modèle, à coller dans l'Explorateur.
- **Dossier d'audit du portail** (socle 1.19.0) : ouvert depuis 🏢 Groupe › Préparer un audit, le module affiche l'encadré **📎 Dossier d'audit** et envoie au portail, en un clic, ses exports utiles à un audit — inventaires du site (Excel), fiches de synthèse des SI et rapport des échanges (Word). Les fichiers sont produits par les exports habituels puis envoyés au portail (canal de la page, jeton de la demande) au lieu d'être téléchargés ; le portail les range dans le dossier de la famille de preuves. Rien n'est écrit par le module.
- **Base créée par le portail** (🏠 Accueil › Créer les bases) : à l'ouverture, le site de la base est repris de son en-tête quand l'inventaire n'en a pas encore (nom du site dans le bandeau, en-têtes d'impression) ; l'utilisateur est celui du compte de l'espace, sans identification propre.

### Modifié
- **Procédures du groupe** : le menu Procédures SMSI affiche le catalogue publié par WerbGouvernance (`groupe:procedures`) ; les procédures locales d'une base restent accessibles (« à migrer ») tant qu'il en reste, avec l'indication « déjà au catalogue du groupe » ou « à importer ».
- **Fiche SI** : fiches réflexes et modes opératoires lus dans `site:documents` (tous domaines, rattachés au SI, à ses actifs ou à ses solutions de sauvegarde).
- **Pastille LEGACY** dans les inventaires (actifs réseau, machines physiques et virtuelles) et dans la maintenabilité de la fiche SI, reçue de WerbExploitation (`site:difficultesMaj`) : rouge si aucune contre-mesure n'est décrite, orange sinon ; la colonne « Difficulté MAJ » l'indique aussi.
- **Points d'entrée publiés** (`site:pointsEntree`, nouvel objet) : point d'entrée, passerelle (TAG), type et rôle de la liaison, opérateur — ni IP publique, ni contrat, ni débit ; WerbExploitation les propose dans les demandes de flux.
- **Fiche SI** : « Sauvegarde déclarée pour ce SI » (SI concerné publié par WerbExploitation dans `site:sauvegardes`) et nouveau panneau **Documents de sauvegarde** (fiches réflexes et modes opératoires du Catalogue de WerbExploitation, `site:documentsSauvegarde` : seule leur existence).
- **Versions après mise à jour reçues de WerbExploitation** (`site:versionsMaj`) : dans *Intégration WerbSMSI*, nouveau panneau « Versions après mise à jour » ; quand la version installée par une intervention réalisée diffère de la fiche (Version firmware des actifs réseau, Version OS des machines physiques et virtuelles), elle est proposée comme écart. Rien n'est écrit sans **Appliquer** (ligne par ligne ou tout) ; chaque reprise est tracée au journal avec la date et la référence de l'intervention.
- **Icône 🛟 PCA / PRA** sur les actifs réseau, machines physiques et virtuelles cités par une fiche de dépannage de WerbExploitation (publication `site:fichesDepannage`, reçue avec les autres données du site). Un clic demande d'abord à l'onglet WerbExploitation déjà ouvert sur la base du site d'afficher la fiche ; sans onglet ouvert, la fiche s'ouvre dans un nouvel onglet WerbExploitation (lien de l'espace), sans conflit de base.
- **Menu** : la section « Inventaires » passe au-dessus de « Réseau & adressage ».
- **Plan IP** : la colonne « Type actif » est remplacée par « Libellé », repris de l'inventaire de l'actif ; la colonne « Produit » est retirée (valeurs déjà saisies gardées dans la base, plus affichées ni exportées). Un raccourci ↗ à gauche de chaque ligne ouvre l'inventaire de l'actif sur sa ligne, mise en évidence.
- **TAG actif du Plan IP** : seul un TAG déjà enregistré dans les inventaires (coffrets, actifs réseau, machines physiques et virtuelles) est accepté à la saisie ; l'import en masse accepte un TAG non inventorié, signalé au contrôle de cohérence (« TAG … absent des inventaires »).
- **Listes de choix des actifs** : « TAG actif » et « Actif aboutissant » du Plan IP, « Coffret » et « Hyperviseur » des inventaires se saisissent avec une liste d'autocomplétion des inventaires (TAG seul) : toute la liste au clic, filtrée à la frappe, ↑ ↓ et Entrée pour choisir ; une valeur hors inventaire déjà présente (import en masse) reste affichée « (hors inventaire) ». L'import en masse est inchangé.
- **Session laissée ouverte** : plus de verrouillage automatique après 15 minutes d'inactivité ni de demande de reconnexion ; le bouton 🔒 verrouille la session à la demande.
- **Note PCR publiée** dans `site:actifs` (charte mise à jour, autorisée) : la note (`pcr`) et, à part, le paragraphe de redondance généré par WerbMap (`pcrRedondance`), que WerbExploitation affiche en rouge vif.
- **Plan IP : réseau saisi avec la liste d'autocomplétion** (« ID – nom » au clic, filtrée à la frappe) ; on peut aussi taper l'ID ou le nom du réseau ; un réseau absent de la matrice VLAN est refusé.
- **Liaisons et échanges extérieurs** (ex-« Échanges avec l'extérieur ») : en haut de la page, la table **Points d'entrée et liaisons WAN** — point d'entrée, passerelle ou routeur (TAG des actifs réseau, liste d'autocomplétion), type de liaison (fibre FTTH, FTTO, FTTE, ADSL, VDSL, SDSL, câble, 4G, 5G, satellite, liaison louée / MPLS, faisceau hertzien…), rôle (principale, secours, SD-WAN agrégée, dédiée), opérateur, contrat, débits descendant et montant (Mbit/s), débit garanti, GTR, IP publique, support opérateur, fin de contrat, état de redondance calculé (SD-WAN : n liaisons agrégées, liaison unique sans secours). Contrôles de cohérence : TAG absent des actifs réseau, contrat échu, point d'entrée sans secours, SD-WAN avec une seule liaison. Chaque échange porte son **point de passage** (liste des points d'entrée). Excel : feuille « Liaisons_WAN ».
- **Listes d'autocomplétion étendues** : « Actif (machine) » des routes et du NAT (machine inconnue refusée), « #from_src » et « #to_dest » de la matrice de flux (saisie libre conservée : adresses, any).
- **TAG d'inventaire unique** : un TAG déjà utilisé par un autre actif est refusé à la saisie ; pendant la frappe, une liste se met à jour (« ✓ TAG libre » ou « ⚠ TAG déjà utilisé », TAG existants proches). Les doublons existants (base ancienne, import) restent en erreur au contrôle de cohérence.
- **Actifs réseau** : colonnes « Lien site MAJ FW » et « Lien fichier suivi gestion » retirées (valeurs gardées dans la base) ; la version firmware installée reste dans WerbMap, le lien de mise à jour se tient par modèle dans WerbExploitation (« Lien éditeur / mises à jour firmware »).

## [1.50.4] — 2026-12

### Modifié
- socle 1.18.0 : style commun du bandeau aligné (puce du site sur la même ligne) ; aucun changement fonctionnel.

## [1.50.3] — 2026-12

### Modifié
- **Nom du site ouvert dans le bandeau** : puce sombre cerclée de jaune, texte **jaune vif** gras (contraste supérieur à 8:1), lisible en thème clair comme en thème sombre (le bandeau reste bleu nuit dans les deux). Socle 1.17.1.

## [1.50.2] — 2026-12

### Ajouté
- **Publication automatique à l'enregistrement** (Intégration WerbSMSI) : option éteinte par défaut, réservée à l'administrateur, avec confirmation à l'activation. Après chaque enregistrement réussi, si l'espace est ouvert et la base rattachée à son site, la publication (zones, conduits, actifs, SI, VLAN, flux, coffrets, échanges) est refaite sans confirmation. Suspendue si les contrôles comptent une erreur ; tracée « Publication automatique » au journal, rattachée à la version enregistrée ; une erreur de publication n'annule jamais l'enregistrement. Le dernier résultat est affiché sur la page.

## [1.50.1] — 2026-12

### Amélioré
- **Échanges avec l'extérieur — saisie plus conviviale** : « ➕ Nouvel échange » ouvre une **fiche** en six blocs (qui et avec qui, quelles données, comment, importance D / I / C et protections, risque et mesures, suivi) au lieu d'une ligne de tableau ; ✎ rouvre la fiche d'une ligne ; filtre par SI.
- **Rapport Word complet par SI** (page des échanges, synthèse, fiche du SI) : SI et niveaux D / I / C, indicateurs, liste, fiche détaillée de chaque échange, points d'attention ; modèle Word de l'entreprise appliqué.
- **Fiche du SI** : panneau « Échanges avec l'extérieur » (liste, risque résiduel, ➕ Nouvel échange avec le SI prérempli, rapport Word). Contrôles factorisés avec le rapport.

## [1.50.0] — 2026-12

### Ajouté
- **Échanges avec l'extérieur** (Routage & filtrage) : inventaire des interactions des systèmes d'information avec Internet, l'intranet du groupe, les partenaires, les clients, les fournisseurs, les services dans le nuage, les organismes et les supports amovibles. Chaque ligne est rattachée à un SI de la Liste des SI et décrit les données échangées (type, classification, données personnelles), le protocole, le port, la méthode d'échange, la fréquence, les niveaux **D / I / C**, les protections (chiffrement, authentification, traçabilité, règle de la Matrice de flux) et le risque / les mesures.
- **Risque brut et résiduel** calculés (gravité D / I / C la plus haute × exposition du correspondant, réduit de 15 % par mesure) et deux **synthèses** : par SI et par type de correspondant.
- **Contrôles** au tableau de bord (échange sans SI, confidentiel non chiffré, Internet sans authentification forte, règle de flux absente, D / I / C non évalués), compteur, feuille Excel « Echanges_Exterieur » (export et import), archivage et sélection comme les autres tables.
- **Publication `site:echanges`** (charte : objet, schéma) pour WerbEBIOS, WerbRGPD et WerbNIS2 : sans adresse IP, sans port, sans commentaire libre.
- Guide « Les échanges avec l'extérieur », échanges d'exemple dans la base de démonstration, test `test_echanges.py`.

## [1.49.0] — 2026-12

### Ajouté
- Guides à **niveaux de lecture** (composant des guides 1.4.0, socle 1.17.0) : sélecteur 🌱 Découverte / 🧭 Pratique / 🛡️ Expert, zones « En termes simples », « Aller plus loin » et « Pour les experts » repliables selon le niveau, niveau repris du parcours choisi dans le portail.

## [1.48.1] — 2026-12

### Modifié
- Bandeau : Bandeau harmonisé entre les 17 modules (audit) : une seule ligne de 62 px, même fond bleu, titre 15 px gras, nom du site en puce sous le titre (tronquée avec infobulle), boutons 13 px dont les libellés sont masqués sous 1700 px de large (socle 1.16.0).

## [1.48.0] — 2026-12

### Modifié
- Bandeau : nom du site ouvert plus lisible dans le bandeau (puce claire, texte blanc gras de 15 px) (socle 1.16.0).
- Le nom du site (nom saisi ou code du site WerbSMSI) s'affiche dans une puce du bandeau, à côté du titre.

## [1.47.2] — 2026-12

### Corrigé
- Saisie d'une date au clavier corrigée : le champ calendrier ne réaffiche plus la page dès le premier chiffre de l'année (socle 1.16.0).

## [1.47.1] — 2026-12

### Corrigé
- **Ralentissement à l'ouverture et à la modification des inventaires et du Plan IP** (plusieurs secondes avec quelques centaines de lignes : mise en page recalculée pour chaque zone de texte). Rendu 10 fois plus rapide (325 adresses : 6,1 s → 0,5 s) : (performance : hauteur des zones de texte ajustée par lots (une seule mise en page) ; les champs de texte restent des champs d'une ligne tant que la largeur de la colonne n'est pas réglée).

## [1.47.0] — 2026-12

### Ajouté
- **Statut dans le Plan IP et les coffrets** (Réservé, En cours, En service, Mise au rebut), affiché en couleur comme dans la Table IP VLAN : après l'adresse IP, et après le libellé des coffrets ; « En service » à l'ajout. Une adresse « Mise au rebut » est libérée (ni doublon, ni comptée dans l'utilisation du réseau, ni réservée pour la prochaine IP libre) ; un coffret « Mise au rebut » n'est plus publié (`site:coffrets`). Colonne ajoutée aux exports et modèles Excel du Plan IP et des coffrets.

## [1.46.4] — 2026-12

### Corrigé
- **Export Excel des contrôles de cohérence** : le fichier téléchargé n'était pas un classeur valide (le contenu était transmis avant sa construction). Le test vérifie désormais que le fichier est une archive valide et que la feuille « Anomalies » est lisible.

## [1.46.3] — 2026-12

### Ajouté
- **Table IP VLAN : largeur des colonnes réglable** à la souris comme dans les autres tables (poignée de l'en-tête, double-clic pour la largeur automatique, bouton « ↔ Largeurs par défaut »), enregistrée dans la base ; le texte des cellules passe sur plusieurs lignes dans une colonne étroite.

## [1.46.2] — 2026-12

### Modifié
- **Statut des inventaires** (actifs réseau, machines physiques et virtuelles) : la cellule prend la couleur du statut, comme dans la Table IP VLAN (en service vert, réservé rouge, en cours orange, mise au rebut gris), en thème clair et sombre.

## [1.46.1] — 2026-12

### Corrigé
- Socle 1.16.0 : la zone de texte d'une colonne réglée suit exactement la largeur de la colonne (largeur relative au lieu de pixels).

## [1.46.0] — 2026-12

### Modifié
- Socle 1.16.0 : dans une colonne dont on règle la largeur, le texte des champs passe sur plusieurs lignes (socle 1.16.0 : conversion automatique des champs de texte en zones extensibles, Entrée valide, Maj+Entrée retour à la ligne).

## [1.45.6] — 2026-12

### Ajouté
- **Liste de choix « Niveaux de RAID »** (`niveauxRaid`, valeurs du groupe puis du site, Référentiels, feuille Excel « Liste_Config_RAID ») pour la colonne Config RAID des machines physiques : aucun (disque seul), JBOD, RAID 0, 1, 5, 6, 10, 50, 60, 1E, RAIDZ1/2, SHR par défaut.

## [1.45.5] — 2026-12

### Modifié
- Colonnes calculées (« IP (ID VLAN) », ID VLAN, zone, total disque…) : leur largeur se règle comme les autres et le texte passe sur plusieurs lignes si besoin.
- Machines physiques : « Config RAID » et « Description RAID » côte à côte, avant les volumes.

## [1.45.4] — 2026-12

### Modifié
- **Machines physiques : « Disques durs » devient « Config RAID »** (niveau de RAID proposé : aucun, JBOD, RAID 0/1/5/6/10/50/60…, saisie libre possible), placée avec « Description RAID » qui décrit la structure des disques (grappes, nombre × capacité × type, contrôleur, disque de secours, volumes obtenus) ; infobulles sur les deux colonnes. Les bases existantes sont migrées : l'ancien texte des disques passe en première ligne « Disques : … » de la description et le niveau est déduit s'il y est écrit.
- Relevé d'inventaire : les disques vus par le système sont proposés dans la description RAID (à compléter).
- Contrôle d'information : Config RAID renseignée sans description.

## [1.45.3] — 2026-12

### Modifié
- Colonne dont on règle la largeur : le texte des cellules (Note PCR, libellés, commentaires…) se replie sur plusieurs lignes selon cette largeur, et la hauteur de la ligne s'ajuste.

## [1.45.2] — 2026-12

### Corrigé
- Les fenêtres D / I / C affichaient la même définition pour la disponibilité, l'intégrité et la confidentialité (description de gravité du groupe) : chaque critère a désormais ses définitions par défaut, plus précises (durée de reprise, falsification, sensibilité).

### Ajouté
- **Définition des niveaux D / I / C modifiable** par un administrateur (Référentiels), lien « Modifier ces définitions » dans la fenêtre flottante.

## [1.45.1] — 2026-12

### Ajouté
- Le matériel publié par WerbExploitation (CPU, threads, RAM, volumes) est proposé dans la consolidation des machines.

## [1.45.0] — 2026-12

### Ajouté
- **Statut** des actifs réseau, machines physiques et virtuelles (Réservé, En cours, En service, Mise au rebut) juste après le libellé : un actif « Mise au rebut » sort des contrôles et des quantités publiées ; le statut est publié dans `site:actifs`.
- **Zone** des machines physiques et virtuelles (après « Redondé avec »), contrôlée comme celle des actifs réseau.
- **Type VM** (liste de groupe et de site `typesVM` : VM Hyper-V, VM VMware, VM VMware Workstation, VM Proxmox, Docker et autres) à la place de « Type machine » pour les machines virtuelles.
- **CPU** et **Threads** en deux colonnes ; **Volumes** de disque (un, deux ou plusieurs) dans une fenêtre dédiée, avec total calculé.
- **Actif passerelle** dans le Plan IP et **Sans passerelle** dans la Table IP VLAN : plus de faux conflit avec la passerelle du réseau.
- **Définition de la criticité** modifiable dans Référentiels.
- **Ignorer une anomalie** des contrôles de cohérence (motif, rétablissement possible) ; **export Excel rapide** de la liste des contrôles.
- **Remplir la sélection** sur toutes les tables ; **fenêtres flottantes D / I / C** (définition des niveaux, comme dans WerbEBIOS) ; bouton **Actualiser l'inventaire** (publications et listes du groupe) à côté de « Détacher » ; infobulles sur les en-têtes de redondance.
- Cellules de texte sur plusieurs lignes (retour automatique).
- Relevé d'inventaire : CPU, threads, RAM et volumes repris dans les nouvelles colonnes.

### Modifié
- « Hôtes » devient « Hôtes max » (Table IP VLAN) ; « Niveau » devient « Emplacement » (coffrets) ; en-têtes Excel d'import et d'export mis à jour (les anciens fichiers ne sont plus relus).

## [1.44.2] — 2026-12

### Modifié
- **Nouveau logo WerbHat** dans le bandeau et les documents du module (socle de la charte : image intégrée, hors ligne).

## [1.44.1] — 2026-12

### Modifié
- **Nouvelle base non rattachée à un espace : ouverture sur Intégration WerbSMSI** (et non plus sur le tableau de bord), comme WerbExploitation, WerbPresta, WerbRGPD, WerbRecette, WerbVeille, WerbAssets, WerbCartoSI, WerbPCR, WerbAcademie et WerbEBIOS : choisir l'espace, puis rattacher la base au groupe ou à un site.

## [1.44.0] — 2026-11

### Ajouts
- **Assistant IA optionnel** (socle 1.15.0, charte §5.12) : bouton « 🤖 Demander à l'assistant » quand l'assistant WerbSMSI.AI est déclaré dans l'espace et que sa passerelle prouve son identité ; questions suggérées et démarche guidée selon l'écran, réponse citée affichée en texte, sources, 👍/👎. Contexte transmis limité au module, à l'écran et au site de la base (aucune donnée de la base). **Sans déclaration, rien n'est affiché et aucune requête n'est émise.**

### Développement
- Socle 1.15.0 ; CSP : `connect-src` limité aux deux adresses de l'assistant (charte §1, §7).

## [1.43.0] — 2026-11

### Ajouts — actifs redondants
- **Groupe de redondance** dans les actifs réseau, les machines physiques et les machines virtuelles : les actifs qui se secourent (paire de pare-feu, switchs empilés, hyperviseurs en grappe, VM répliquée) portent le même groupe, quelle que soit leur table ; **mode** (actif-passif, actif-actif, grappe, secours à froid) et **rôle** (principal, secondaire, membre). Liste déroulante des groupes existants ; casse ignorée.
- Colonne calculée **Redondé avec** : autres membres du groupe, **⚠ seul membre du groupe**, **⚠ modes différents**.
- **Procédure par défaut dans la note PCR** : chaque membre reçoit en tête de sa note un paragraphe **⇄ Redondance** (vérifier que le redondant fonctionne et assure le service avant toute intervention ; un seul membre à la fois ; contrôler le retour à la redondance après). Tenu à jour à chaque changement du groupe, du mode ou d'un TAG, après un import de lignes et après une note proposée depuis WerbPCR ; retiré quand l'actif quitte son groupe ; le texte saisi en dessous n'est jamais modifié ; tracé au journal.
- **Fiche SI** (écran et Word, section 6) : actifs redondants du SI et actifs critiques du SI sans redondance déclarée.
- **Publication `site:actifs`** : `redondance: { groupe, mode, role }` (charte : schéma `publication_site`).
- Saisie de masse et classeur Excel : colonnes *Groupe redondance*, *Mode redondance*, *Rôle redondance*.

### Développement
- `tests/test_redondance.py`.
- Sources 1.42.0 reconstituées le 2026-11-27 depuis la version publiée (build identique octet pour octet), tests adaptés à la 1.42.0 (identification par le nom, espace de démonstration copié sans ses comptes, socle 1.14.0, trois risques EBIOS à LYON dans `test_si_liens.py`).

## [1.42.0] — 2026-11

### Modifications — plus de gestion des utilisateurs dans WerbMap
- **Compte de l'espace WerbSMSI** (socle 1.14.0, charte §5.11) : une base ouverte dans un espace qui a des comptes (lien du portail, ou espace choisi) prend le compte connecté et son rôle sur le site de la base (Lecteur, Éditeur, Administrateur ; à défaut celui du groupe). Plus d'écran de connexion propre : le ticket du portail suffit, sinon la connexion du socle. Un Lecteur ouvre la base en **lecture seule** (bandeau « Lecture seule · compte … »). Compte sans aucun rôle sur le site : accès refusé.
- **Hors espace** : le nom seul suffit (repris du portail s'il est transmis), avec tous les droits, comme dans les autres modules. **Base de démonstration** : saisir `admin.demo`, `tech.demo` ou `audit.demo` (sans mot de passe) donne le rôle correspondant.
- **Supprimés** : page *Administration › Utilisateurs*, création du compte administrateur d'une base, changement de mot de passe (bouton 👤 : identité courante). Session verrouillée après 15 minutes : le mot de passe du compte de l'espace est redemandé ; identifié par le nom : simple reprise.
- **Import des anciens comptes** (*Intégration WerbSMSI*, administrateur du groupe connecté) : les comptes d'une base 1.41 ou antérieure sont créés dans l'espace avec leur mot de passe actuel (PBKDF2, 150 000 itérations) et leur rôle sur le site de la base (Administrateur de la base → administrateur du site) ; un identifiant déjà présent garde son mot de passe et reçoit le rôle s'il est plus élevé. Tracé au journal des comptes de l'espace et au journal de la base ; la base ne garde plus ses comptes après l'enregistrement suivant. Le contrôle d'intégrité reste valide (même calcul, sur les comptes présents dans le fichier).

### Développement
- Socle 1.14.0. Tests adaptés (identification par le nom, espace de démonstration copié sans ses comptes) ; contrôles des comptes dans `charte/tests/test_comptes_modules.py` (WerbSMSI).
- `test_si_liens.py` : la démonstration compte deux risques EBIOS à LYON (portail 1.21.0).

## [1.41.1] — 2026-11

### Corrections
- **Pied du menu latéral** : nom du produit, signature, version et date de build affichés en bas du menu, comme dans les autres modules.

## [1.41.0] — 2026-11

### Ajouts
- **Difficulté de mise à jour reçue de WerbExploitation** (`site:difficultesMaj`, WerbExploitation 1.40.0) : niveau N1 (très facile) à N5 (très difficile) de chaque actif, évalué avec le barème en six critères (arrêt, complexité, durée, réversibilité, accès, impact en cas d'échec) ; copié dans la base à l'ouverture de l'espace (journal), la fiche reste complète hors espace.
- **Colonne « Difficulté MAJ »** dans les actifs réseau, les machines physiques et les machines virtuelles (niveau, libellé, score).
- **Fiche SI › Maintenabilité (difficulté de mise à jour)** : répartition des actifs du SI par niveau, actifs non évalués, tableau (critique, niveau, score, date, évaluations, risques élevés). **Alerte** pour un actif **N4 ou N5** qui est **critique** ou visé par un **risque EBIOS élevé** (un des deux niveaux les plus hauts de l'échelle du groupe ; niveau résiduel s'il est coté, sinon brut) : il reste exposé longtemps après la sortie d'un correctif, des mesures compensatoires sont à prévoir (cloisonnement, surveillance, durcissement).
- **Fiche Word du SI** : section 9 *Actifs du SI* avec la criticité et la difficulté de mise à jour, et le constat de maintenabilité.

### Développement
- `tests/test_si_difficultes.py`. Publication WerbExploitation de démonstration (espace LYON) : objet `difficultesMaj`.

## [1.40.0] — 2026-11

### Ajouts
- **Aide « ❓ Comment créer les clés et les échanger avec le téléphone »** dans le cadre *Clés de l'émetteur* (Inventaires › Étiquettes) : schéma du parcours (fichier de clés → APK → téléphone enrôlé → badge + code → étiquettes lues), six étapes pas à pas (fichier du groupe créé une fois, clé de chaque site, clé publique pour l'APK, enrôlement de chaque téléphone, émission du badge multi-sites et remise du code à part, premier scan puis empreinte ou code), cas de problème (badge échu, téléphone perdu ou remplacé, clé compromise) et ce qui circule ou non. L'aide reste ouverte tant qu'on ne la referme pas.

## [1.39.0] — 2026-11

### Ajouts
- **Émetteur de groupe et badge multi-sites** : le fichier de clés devient celui du **groupe** — une seule clé de signature (donc **une seule APK WerbTagDroid** pour tous les sites) et une clé de chiffrement par site. Créé une fois ; dans chaque autre site, l'ouvrir puis **➕ Ajouter la clé du site** (mot de passe demandé ; le fichier mis à jour est téléchargé et remplace l'ancien au coffre-fort ; même émetteur, étiquettes et téléphones inchangés). Tant que le fichier ne porte pas la clé du site, l'émission des étiquettes est bloquée.
- **Badge multi-sites** : à l'émission d'un badge, cocher les sites que le téléphone doit lire (site courant coché par défaut). Les émissions remplacées jointes sont celles du site de la base ; le téléphone ne les applique qu'aux étiquettes de ce site.

## [1.38.0] — 2026-11

### Modifications
- **Badge de clés valable un an par défaut** (au lieu d'un mois), période toujours ajustable à l'émission. Avec WerbTagDroid 0.6.0, le téléphone garde le badge ouvert, chiffré, jusqu'à sa date de fin : l'agent ne scanne le badge et ne saisit le code qu'une fois, puis ouvre l'application par empreinte ou code du téléphone.

## [1.37.0] — 2026-11

### Ajouts
- **Badge de clés flashé à l'écran** : après l'émission, **📱 Afficher le badge pour le téléphone** montre le QR du badge en grand dans WerbMap ; le téléphone le scanne directement, sans impression. Le **code et le QR ne sont jamais affichés en même temps** (une photo de l'écran ne réunit pas les deux facteurs) ; l'affichage se masque seul au bout de 2 minutes. Une fois le code remis et masqué, le badge reste affichable ou imprimable jusqu'à **Fermer**.

## [1.36.1] — 2026-11

### Modifications
- **Mise en page des étiquettes** : le QR occupe **toute la hauteur** de l'étiquette, collé à droite ; à sa gauche, le bandeau de classification s'étend jusqu'au QR, puis le TAG et le libellé, en caractères proportionnés à la hauteur. Étiquette en hauteur (rouleau 62 × 100 mm) : bandeau, TAG et libellé en haut, QR sur toute la largeur en dessous. Planche A4 libre : hauteur de l'étiquette = côté du QR. Le QR plus grand accepte des notes PCR plus longues sur un même support.

## [1.36.0] — 2026-11

### Ajouts
- **Téléphones et badges de clés WerbTagDroid** (*Inventaires › Étiquettes › 📱 Téléphones et badges de clés*, phase 4) :
  - **enrôlement** d'un téléphone par son fichier `WerbTagDroid_<identifiant>.pem` (clé publique RSA enregistrée par l'application) : identifiant à comparer à celui affiché par le téléphone ; doublon et fichier invalide refusés ; retrait d'un téléphone perdu ou remplacé ;
  - **badge de clés** (format WTKB1) pour un téléphone : QR chiffré pour ce seul téléphone et signé, valable un mois par défaut, qui apporte les clés du site, les clés révoquées et les numéros des étiquettes réimprimées (verdict « remplacée » sur l'ancienne étiquette ; les plus anciennes sont écartées si la place manque) ;
  - **code à usage unique** de 10 signes (sans 0, O, 1, I, L) tiré au hasard, affiché **une seule fois** pour être remis à part, jamais enregistré ni journalisé ; badge imprimable sans le code ;
  - mot de passe du fichier de clés **redemandé** pour chaque badge : les clés du site ne sont en clair que le temps de le fabriquer. Administrateur seulement ; émission tracée au journal.

### Format de données
- `appareils` : `[{ id, nom, spki, bits, le, par, retire?, dernierBadge? }]` (clés publiques seulement). Schéma inchangé.

### Développement
- `wtag.js` : `lireClePubliqueAppareil`, `codeAleatoire`, `emettreBadge`, `ouvrirBadge`, `clesBrutes`. Tests : `test_wtag_crypto.py` (11 vecteurs de badge de WerbTagDroid, badge émis par WerbMap ouvert par la référence Python), `test_badges.py`.

## [1.35.0] — 2026-11

### Ajouts
- **Support d'impression des étiquettes** (*Inventaires › Étiquettes › 🖨️ Support d'impression*) : planche A4 libre (taille selon le QR, module réglable), **planches A4 en grille** (Avery L7165 99,1 × 67,7 mm 2 × 4, Avery L7163 99,1 × 38,1 mm 2 × 7, 70 × 42,3 mm 3 × 7), **rouleaux d'imprimante d'étiquettes** (62 × 100 mm, 89 × 36 mm, 100 × 50 mm : une étiquette par page, taille de page réglée en conséquence) et **support personnalisé** (largeur, hauteur, colonnes, lignes, marges, espacements ; grille ou rouleau). Planche entamée : *Commencer à l'étiquette n°* (remis à 1 après l'impression). Aperçu de l'étiquette au format choisi ; QR le plus grand possible sur l'étiquette, avec un **module minimal** réglable (0,25 mm par défaut) : une étiquette dont le QR ne tient pas est **refusée avant l'émission** (numéro inchangé), avec la taille nécessaire. Réglage enregistré dans la base et tracé au journal.

### Format de données
- `meta.etqSupport` : `{ id, module, moduleMin, depart }` et, pour un support personnalisé, `{ mode, l, h, col, lig, mh, mg, eh, ev }`. Schéma inchangé.

## [1.34.0] — 2026-11

### Ajouts
- **Étiquettes d'actifs chiffrées et signées** (*Inventaires › Étiquettes*, format WTAG1 de l'application Android **WerbTagDroid**) : étiquette avec, en clair, le TAG, le libellé et la classification (bandeau de couleur avec le mot) et un QR qui contient, chiffrés (AES-256-GCM) et signés (ECDSA P-256), la zone, l'emplacement, le coffret, la note PCR, la date et le numéro d'émission. Actifs réseau, machines physiques et virtuelles, coffrets.
- **Classification dérivée** de la criticité de la zone (process, métier-critique, sûreté → Confidentiel ; métier ou sans zone → Interne) et de l'indicateur *Critique* (+1 niveau) ; **dérogation** par un administrateur, avec motif, tracée au journal.
- **Note PCR** (nouvelle colonne des inventaires, et saisie dans la vue Étiquettes avec le compteur de place restante dans le QR) : redondance, alimentation, procédure simple de rétablissement. Adresse IP ou MAC, VLAN et mot de passe refusés sur une étiquette.
- **Clés de l'émetteur** : fichier `<SITE>_emetteur.wtkey.json` chiffré par mot de passe (PBKDF2-SHA256 600 000 itérations, AES-256-GCM), créé par un administrateur, à garder au coffre-fort ; ouvert, trousseau non extractible en mémoire seulement, effacé au verrouillage, à la fermeture et sur *Oublier les clés* ; clé publique PEM pour compiler WerbTagDroid.
- **Suivi des émissions** : numéro et empreinte de la dernière étiquette de chaque TAG ; état *Jamais émise*, *À jour*, *À réimprimer* (aussi dans les contrôles de cohérence) — une étiquette n'est réimprimée que si une donnée qu'elle porte change.
- **Planche d'impression** A4 portrait, QR à la taille du contenu (correction d'erreur Q).
- **Note PCR proposée depuis WerbPCR** (`site:reprise`, WerbPCR 1.11.0) : le plan de reprise publié pour chaque SI est reçu avec les autres publications du site ; dans la fiche d'étiquette d'un actif qui appartient à un SI publié, **📋 Proposer depuis WerbPCR** compose la note (RTO, RPO, mode dégradé, dépendances, déclenchement, étapes avec responsable et durée, retour à la normale), raccourcie si elle dépasse la place du QR, puis modifiable ; remplacement d'une note existante confirmé, tracé au journal.

### Format de données
- `recus.reprise` (plan de reprise reçu de WerbPCR) ; `module.json › echanges.consomme` : `site:reprise`.
- `etiquettes` : par TAG, `{ n, le, par, kid, k, empreinte, derog? }` ; colonne `pcr` des coffrets, actifs réseau, machines physiques et virtuelles (jamais publiée). Schéma inchangé.

### Développement
- `sources/src/qr.js` (encodeur QR, versions 1 à 40, sans dépendance) et `sources/src/wtag.js` (cryptographie WebCrypto, isolée) insérés par le build ; tests `test_qr.py`, `test_wtag_crypto.py` (vecteurs partagés `tests/donnees/wtag/`, copie de WerbTagDroid), `test_etiquettes.py`.

## [1.33.0] — 2026-11

### Modifications
- **Nommage des fichiers exportés** (socle 1.12.0, charte §7.8) : les rapports, classeurs, documents, CSV et PDF produits par le module commencent par le code du groupe et celui du site, « SIGLE-SITE_ » (« SIGLE_ » pour une base du groupe), par exemple `GDI-LYON_…` ; les codes déjà présents dans le nom ne sont pas répétés. Les fichiers de base gardent leur nom ; hors espace (sigle inconnu), les noms ne changent pas.

### Développement
- Socle 1.12.0 (`WerbSocle.nommage` : `contexte`, `fichier`, `nomSite`, `libelleSite`, `nomGroupe`).

## [1.32.0] — 2026-11

### Modifications
- **Ouverture directe de la base demandée par le portail** (socle 1.11.0, charte §5.5) : ouvert depuis la puce d'une base du portail WerbSMSI, l'espace étant chargé dans le portail (🔗 Raccourcis), le module ouvre la base aussitôt, sans le bouton « 📂 Ouvrir … » ; la connexion au compte de la base (identifiant, mot de passe) est ensuite demandée comme avant. Si l'espace n'est pas accessible sans fenêtre (raccourci désactivé, autorisation d'Edge à donner), le bouton reste proposé comme avant.

### Développement
- Socle 1.11.0 (`WerbSocle.lien.ouvrirSansClic()`).

## [1.31.0] — 2026-11

### Ajouts
- **Liste des coffrets publiée** (`site:coffrets`, pour WerbAssets 1.10.0) : chaque coffret ou baie de l'inventaire *Coffrets* — TAG (identifiant), libellé, niveau, criticité ; jamais le commentaire. WerbAssets en fait les baies du brassage, même quand aucun actif n'y est rangé (jusqu'ici, seuls les coffrets cités par un actif lui parvenaient, à travers `site:actifs`). Publication dans l'espace et fichier de publication ; nombre de coffrets dans le panneau *Publier vers le site* et au journal.

### Format de données
- Publication `werbmap.json › data.coffrets` ; `module.json › echanges.publie` : `site:coffrets` (charte §5.4, schéma `publication_site`). Base inchangée.

## [1.30.0] — 2026-11

### Ajouts
- **Matrice de flux publiée** (`site:flux`, pour WerbCartoSI 1.9.0 : annexe « Matrice des flux » des schémas de flux et dossier de preuve) : règles actives seulement — identifiant, source et destination (TAG ou nom de réseau) avec leur zone, protocole, port, action (autorisé ou refus), pare-feu, justification (commentaire), interconnexion. Une adresse IP saisie en source ou en destination est remplacée par « adresse non publiée », une adresse citée dans le commentaire par « [adresse] » ; règles désactivées non publiées. Aussi dans le fichier de publication exporté sans espace.

### Développement
- Lecteur de guides 1.3.0 (composant de la charte : images dans les guides).

## [1.29.1] — 2026-11

### Changements
- Renvois vers WerbExploitation mis à jour après la réorganisation de son menu (1.28.0) : *Parc & cycle de vie › Inventaires de machines* et *Parc & cycle de vie › Actifs du site (WerbMap) › Importer une publication WerbMap…*.

## [1.29.0] — 2026-11

### Ajouts
- **Relevés de machines** (MAP-17) : *Intégration WerbSMSI › Relevés de machines* — **📥 Importer un relevé de machine (JSON)** : le fichier du script d'inventaire de WerbExploitation (1.27.0) est lu directement (rien de réseau ne passe par l'espace), rattaché au TAG par le hostname (ou saisi), et WerbMap n'en garde que le **matériel**, les **interfaces**, les **routes**, les **ports en écoute** et l'**heure** — jamais les comptes, la licence, les applications ni le durcissement. **Écarts proposés** : processeur, mémoire et disques des machines physiques et virtuelles (champs vides), **adresses IP absentes du plan d'adressage** (VLAN déduit du sous-réseau), **MAC manquantes**, **routes absentes** de la table Routes (route par défaut exclue) ; Appliquer par ligne ou tous, journalisé « (relevé d'inventaire) » ; un nouveau relevé de la même machine remplace le précédent.
- **Ports et heure face à la matrice de flux** (MAP-18) : pour chaque machine relevée, ports en écoute (hors boucle locale) couverts ou non par un flux autorisé vers la machine (TAG, nom de réseau ou de VLAN, adresse, CIDR ; port en numéro, plage ou nom de service) — « aucun : service à justifier ou à fermer » ; **flux NTP** (UDP/123 ou flux marqué NTP) déclaré ou non entre la machine et sa source de temps (TAG retrouvé par l'adresse ou le nom).

### Format de données
- `releves` : un relevé par machine (`tag`, `hostname`, `collecteLe`, `materiel`, `interfaces`, `routes`, `ports`, `heure`, `fichier`, `importeLe`, `importePar`). Schéma inchangé.

## [1.28.0] — 2026-11

### Ajouts
- **Publications relues sans fermer la page** (MAP-16) : au **retour sur la page** (après avoir publié dans un autre onglet) et **toutes les minutes**, WerbMap compare la date de chaque fichier `publications/*.json` du site à celle de la dernière lecture ; une publication plus récente est **relue** (copie dans la base, journal) et annoncée dans le bandeau d'état — plus besoin de fermer et rouvrir WerbMap. Rien n'est relu si rien n'a changé ; en lecture seule, la publication est signalée sans être copiée. *Intégration WerbSMSI* : panneau **Données reçues des autres modules** avec une **note explicative** (ce qui est reçu, quand la relecture a lieu, enregistrer une version ensuite), le bouton **⟳ Actualiser les données reçues** et la liste des publications lues (module, date, auteur).

## [1.27.0] — 2026-11

### Ajouts
- **Inventaires de machines reçus de WerbExploitation** (MAP-15) : `site:inventaires` (WerbExploitation 1.23.0) est copié dans la base à l'ouverture de l'espace, au rattachement et par ⟳ Actualiser. Colonne **Inventaire** (✓ et date du relevé) dans les listes *Machines physiques* et *Machines virtuelles*, par le TAG.
- **Consolidation proposée** (*Administration › Intégration WerbSMSI › Inventaires de machines*) : écarts entre le relevé et la fiche — Système OS et Version OS toujours, Marque, Modèle et N° série seulement quand le champ est vide — avec **Appliquer** par ligne ou pour tous ; chaque modification est journalisée (champ « … (relevé d'inventaire) »). Rien n'est modifié sans action.
- `site:inventaires` ajouté aux objets lus (`module.json`). Test `tests/test_inventaires_recus.py`.

## [1.26.0] — 2026-11

### Ajouts
- **Fiche SI : cycle de vie (PLM)** (MAP-14) : `site:plm`, publié par WerbExploitation 1.18.0, est copié dans la base à l'ouverture de l'espace, au rattachement et par ⟳ Actualiser. Dans la fiche SI, nouveau cadre « Cycle de vie (PLM) » : matériels, logiciels et systèmes d'exploitation dont un TAG est un actif du SI, triés par gravité (hors support en tête) — nature, fabricant ou éditeur, produit, version, statut, fin de support (et support étendu), fin de vie, version cible, actifs du SI ; repères « hors support ou en fin de vie » et « à surveiller ». Lecture seule ; réception tracée au journal.
- `site:plm` ajouté aux objets lus (`module.json`). Test `tests/test_si_plm.py`.

## [1.25.1] — 2026-11

### Changements
- Matrice de flux : le **commentaire** d'un flux réalisé de WerbExploitation 1.12.0 (justification du besoin) est repris dans le commentaire de la règle reportée, après la référence et le projet.

## [1.25.0] — 2026-11

### Ajouts
- **Matrice de flux : report des demandes réalisées** (MAP-13) : `site:fluxRealises`, publié par WerbExploitation 1.10.0, est lu à l'ouverture de l'espace, au rattachement et par ⟳ Actualiser ; chaque flux nouveau devient une règle de la matrice (active, accept, source, destination, protocole, port ; référence, projet, repère `[FLX-…#p.l]`, ticket, proxy et date de réalisation en commentaires ; pare-feu à renseigner). Pas de doublon : repère déjà présent ou règle identique (source, destination, port, protocole). Ajouts tracés au journal.
- Barre de la matrice : nombre de règles reportées sans pare-feu.
- `site:fluxRealises` ajouté aux objets lus (`module.json`). Test `tests/test_flux_report.py`.

## [1.24.0] — 2026-11

### Ajouts
- **Fiche SI : schémas d'architecture** (CSI-10) reçus de WerbCartoSI (`site:cartographies`, copiés dans la base à l'ouverture de l'espace, au rattachement ou par ⟳ Actualiser, réception tracée au journal) : schémas en vigueur liés au SI ou à un de ses actifs (TAG), avec type, version, état (approuvé et à jour, revue dépassée, en cours), prochaine revue, exigences démontrées et lien (SI ou actif). Repères : schéma approuvé et à jour, revues dépassées ; SI sans schéma signalé. Lecture seule ; ni fichier ni chemin.

### Changements
- `site:cartographies` ajouté aux objets lus (`module.json`).

## [1.23.0] — 2026-11

### Ajouts
- **Intégration WerbSMSI** : la publication du site porte les **VLAN du plan** (`site:vlans` : identifiant, ID VLAN, nom du VLAN, nom du réseau, zone, statut, couche, réseau isolé), matrice et réseaux isolés compris. WerbAssets les propose dans les fiches pare-feu (interfaces de type VLAN) et switch (VLAN configurés). **Aucun adressage** (bloc IP, masque, passerelle) ni commentaire n'est publié. Aussi dans le fichier de publication exporté sans espace.

### Changements
- `site:vlans` ajouté aux objets publiés (`module.json`).

## [1.22.1] — 2026-10

### Corrections
- Guide « Les mots de passe » (§ Active Directory) : « un AD compromis, c'est tout le système qui est compromis » (retouche du texte reportée dans les sources et le livrable).

## [1.22.0] — 2026-10

### Ajouts
- **Prestataires qui interviennent** dans la fiche SI (PRE-8) : `site:evaluationsPrestataires`, publié par WerbPresta 1.3.0, est copié dans la base à l'ouverture de l'espace et au rattachement (`recus.prestataires`, champs de l'objet seulement, tracé au journal, ⟳ Actualiser) ; un prestataire concerne le SI quand le SI est dans son périmètre ou qu'un actif couvert est un actif du SI. Cadre en lecture seule : type, criticité, accès à distance (permanent signalé, moyen), niveau d'exigence, score de la dernière évaluation, écarts ouverts et en retard, date d'évaluation ; repères accès permanent et écarts en retard.

### Changements
- `site:evaluationsPrestataires` ajouté aux objets lus (`module.json`).

### Développement
- Test `tests/test_si_prestataires.py`.

## [1.21.0] — 2026-10

### Ajouts
- **🗄️ Inventaires › Mots de passe** : WerbMap ne stocke aucun secret et le dit ; **arborescence proposée du coffre-fort** (KeePass), calculée depuis la Liste des SI et les inventaires : un dossier par SI, un sous-dossier par équipement (TAG, libellé, type ; un équipement de plusieurs SI rangé dans le premier, cité dans les autres), *Hors SI*, *Domaine (Active Directory)* à structurer selon les OU ; **téléchargement .txt** ; tableau « une fiche par compte » (utilisateur, administrateur, service, local d'équipement, générique, bris de glace) avec le registre WerbExploitation correspondant (comptes à privilège, comptes génériques, sans mot de passe) ; règles d'échange des secrets.
- Guide **« Les mots de passe : coffre-fort, comptes et partage »** : pourquoi un coffre-fort ; créer le coffre KeePass pas à pas (téléchargement officiel, mot de passe maître et fichier clé, Argon2, emplacement, sauvegarde, verrouillage) ; structure SI › TAG › fiches et contenu d'une fiche ; **qu'est-ce qu'un bon mot de passe** (un mot de passe différent par compte, le coffre retenant à la place de l'utilisateur ; longueur et phrase de passe ; changement immédiat sur soupçon de compromission, périodique raisonnable pour les comptes à privilège, pas de changement imposé trop souvent, d'après le guide SP 800-63B du NIST) ; types de comptes ; Active Directory (domaine, OU, GPO, LAPS) ; ce qui va dans WerbExploitation ; politique d'échange des secrets (interdit en clair par courriel, lien éphémère de confiance comme Password Pusher, canaux séparés) ; **surveillance et exigences envers les prestataires** (dérives fréquentes, exigences de cahier des charges ou de plan d'assurance sécurité : aucun mot de passe par défaut ou commun, remise sécurisée, comptes nominatifs, accès distant maîtrisé, départs, incidents, fin de contrat, contrôle ; surveillance à la réception, revues des comptes, journaux, tests d'intrusion, sensibilisation) ; check-list.

### Développement
- `tests/test_guides.py` : 3 guides, page Mots de passe.

## [1.20.0] — 2026-10

### Ajouts
- **Guides pour débuter** (charte §7.4), dans le menu ❓ Aide et en cartes dans le guide du module :
  - **Les actifs d'un système et leur rôle** : pourquoi tout inventorier ; pour chaque type d'actif de l'inventaire (réseau, serveurs et stockage, postes et mobiles, OT, sûreté et bâtiment, équipements du quotidien) son rôle, s'il a une fonction de sécurité (oui, en partie, non) et ce qu'un attaquant peut en faire ; champs de WerbMap utiles à la sécurité ; pièges fréquents.
  - **Les étages de la cybersécurité : à quoi sert chaque outil** : défense en profondeur par étages (gouvernance, connaître, cloisonner, identités, machines, données, détecter, répondre) ; pour chaque outil, ce qu'il fait, **ce qu'il ne fait pas** et une image (le pare-feu est un douanier qui ne contrôle que ce qu'on lui demande : un flux autorisé reste un chemin pour l'attaquant) ; idées reçues ; récapitulatif en une page ; par où commencer.

### Changements
- Lecteur de guides commun (`guides.js`, copie conforme de la charte) intégré au livrable ; `sources/build.py` intègre `guides/*.md` (`window.WERB_GUIDES`).

### Développement
- Test `tests/test_guides.py`.

## [1.19.0] — 2026-10

### Ajouts
- **Remédiations des tests d'intrusion dans la fiche SI** (MAP-7.4c) : `site:remediations`, publié par WerbPentest 1.6.0, est copié dans la base à l'ouverture de l'espace et au rattachement (`recus.remediations`, champs de l'objet seulement, tracé au journal, ⟳ Actualiser) ; une ligne concerne le SI quand son actif (TAG) est un actif du SI. Tableau 🔗 en lecture seule sous les priorités saisies, par mission et par actif (vulnérabilités ouvertes critiques, élevées, moyennes, faibles ; actions ouvertes, en retard ; prochaine échéance), avec trois repères : critiques ou élevées ouvertes, actions en retard, prochaine échéance. Indicateur **Remédiations ouvertes (tests d'intrusion)** (dont en retard). Repris dans la fiche Word (indicateurs et section 8) avec la date de réception.

### Changements
- `site:remediations` ajouté aux objets lus (`module.json`).

### Développement
- Test `tests/test_si_remediations.py`.

## [1.18.0] — 2026-10

### Ajouts
- **Registre de sauvegardes dans la fiche SI** (MAP-7.4b) : `site:sauvegardes`, publié par WerbExploitation 1.7.0, est copié dans la base à l'ouverture de l'espace et au rattachement (`recus.sauvegardes`, tracé au journal, ⟳ Actualiser) ; une sauvegarde concerne le SI quand sa source (`actifSource`) est un actif du SI. Tableau 🔗 en lecture seule sous les critères saisis, avec deux repères : sauvegarde hors ligne (BCK_3) active, tests de restauration à jour. Repris dans la fiche Word (section 5) avec sa date de réception.

### Changements
- `site:sauvegardes` ajouté aux objets lus (`module.json`).

### Développement
- Test `tests/test_si_sauvegardes.py`.

## [1.17.0] — 2026-10

### Ajouts
- **Sélection multiple et archivage** (TRV-4, charte §7.7) dans le Plan IP, les coffrets, actifs réseau, machines physiques et virtuelles, la matrice de flux, les routes et le NAT (procédures : sélection et suppression) : case par ligne, « tout sélectionner », barre **🗄 Archiver**, **♻ Désarchiver**, **🗑 Supprimer**, **✕ Désélectionner**. Une ligne archivée est déplacée dans la réserve de la base (`archives`, avec date et auteur) : hors publication `site:actifs`, contrôles, TAG proposés, fiches SI et exports ; case « Archivées (n) » pour l'afficher grisée. Désarchivage refusé si le TAG a été repris par une ligne active.
- **Chercher / remplacer** (TRV-5) : bouton **🔁** de chaque table ; colonnes de texte libre seulement (ni TAG, ni adresse IP, ni code de procédure, ni liste, ni référence à un TAG), lignes affichées, aperçu avant d'appliquer.
- **Largeur des colonnes à la souris** (TRV-6) : poignée au bord des en-têtes (sans déclencher le tri), double-clic pour la largeur automatique ; largeurs enregistrées dans la base (`largeurs`), « ↔ Largeurs par défaut ».

### Changements
- Mentions de **WerbIEC62443** (ex-WerbTools_IEC62443, renommé pour suivre WerbNIS2) dans l'aide et la documentation.
- Contrôles : une adresse du Plan IP dont l'actif est archivé est signalée « TAG archivé : adresse encore réservée au Plan IP » (au lieu de « absent des inventaires ») ; idem pour un actif aboutissant.
- Socle 1.9.0 (au lieu de 1.8.0).

### Développement
- Test `tests/test_tables.py`.

## [1.16.0] — 2026-10

### Ajouts
- Bandeau aligné sur la charte : boutons au format commun (icône + libellé, icônes seules sous 1280 px), 📑 pour « Enregistrer sous… » et libellé « Fermer » ; le bouton ☰ propre à WerbMap est conservé (menu dans `#side`).

### Changements
- Socle 1.8.0 (au lieu de 1.7.1).

### Développement
- Test `tests/test_theme.py` : socle 1.8.0.

## [1.15.1] — 2026-10

### Ajouts
- **Base de démonstration : 4 fiches SI d'exemple** (Inventaires › Liste des SI) — SI Supervision ligne 1, SI Infrastructure et services IT, SI Bureautique du site, SI Sûreté (vidéo et contrôle d'accès, avec un réseau isolé). Chacune a ses VLAN, ses besoins D / I / C, un RACI complet (un seul A et au moins un R par tâche), sauvegardes, redondance, synthèse des risques, priorités de remédiation et score : un exemple d'usage prêt à ouvrir. Ajoutées par l'outil (version 5 de la base, auteur admin.demo) : la chaîne d'intégrité reste valide.
- Guide (README) : étape « Liste des SI » dans la découverte de la base DEMO, captures de la liste et d'une fiche.

### Développement
- `tests/demo_si.py` : régénère les fiches SI d'exemple de la base DEMO. `tests/captures.py` : captures 11 (Liste des SI) et 12 (fiche SI). `test_si.py`, `test_si_tri.py`, `test_si_liens.py` partent d'une liste vidée.

## [1.15.0] — 2026-10

### Ajouts
- **Liste des SI : tri et filtre** (MAP-9). Tri par clic sur l'en-tête de chaque colonne, comme les autres tables (▲ A→Z, ▼ Z→A, 3ᵉ clic : sans tri ; D / I / C, flux, actifs, P1, risque EBIOS et score dans l'ordre numérique ; fiche sans valeur en fin de liste). Filtre texte 🔍 sur le nom, la fonction, le périmètre, les VLAN (ID et nom) et les TAG des actifs du SI, avec le compteur « n SI sur N ». « ➖ Fiche SI » ne supprime que les fiches cochées et affichées. Disponible aussi pour un lecteur ; rien n'est enregistré.

### Développement
- `tests/test_si_tri.py` (17 contrôles).

## [1.14.0] — 2026-10

### Changements
- **Plan IP : doublons tolérés en ID VLAN 1** (MAP-10). Les réseaux d'ID VLAN 1 (réseaux isolés) réutilisent souvent le même adressage : une adresse en ID VLAN 1 n'est plus en erreur pour un doublon, ni sur la ligne (case rouge) ni dans les contrôles. Le doublon reste signalé en **information** (« Doublon toléré en ID VLAN 1 », adresses listées). Les doublons sur les autres ID VLAN restent en erreur.
- **Saisie en masse du Plan IP** : une adresse en ID VLAN 1 se rapproche par adresse **et** réseau ; deux adresses identiques de deux réseaux isolés ne sont plus confondues.

### Développement
- `tests/test_plan_ip.py` (10 contrôles).

## [1.13.0] — 2026-10

### Ajouts
- **Fiche SI alimentée par WerbEBIOS** (MAP-7.4, lot 7.4a) : les risques publiés par l'analyse EBIOS du site (`site:syntheseRisques`) sont lus à l'ouverture de l'espace, au rattachement au site ou par **Liste des SI › ⟳ Actualiser**, et copiés dans la base (fiche complète hors espace ; réception tracée au journal). Un risque concerne un SI quand un actif (TAG) de ses biens supports est un actif du SI.
  - Fiche : tableau **Risques EBIOS du SI** (réf., risque, gravité, vraisemblance, niveaux brut et résiduel avec leur libellé, traitement, actifs du SI concernés), en lecture seule à côté de la synthèse saisie ; indicateur **Risque EBIOS le plus élevé (brut → résiduel)**, avec la date de réception.
  - Liste des SI : colonne **Risque EBIOS**.
  - Fiche Word : indicateur et tableau des risques EBIOS du SI.
- **Publication `site:si`** : nom, fonction, D / I / C, ID des VLAN et TAG des actifs de chaque fiche SI, pour que WerbEBIOS les reprenne comme biens supports. Le RACI et les saisies de la fiche ne sont pas publiés.

### Changements
- `module.json › echanges` : `site:si` publié ; `groupe:echelles` (déjà lu depuis la 1.9.0) et `site:syntheseRisques` déclarés comme lus.

### Développement
- `tests/test_si_liens.py` (21 contrôles).

## [1.12.0] — 2026-10

### Ajouts
- **Renommer le TAG** (MAP-5) : bouton ✎ à côté du TAG d'un actif réseau, d'une machine physique ou virtuelle ou d'un coffret, réservé à l'administrateur. Le nouveau TAG doit être libre (casse ignorée) ; les références de la base suivent : Plan IP (TAG et actif aboutissant), coffret des actifs et des machines, hyperviseur des VM, routes, règles de NAT, matrice de flux. Confirmation avec le décompte des références, renommage et chaque référence tracés au journal, rappel de publier l'inventaire pour les autres modules.

### Changements
- **TAG verrouillé après création** (MAP-5) : dans les tables Actifs réseau, Machines physiques, Machines virtuelles et Coffrets, le TAG d'une ligne enregistrée est en lecture seule (identifiant repris par WerbAssets, WerbRecette, WerbPentest, WerbExploitation). Une ligne créée garde son TAG modifiable jusqu'au prochain enregistrement ; un TAG vide reste saisissable. Libellé et emplacement restent modifiables.
- Référentiels : un remplacement d'abréviation proposé par le groupe renvoie au renommage du TAG par l'administrateur.

### Développement
- `tests/test_tag.py` (29 contrôles).

## [1.11.0] — 2026-10

### Ajouts
- **Publication `site:actifs`** (MAP-6) : `modele` (colonne Modèle d'un actif réseau, Modèle d'une machine physique), `firmware` (version firmware d'un actif réseau) et `commentaire`, repris par WerbAssets. Les modules qui lisent une publication antérieure ne sont pas gênés (champs facultatifs).

### Développement
- `tests/test_actifs.py` : champs publiés.

## [1.10.0] — 2026-10

### Changements
- **Actifs réseau › Modèle** (MAP-4) : la colonne « Référence » s'appelle « Modèle » à l'écran, à l'impression, dans le modèle de saisie et les exports Excel. Clé interne `reference` inchangée (bases et publication existantes). Import Excel / CSV et import complet : l'ancien en-tête « Référence » reste reconnu ; l'export dans un classeur d'origine remplit « Modèle » ou « Référence ». La « Référence » des informations de la base et les « Références » des procédures ne changent pas.

### Corrections
- **Page Actifs réseau deux fois trop haute** (MAP-3) : les cellules de lien (`td.url`) étaient en `display:flex` ; sorties du modèle de tableau, les deux colonnes de lien s'empilaient dans une même cellule anonyme (lignes de 66 px, colonnes décalées). Le flex passe dans un bloc intérieur : une ligne par actif (34 px), colonnes alignées. Concerne toutes les tables avec un lien (actifs réseau, machines). Lien long tronqué « … », entier au survol, toujours cliquable.

### Développement
- Colonnes : `xa` liste d'anciens en-têtes acceptés à l'import (`colCle`).
- Test `tests/test_actifs.py`.

## [1.9.0] — 2026-10

### Ajouts
- **Inventaires › Liste des SI** (MAP-7) : tableau des systèmes d'information du site, **➕ Fiche SI** / **➖ Fiche SI** (fiches cochées, confirmation), un clic ouvre la **fiche de synthèse** du SI, d'après la maquette « Exemple_Page_synthèse SI ».
- Fiche : nom, fonction, périmètre ; **VLAN du SI** (plusieurs, choisis dans la Table IP VLAN) ; jauges **D / I / C** sur l'échelle de gravité d'EBIOS RM, reçue du groupe (`groupe:echelles`) à l'ouverture de l'espace et copiée dans la base ; indicateurs ; **VLAN du SI ⇄ VLAN en échange** ; **RACI** propre au SI ; sauvegardes ; redondance et continuité ; synthèse des risques ; priorités de remédiation (P1 / P2 / P3 / Conforme) ; actifs du SI ; commentaire.
- Données **calculées depuis WerbMap**, en lecture seule (🗄️) : nombre de VLAN, flux inter-VLAN autorisés et VLAN en échange (Matrice de flux ; un hôte cité par son TAG est rattaché à son VLAN par le Plan IP), actifs du SI (Plan IP), nombre de priorités P1. Score de risque brut (/100, borné) et maturité : saisis.
- RACI : acteurs pris dans Référentiels › Rôles (listes du groupe, charte §5.9 : un rôle retiré mais employé reste, signalé ⚠) ; R rouge, A bleu, C orange, I vert ; une valeur par case ; un seul A et au moins un R par tâche, signalés sinon, aussi dans les contrôles du tableau de bord.
- **⬇ Imprimer Word** : fiche `.docx` (bibliothèque docx embarquée), habillée du **modèle Word de l'entreprise** (charte §7.2 : modèle commun de l'espace ou fichier, copié dans la base) ; jauges en ★ et cases colorées. Disponible en lecture seule.
- Contrôles : SI sans VLAN, VLAN du SI absent de la Table IP VLAN, RACI incomplet.

### Format de données
- **Schéma 5** : `si` (fiches SI), `echelleDIC` (copie de l'échelle du groupe), `modeles.word` (modèle Word). Une base au schéma 4 s'ouvre sans modification ; les versions antérieures refusent une base au schéma 5 au lieu d'en perdre les fiches SI.

### Développement
- Bibliothèques figées `sources/vendor/bibliotheques.js` (JSZip 3.10.1, docx 9.8.1, empreinte contrôlée par `sources/build.py`) et composant commun `modele-word.js` (copie conforme de la charte).
- Test `tests/test_si.py`.

## [1.8.0] — 2026-10

### Ajouts
- **Zone d'un actif réseau** (MAP-2) : colonne *Zone* (liste des zones des Référentiels) dans la table *Actifs réseau*. La zone saisie fait foi ; elle prime dans la publication WerbSMSI (`site:actifs`) et dans le calcul des conduits.
- Colonne calculée *Zone (VLAN)* : zone(s) des VLAN des adresses IP de l'actif (Plan IP → Matrice VLAN), avec **⚠ conflit** quand la zone saisie n'en fait pas partie.
- Contrôles du tableau de bord : conflit de zone avec la Matrice VLAN (alerte), zone hors référentiel (alerte), zone non renseignée avec la zone proposée (info). Aucun conflit n'est corrigé automatiquement.
- Bouton **🧭 Zones proposées** : renseigne la zone des actifs qui n'en ont pas quand tous leurs VLAN sont dans la même zone, après confirmation, une ligne de journal par actif (éditeur ou administrateur).
- Modèle de saisie, export et import Excel : colonne *Zone*.

### Format de données
- Champ `zone` facultatif sur les lignes de `rsx`, schéma inchangé (4) : une base existante s'ouvre sans modification, ses actifs sans zone gardent la zone déduite de leurs VLAN.

### Développement
- Test `tests/test_zone.py`.

## [1.7.0] — 2026-10

### Ajouts
- **Thème clair / sombre** (charte §7.5, socle 1.7.1) : bouton 🖥️ / ☀️ / 🌙 du bandeau — **Auto** (suit Windows, par défaut), **Clair**, **Sombre** ; thème reçu du portail WerbSMSI dans le lien d'ouverture. Rien n'est mémorisé ; impression et exports toujours en clair.

### Changements
- Socle 1.7.1 (au lieu de 1.6.0) : le bouton du thème se place dans le bandeau, devant le bandeau du verrou.
- Feuille de style de `WerbMap.html` : couleurs écrites en dur passées en variables. Les variables propres à WerbMap (`--mut`, `--pri`, `--pri2`, `--err`, `--head`) reçoivent une valeur sombre ; fonds sous texte blanc sur des variables « fond » foncées dans les deux thèmes (bandeau `--head-fond`, bouton principal et sélecteurs `--pri-fond`) ; en-têtes et filets de tableau, survol, champs en erreur, bandeau d'alerte, lignes en attente, fenêtres (connexion, imports), étiquettes Oui / Non, bilans d'import en masse.
- Matrice VLAN : teintes de criticité (Rouge, Orange, Jaune, Vert) et de statut (en service, réservé, en cours) avec un équivalent sombre, légende et compteurs compris. Impression de la matrice, exports Excel et Word inchangés, en clair.

### Développement
- Test `tests/test_theme.py` : base de démonstration (compte administrateur) avec Windows en sombre puis en clair, les 18 entrées du menu sans fond clair ni texte sombre sur fond sombre, criticité de la matrice VLAN dans les deux thèmes, bandeau foncé, valeurs claires inchangées, cycle du bouton, impression en clair, rien dans le stockage du navigateur.

## [1.6.0] — 2026-10

### Ajouts
- **Listes de choix du groupe** (charte §5.9, socle 1.6.0) : types d'actif, types de machine, abréviations des TAG (paires `PRÉFIXE_ = description`), couches switch, types de NAT, rôles et domaines de procédure sont déclarés dans `module.json › listes` et reçoivent les valeurs publiées par le groupe (`groupe:listes`, portail WerbSMSI 1.4.0). Zones, pare-feux et dénominations des réseaux restent propres au site.
  - Fusion **automatique** après la connexion et à l'ouverture de l'espace (*Administration › Intégration WerbSMSI*) : valeurs ajoutées par le groupe, valeurs propres au site conservées, valeur retirée par le groupe mais employée dans l'inventaire conservée et signalée ⚠ (pour une abréviation : nombre de TAG qui commencent par ce préfixe). Message dans la barre d'état, changements tracés au journal (rôle Éditeur ou Administrateur ; en lecture seule, la fusion est seulement affichée).
  - *Administration › Référentiels* : valeurs 🏢 du groupe affichées à part, **non modifiables** ; la zone de saisie ne contient que les valeurs 📍 propres au site.
  - **Remplacements proposés** (valeur renommée par le groupe, autre écriture d'une valeur du groupe) : bouton *Remplacer* pour un administrateur, qui met à jour l'inventaire ligne par ligne au journal. Une abréviation n'est jamais remplacée automatiquement : un TAG est un identifiant stable repris par les autres modules.
  - Copie des valeurs du groupe gardée dans la base (`inventaire.listesGroupe`), enregistrée avec la version et couverte par la chaîne d'intégrité.

### Développement
- `socle.js` 1.6.0 de la charte WerbSMSI.
- Test `tests/test_listes.py`.

## [1.5.0] — 2026-10

### Ajouts
- **Saisie en masse** sur le Plan IP, les coffrets, les actifs réseau et les machines physiques et virtuelles :
  - **⇩ Modèle de saisie** : classeur `.xlsx` aux titres du classeur d'inventaire, listes déroulantes des valeurs de la base (réseaux, types, coffrets, hyperviseurs, TAG, Oui/Non), feuille « Mode d'emploi » ; vierge ou avec les lignes existantes.
  - **⇧ Importer des lignes** : classeur `.xlsx`/`.xlsm` ou `.csv` (séparateur `;`, `,` ou tabulation, guillemets, UTF-8 avec ou sans BOM) ; colonnes reconnues par leur titre.
  - Modes « ajouter et mettre à jour » (par TAG, par adresse IP pour le Plan IP ; cellule vide sans effet), « ajouter seulement », « remplacer toute la table ».
  - **Rapport avant application** : ajouts, mises à jour, lignes identiques, rejets motivés (TAG manquant, doublon, TAG d'un autre type d'équipement, IP invalide, réseau inconnu), avertissements (valeur hors liste, coffret ou hyperviseur absent, date non reconnue, adresse hors réseau) ; téléchargeable en CSV. Chaque ajout et chaque champ modifié sont tracés au journal.
- Guide du module : section « Saisie en masse ».

### Développement
- Écriture `.xlsx` factorisée (`paquetXlsx`) ; listes déroulantes (`dataValidations`) dans `sheetXml`.
- `tests/test_saisie_masse.py` (Playwright, Edge) : 26 contrôles. Modèles vérifiés dans Excel 16 (ouverture sans réparation, listes déroulantes), fichier enregistré par Excel réimporté.

## [1.4.0] — 2026-10

### Ajouts
- **Verrou commun des bases** (socle 1.5.0, charte §5.7) : à l'ouverture d'une base déjà ouverte par un collègue, choix entre **lecture seule** et **prise de main** ; bandeau permanent « 🔒 Ouvert par Prénom NOM depuis 14:32 » dans l'en-tête. Le fichier est relu à chaque enregistrement, au retour sur l'onglet et chaque minute : si un collègue a pris la main, le bandeau l'indique et l'enregistrement demande confirmation avant de remplacer son travail. Le verrou est retiré à la fermeture et expire 12 h après le dernier enregistrement.
- Le verrou est pris après la connexion. En lecture seule, l'édition et l'administration sont désactivées quel que soit le rôle ; le contrôle de version concurrente (brouillon et rechargement) est conservé.

### Développement
- `socle.js` 1.5.0 de la charte WerbSMSI.

## [1.3.0] — 2026-10

### Changements
- **Menu latéral commun WerbSMSI** (socle 1.3.0, `WerbSocle.menu`) : mêmes catégories repliables avec emoji et chevron que dans les autres modules, et le titre de chaque catégorie est désormais posé sur un **fond de couleur** pour mieux se repérer. Le bouton ☰ masque toujours le menu.
- Les onglets « en préparation » **Licences**, **Certificats**, **MCO** et **Mises à jour OS** sont retirés : ces registres sont gérés par le nouveau module **WerbExploitation** (rubrique Exploitation), qui reprend les actifs publiés par WerbMap.
- **Actifs publiés enrichis** (`site:actifs`) : famille (`reseau`, `physique`, `virtuelle`), emplacement, coffret, système d'exploitation et version, hyperviseur d'une VM, fonction, marque. WerbExploitation s'en sert pour proposer les actifs par thème et reprendre libellé et emplacement. Toujours ni adresse IP, ni VLAN, ni numéro de série.
- `socle.js` 1.4.0 de la charte WerbSMSI.
- **Ouverture depuis le portail** : le portail WerbSMSI affiche une puce par site (et pour le groupe) sous chaque module ; un clic ouvre ce module avec un lien vers la base. Un bouton « Ouvrir … » demande alors un dossier (espace, site ou dossier du module, au choix) puis ouvre la base, enregistrée ensuite à sa place. Déclaré par `module.json › ouvertureParLien`.

### Ajouts
- Bouton **💾 Enregistrer sous…** : enregistre une nouvelle version dans un autre fichier (copie, autre emplacement), qui devient la base ouverte ; l'ancien fichier n'est pas modifié.
- **⬇ Exporter la publication** (Intégration WerbSMSI) : le contenu publié (zones, conduits, actifs) dans un fichier, à importer dans WerbExploitation sans espace WerbSMSI.
- Menu **❓ Aide › Guide du module** : démarrage, enregistrement et emplacement de la base, intégration WerbSMSI, bon à savoir.
- Bouton **🧪 Base de démonstration** sur l'écran d'accès, à côté de *Ouvrir* et *Créer* : ouvre la base DEMO intégrée au livrable, en mode téléchargement (aucun fichier n'est écrasé), avec le rappel des comptes de démonstration.

### Développement
- Dépôt source reconstitué depuis le paquet 1.2.0 publié (livrable reconstruit identique octet pour octet) ; `sources/build.py` réécrit.
- Nouveau `tests/test_parcours.py` (Playwright pour Python, Edge) : menu commun, création de base, saisie d'actifs, version, rattachement, publication enrichie (18 contrôles).
- `tests/captures.py` régénère les captures du guide (`docs/captures/`) depuis la base DEMO ; menu latéral élargi à 232 px.

## [1.2.0] — 2026-10

Intégration à l'environnement WerbSMSI (charte 1.0), module **Inventaires ICS** au niveau site.

### Ajouts
- Onglet **Administration › Intégration WerbSMSI** : choix de l'espace `SMSI_<GROUPE>`, rattachement de la base à un site, nom publié et **SL-T** de chaque zone de sécurité, aperçu des conduits déduits de la matrice de flux, bouton **Publier**.
- Publication dans `sites/<CODE>/publications/werbmap.json` : zones (SL-T, criticité), conduits entre zones, actifs (TAG, type, zone, libellé, criticité). Ni adresse IP, ni VLAN, ni numéro de série. Publication réservée aux éditeurs, base enregistrée, tracée au journal.
- `module.json`, `SECURITY.md`, empreinte `WerbMap.sha256`, `sources/src/signature.js`, `socle.js` 1.1.0 de la charte.
- Assemblage `sources/build.py` (Python seul) vers `application/WerbMap.html`.
- Test de parcours `tests/test_parcours.py` (Playwright pour Python, Edge installé) : 28 contrôles.

### Changements
- `src/` devient `sources/src/`, `exemple/` devient `exemples/`. Le livrable est `application/WerbMap.html`.
- Extension suggérée des nouvelles bases : `.werbmap.json`.
- La version affichée vient de `signature.js` ; `meta generator` porte la version.
- L'import Excel conserve le rattachement WerbSMSI et les SL-T des zones.
- README réorganisé selon le plan de la charte WerbSMSI.

### Sécurité
- **Rien n'est plus conservé dans le navigateur** : suppression des brouillons automatiques en `localStorage` (ils contenaient toutes les données et les empreintes des mots de passe), de la mémorisation de la dernière base et du modèle Excel personnel en IndexedDB, et des préférences de menu. Les modifications non enregistrées restent en mémoire ; un brouillon peut être téléchargé à la fermeture.
- Les données laissées par WerbMap 1.1 ou antérieur sont effacées à l'ouverture. La purge ne touche pas les autres modules WerbSMSI.
- Politique de sécurité du contenu (CSP) : `default-src 'none'`, sans `'unsafe-eval'`.

### Format de données
- **Schéma 4** : enveloppe WerbSMSI, format `WERBMAP`. `data` contient `version`, `savedAt`, `savedBy`, `comptes`, `inventaire`, `versions`, `journal` ; `integrite` reprend les deux dernières empreintes ; `meta.portee`, `meta.site`, `meta.groupeId` pour une base rattachée.
- Inventaire, comptes et journal sont repris tels quels : la **chaîne d'intégrité** des bases existantes reste valable.
- Les bases `werbhat-vlan-ipam` (schéma 3) restent lues et passent au schéma 4 au prochain enregistrement.
- Base de démonstration renommée `exemples/WerbMap_DEMO.werbmap.json` et convertie au schéma 4 (intégrité des 4 versions vérifiée).

### Suppressions
- Bouton « 🔁 Rouvrir » (dernière base mémorisée) et restauration des brouillons à la connexion.

## [1.1.0] — 2026-10

Intégration du menu latéral et des onglets de routage.

### Fonctionnalités
- **Menu latéral par catégories** : Pilotage, Réseau & adressage, Inventaires, Licences & contrats, Routage & filtrage, Certificats & PKI, Maintien opérationnel, Maintien en sécurité, Documentation, Administration.
- Catégories **Licences & contrats** (onglet Licences), **Certificats & PKI** (onglet Certificats), **Maintien opérationnel** (onglet MCO) et **Maintien en sécurité** (onglet Mises à jour OS) : onglets en préparation, sans saisie. Leurs champs seront alignés sur les classeurs Excel de référence. Chaque catégorie se replie, et le bouton **☰** masque le menu. Ces choix sont mémorisés sur le poste.
- Nouvel onglet **Routes** : une ligne par route (destination, masque ou CIDR, `default`, passerelle, interface, métrique, persistance, état), rattachée à une machine physique ou virtuelle. Le CIDR et le VLAN de destination sont calculés.
- Nouvel onglet **NAT** : type (SNAT, DNAT, PAT, masquerade, 1:1), protocole, interfaces, adresses et ports d'origine et traduits, état, rattachés à une machine physique ou virtuelle.
- Filtre **par actif** et pré-remplissage de l'actif à l'ajout d'une ligne.
- Colonne **Routes / NAT** dans les onglets Machines physiques et Machines virtuelles.
- Renommer le TAG d'une machine met à jour ses routes et ses règles NAT. Supprimer une machine prévient si des lignes y sont rattachées.
- Contrôles de cohérence : actif absent des machines, destination ou masque invalide, route en double, passerelle hors des réseaux de l'actif, adresse NAT non reconnue, NAT sans adresse traduite.
- Nouvelle liste de choix **Types de NAT** dans les Référentiels.
- Tableau de bord : compteurs Routes et Règles NAT.
- Export **Classeur simple** : feuilles `Routes` et `NAT`, réimportables.

- **Cadre de procédures SMSI** (catégorie *Procédures SMSI*) :
  - **Catalogue des procédures** : code, titre, domaine, version, statut (Brouillon, En revue, Validée, Obsolète), propriétaire, approbateur, date de validation, prochaine revue et fréquence, objet, domaine d'application, références, déclencheurs, lien vers le document SMSI.
  - **Fiches de procédure** : étapes rattachées à une procédure, avec phase, section, responsable, moyens, preuve attendue et lien.
  - Présentation **par phase** (étapes regroupées, ordre modifiable par ▲ ▼) et présentation **rédigée** (document SMSI numéroté), exportable en **Word (.doc)** et en PDF.
  - Modèles prêts à adapter : PLM, Mise à jour des systèmes (OS et firmware), Certificats, Licences, MCO, procédure vierge.
  - Contrôles : procédure sans code, en double ou sans étape, validée sans approbateur, revue échue ou non planifiée, étapes sans responsable.
  - Référentiels **Rôles** et **Domaines de procédure**. Compteur « Procédures validées » au tableau de bord.
  - Export simple : feuilles `Procedures` et `Procedures_Etapes` (remplacent `MATRICE PLM`), réimportables.

### Changements
- La « Procédure – matrice PLM » devient la procédure `PRO-PLM-001` du catalogue. Les étapes existantes y sont rattachées automatiquement à l'ouverture d'une base 1.0.
- L'import de la feuille `MATRICE PLM` ne remplace plus une procédure PLM modifiée dans la base.
- **Anonymisation du kit** : le modèle Excel intégré, le modèle vierge et les fichiers DEMO ne contiennent plus de noms de sites ou d'organisation, ni de métadonnées d'auteur, de tenant, d'étiquette de sensibilité ou de bibliothèque SharePoint. La macro VBA propre à un site et son bouton ont été retirés du modèle fourni (les macros des modèles personnels restent conservées à l'export).
- La colonne de la matrice de flux devient **LIAISON INTERCO**. Un en-tête suivi d'un complément (par exemple `LIAISON INTERCO <site>`) reste reconnu, à l'import comme à l'export dans un modèle personnel.
- Le modèle intégré s'appelle `Modele_vierge_Base_Inventaires_actifs.xlsm`.
- Captures d'écran du README régénérées (menu latéral).

### Corrections
- L'import d'un export simple ne demande plus de choisir entre « TableIP_VLAN » et « Journal » : les feuilles de rapport (Anomalies, Versions, Journal, Informations) sont ignorées par la détection.
- Les onglets horizontaux sont remplacés par le menu latéral. Les onglets existants ne changent pas.
- L'import d'un classeur sans feuilles `Routes` / `NAT` (par exemple le classeur modèle) **conserve** les routes et le NAT de la base.

### Compatibilité
- Les bases 1.0 s'ouvrent sans conversion, avec des listes Routes et NAT vides.
- ⚠ Une base enregistrée en 1.1 puis réenregistrée avec WerbMap 1.0 perd ses routes, son NAT et son catalogue de procédures (les étapes sont conservées). Il faut passer tous les postes en 1.1.
- Le classeur modèle `.xlsm` n'a pas de feuilles Routes et NAT. Ces données ne sont donc pas exportées par « Remplir mon classeur modèle ».

## [1.0.0] — 2026-10

Première version publiée sous le nom **WerbMap**.

### Fonctionnalités
- Matrice VLAN 100-499 avec criticité par plage et statut par case (en service, réservé, en cours).
- Réseaux isolés hors plages (VLAN 1…), reportés automatiquement dans la Table IP VLAN.
- Table IP VLAN générée automatiquement : CIDR, masque, passerelle, broadcast, plage d'hôtes, taux d'occupation.
- Plan IP avec prochaine IP libre, contrôle des doublons et des adresses hors réseau.
- Inventaires : coffrets, actifs réseau, machines physiques et virtuelles. Matrice de flux avec export CSV par pare-feu. Procédure PLM.
- Tri A→Z / Z→A sur toutes les colonnes et filtre par ID VLAN.
- Contrôles de cohérence (chevauchements, doublons, TAG inconnus, conventions de nommage).
- Base partagée en JSON sur SharePoint synchronisé, avec détection des conflits et brouillons locaux.
- Comptes et rôles (Administrateur, Éditeur, Lecteur), verrouillage après inactivité.
- Versions numérotées, journal champ par champ, chaîne d'intégrité SHA-256.
- Import Excel par reconnaissance des en-têtes (feuilles `VLAN-xxx`, choix du site).
- Export dans le classeur modèle `.xlsm` (mise en forme, tableaux, formules et macros conservés), export simple `.xlsx`, impression PDF.

### Changements
- Renommage de « Base Inventaires Actifs » en **WerbMap** (titre, en-têtes, exports, icône).
- Les nouvelles bases sont proposées sous le nom `WerbMap_SITE.json`.
- Le format interne des bases est inchangé : les bases existantes restent compatibles.
