<!-- WerbSMSI – Développé par @WerbHat : premiers pas, du dossier vide au tableau de bord -->
# En route avec WerbSMSI — vos premiers pas, station par station

Bienvenue à bord. Ce guide vous emmène **du dossier vide au premier tableau de bord**, en une demi-journée environ. La route compte un départ, sept stations et un terminus : à chaque station, un geste à faire, la personne qui le fait et un **billet à composter** (une petite liste à cocher) avant de repartir.

![Le plan de la route : départ, sept stations et terminus](images/route_premiers_pas.svg)

> **Vous découvrez WerbSMSI ?** Faites d'abord le trajet dans l'**espace de démonstration** livré avec WerbSMSI (`demo/SMSI_GROUPE_DEMO`) : le portail le propose à l'ouverture, et il s'ouvre **sans mot de passe**, directement en administrateur de démonstration (`admin.demo`). Pour essayer les autres rôles, « Se déconnecter » puis `tech.demo` / `Demo-Tech-2026` (éditeur) ou `audit.demo` / `Demo-Audit-2026` (lecteur). Rien de ce que vous y faites ne touche vos vraies données. Pour le contexte (ce qu'est un SMSI, qui fait quoi, la feuille de route sur douze mois), lisez [Démarrer avec WerbSMSI](1-Demarrer_avec_WerbSMSI.md).

> **Vous ne savez pas par où commencer ?** À l'ouverture du portail, sans espace ouvert, deux choix s'affichent : **Ouvrir l'espace** (si vous avez déjà le dossier) ou **Je commence**. Ce dernier explique en quelques lignes ce qu'est un SMSI, propose un **questionnaire de 8 questions** (environ 2 minutes, rien n'est enregistré) puis un **parcours selon votre niveau** — *Néophyte*, *Quelques bases* ou *Expérimenté* — avec une **feuille de route visuelle** (stations, allers-retours, modules à utiliser). Il vous accompagne ensuite pour **créer l'espace** : seuls les modules de votre parcours restent affichés (les autres se réaffichent dans ⚙️ Administration › Paramètres), et la feuille de route reste dans le menu **Ma feuille de route**. Au moment de créer l'espace, une carte facultative **« Cadrage de la direction »** propose quelques questions écrites (organisation, enjeux, qui décide, prestataires…) : les réponses sont transmises à **WerbGouvernance › 🚀 Lancer la gouvernance**, qui prépare la politique, les rôles et le plan d'actions après votre relecture.

---

:::debutant L'essentiel en trente secondes

WerbSMSI se met en place en trois gestes : **1.** créer *l'espace*, un dossier protégé sur votre drive (**🏠 Accueil › Créer mon espace**) ; **2.** créer le premier compte administrateur ; **3.** créer les bases des sites en cochant un tableau (**🏠 Accueil › Créer les bases**), puis les ouvrir d'un clic.

Le reste (comptes d'équipe, droits, raccourcis, publications) peut attendre : ouvrez les zones « Aller plus loin » quand vous en aurez besoin. Vous préférez être guidé ? Depuis l'accueil du portail, **Je commence** pose quelques questions puis crée l'espace avec vous.

:::

## 🚉 Départ — Préparer le voyage

⏱ 10 minutes · 👤 l'équipe SMSI du groupe et la personne qui gère le drive

Trois choses dans le sac avant de partir :

- **Microsoft Edge** sur chaque poste. WerbSMSI écrit directement dans les dossiers du drive : Edge (ou Chrome) le permet, Firefox non (il télécharge les fichiers, qu'il faut ensuite déplacer à la main).
- **Un drive protégé** (SharePoint synchronisé, partage réseau) où ranger l'espace, avec la possibilité de régler les droits **par dossier**.
- **Le dossier WerbSMSI** (le portail et les modules), accessible aux utilisateurs : sur le drive ou copié sur les postes.

> 🔐 La vraie protection des données, ce sont **les droits du drive**. Les comptes de WerbSMSI disent qui fait quoi et adaptent les écrans ; ils n'empêchent pas une personne qui a les droits du dossier d'ouvrir un fichier.

🎫 **Billet à composter**

- [ ] Edge est installé sur les postes des utilisateurs
- [ ] Le dossier qui accueillera l'espace est choisi sur le drive protégé
- [ ] La personne qui règle les droits du drive est prévenue (station 2)

---

## 🗺️ Station 1 — Le plan de la ligne

⏱ 10 minutes de lecture · 👤 tout le monde

Avant de rouler, regardez la carte. WerbSMSI s'articule en **quatre pièces** :

| Pièce | Image | Ce que c'est |
|---|---|---|
| **Le portail** `WerbSMSI.html` | la gare centrale | La page d'accueil : il crée et ouvre l'espace, vous connecte, crée les bases vides des sites, montre les sites, les bases et les publications, lance chaque module sur la bonne base, et consolide (tableau de bord, dossier d'audit). Il ne modifie jamais une base existante. |
| **L'espace** `SMSI_<SIGLE>` | le territoire | Un dossier sur le drive : `groupe/` pour les bases du groupe, `sites/<CODE>/` pour chaque site, `publications/` pour ce qui circule, et quelques fichiers de description à la racine (groupe, comptes, droits). |
| **Les modules** | les ateliers | Dix-neuf outils spécialisés (inventaire, risques, conformité, exploitation, continuité…). Chacun travaille sur **sa base**, un fichier `.json` rangé dans le dossier de sa rubrique. |
| **Les publications** | le courrier | Quand un module publie, il dépose une **synthèse** dans `publications/`. Les autres modules et le tableau de bord la lisent. Les détails restent dans la base, chez le site. |

Le circuit, en une phrase : **chaque site tient ses bases, chaque module publie sa synthèse, le groupe consolide** — sans jamais recopier les détails d'un site.

```
SMSI_GDI/                       ← l'espace (racine : équipe SMSI du groupe)
├── werbsmsi.groupe.json        ← organisation, sites, bases du groupe
├── werbsmsi.comptes.json       ← comptes et droits (station 3)
├── DROITS.md                   ← les droits à appliquer sur le drive
├── publications/               ← synthèses du groupe, lues par tous
├── groupe/<rubrique>/          ← bases du groupe (gouvernance, risques…)
└── sites/LYON/
    ├── werbsmsi.site.json      ← bases déclarées du site
    ├── publications/           ← synthèses du site
    └── <rubrique>/             ← bases du site (inventaires, exploitation…)
```

Les modules se répartissent en **sept étapes**, de la gouvernance à l'amélioration continue : gouverner, connaître son SI, comprendre les risques, maîtriser les exigences, contrôler le terrain, assurer la résilience, faire vivre le SMSI. L'accueil du portail les présente dans cet ordre : inutile de tout utiliser dès le premier jour.

Le **menu du portail**, une fois l'espace ouvert :

| Menu | Ce qu'on y trouve |
|---|---|
| 🏠 **Accueil** | *Créer les bases* (administrateur), *Rubriques et modules*, *Ma feuille de route* — et *Créer mon espace* tant qu'aucun espace n'est ouvert |
| 🏢 **Groupe et sites** | *Vue d'ensemble du groupe* (bases du groupe, sites, conformité), puis une page par site (*Site LYON*, *Site NANTES*…) |
| 📊 **Pilotage et audit** | *Tableau de bord GRC*, *Référentiel documentaire*, *Préparer un audit* |
| 🛠️ **Outils** | Vérifier les modules, outils compagnons, modèles de documents |
| ⚙️ **Administration** | Comptes et droits, sauvegarde, listes de choix, sources publiques, paramètres |
| ❓ **Aide** | Ce guide et les autres, le recueil de tous les guides |

🎫 **Billet à composter**

- [ ] Je sais ce que sont le portail, l'espace, les modules et les publications
- [ ] Je sais qu'une base est un fichier rangé dans le dossier de sa rubrique
- [ ] Je sais trouver la page du groupe (🏢 Groupe et sites) et les vues de pilotage (📊 Pilotage et audit)

---

## 🏗️ Station 2 — Bâtir l'espace

⏱ 15 minutes · 👤 l'équipe SMSI du groupe

1. Ouvrez `portail\WerbSMSI.html` dans **Edge**. Indiquez votre nom si le portail le demande (il servira tant qu'aucun espace n'est ouvert).
2. Menu **🏠 Accueil › Créer mon espace** (en tête du menu tant qu'aucun espace n'est ouvert) : organisation, **sigle** (il nomme le dossier, `SMSI_GDI` par exemple), classification, responsable, puis **une ligne par site** (code en majuscules : `LYON`, `NANTES` ; il ne changera plus).
3. **Choisir le dossier parent et créer** : WerbSMSI crée le dossier `SMSI_<SIGLE>`, les dossiers de chaque rubrique et de chaque site, le fichier `DROITS.md`, et publie le catalogue de départ des sources publiques. Tout se fait depuis le portail : aucune commande à lancer.
4. Appliquez sur le drive les droits décrits dans **`DROITS.md`** :

| Dossier ou fichier | Équipe SMSI groupe | Équipe du site X | Autres sites |
|---|---|---|---|
| racine : `werbsmsi.groupe.json`, `werbsmsi.comptes.json`, `publications/` | lecture-écriture | lecture | lecture |
| `groupe/` | lecture-écriture | aucun | aucun |
| `sites/X/` | lecture (écriture si le groupe administre) | lecture-écriture | aucun |

Un nouveau site plus tard ? Espace ouvert, **🏠 Accueil › Créer les bases**, bouton **📍 Ajouter un site…** : code et nom, puis **Créer sites/CODE/**.

🎫 **Billet à composter**

- [ ] Le dossier `SMSI_<SIGLE>` existe sur le drive, avec un dossier par site
- [ ] Les droits de `DROITS.md` sont appliqués (héritage désactivé sur `groupe/` et sur chaque site)
- [ ] L'historique des versions du drive est activé : il sert de filet de sécurité

---

## 🔑 Station 3 — Prendre les clés

⏱ 5 minutes · 👤 un membre de l'équipe SMSI du groupe

Dès qu'un espace s'ouvre dans le portail, une **connexion** est demandée. Un espace neuf n'a pas encore de compte : le portail propose de **créer le compte administrateur**.

1. Identifiant (`prenom.nom`), nom (« Prénom NOM »), mot de passe de **12 caractères au moins**, qui ne contient pas l'identifiant.
2. **Créer le compte et entrer** : ce premier compte est **administrateur du groupe et de tous les sites**.

Pourquoi seule l'équipe du groupe peut le faire ? Le compte s'écrit dans `werbsmsi.comptes.json`, à la racine de l'espace. Seule l'équipe SMSI du groupe a le droit d'y écrire (station 2) : un correspondant de site ne peut donc pas se déclarer administrateur.

Une fois connecté :

- le bouton **👤** du bandeau montre votre nom, vos droits et l'heure de fin de session, et permet de **changer votre mot de passe** ou de **vous déconnecter** ;
- la **session dure 12 heures**, gardée en mémoire seulement : rien n'est écrit dans le navigateur. À l'échéance, le portail redemande la connexion ;
- les mots de passe ne sont jamais enregistrés en clair (empreinte PBKDF2-SHA256).

> 💡 Créez **deux** comptes administrateurs du groupe (station 4) : si l'un oublie son mot de passe, l'autre lui en donne un nouveau.

🎫 **Billet à composter**

- [ ] Le compte administrateur est créé et je suis connecté
- [ ] Le mot de passe est rangé dans le coffre-fort de l'équipe

---

:::plus Les badges : comptes et droits

## 🎫 Station 4 — Distribuer les badges

⏱ 20 minutes · 👤 un administrateur du groupe

Menu **⚙️ Administration › Comptes et droits**. La page est une **matrice** : une ligne par compte, une colonne pour le **groupe** et une par **site**. Dans chaque case, un rôle :

| Rôle | Ce qu'il permet |
|---|---|
| — (vide) | Aucun accès à ce périmètre |
| **Lecteur** | Consulter et exporter ; les bases s'ouvrent en **lecture seule** |
| **Éditeur** | Modifier, enregistrer et **publier** |
| **Administrateur** | Tout, et sur la colonne Groupe : les comptes, les paramètres et l'administration de l'espace |

Un site se consulte avec un rôle **sur ce site ou sur le groupe**. Exemple de répartition :

| Compte | Groupe | LYON | NANTES |
|---|---|---|---|
| RSSI du groupe | Administrateur | Administrateur | Administrateur |
| Analyste SMSI du groupe | Éditeur | Lecteur | Lecteur |
| Correspondant cyber de Lyon | — | Éditeur | — |
| Technicien de Nantes | — | — | Éditeur |
| Auditeur externe (le temps de l'audit) | Lecteur | Lecteur | Lecteur |

Pour chaque personne :

1. **➕ Ajouter un compte** : identifiant, nom, mot de passe initial (12 caractères au moins), puis **Ajouter à la matrice**.
2. Choisissez ses rôles dans sa ligne : la case prend la couleur du rôle.
3. **💾 Enregistrer**. Transmettez le mot de passe initial **par un autre canal** que l'identifiant.

Les garde-fous de la page :

- l'enregistrement est **bloqué** s'il ne reste plus d'administrateur du groupe actif ;
- elle **signale** un compte sans aucun droit et un site sans éditeur ;
- un compte n'est **jamais supprimé** : **Désactiver** le retire, en gardant la trace de ce qu'il a fait ;
- **🔑** donne un nouveau mot de passe (mot de passe oublié). Un utilisateur de site ne peut pas changer le sien lui-même, car la racine de l'espace est en lecture seule pour lui : c'est l'administrateur qui le fait ;
- **🖨 Imprimer**, **⬇ Exporter (CSV)** et le **journal des comptes** (qui a changé quoi, quand, avant, après) servent à la revue des droits et à l'audit.

**Vous utilisiez déjà WerbMap avec ses propres comptes ?** Ouvrez chaque base WerbMap depuis le portail en administrateur du groupe, puis *Administration › Intégration WerbSMSI › 👥 Importer dans les comptes de l'espace*. Chaque compte arrive avec son mot de passe actuel et son rôle sur le site de la base (un administrateur de la base devient administrateur du site). Enregistrez ensuite une version de la base : elle ne garde plus ses anciens comptes.

🎫 **Billet à composter**

- [ ] Chaque personne a son compte, avec ses rôles dans la matrice
- [ ] Il y a au moins deux administrateurs du groupe
- [ ] Chaque site a au moins un éditeur
- [ ] La matrice est exportée et classée (première revue des droits)

---


:::

## 📦 Station 5 — Poser les bases

⏱ 5 minutes pour tous les sites · 👤 un administrateur (création), puis les éditeurs des sites (saisie)

**1. Cocher les bases à créer.** Menu **🏠 Accueil › Créer les bases**. Un tableau croise les **modules**, regroupés par étape du parcours, et les colonnes **Groupe**, **LYON**, **NANTES**… Dans chaque case :

| Case | Signification |
|---|---|
| ✅ *Ouvrir* | La base existe : un clic l'ouvre dans son module |
| ☐ *créer* | Pas encore de base : cochez pour la créer |
| — | Ce module ne s'utilise pas à ce niveau (WerbMap au groupe, WerbGouvernance sur un site…) |

Cochez case par case, par **ligne** (un module pour tous les sites), par **colonne** (tous les modules d'un site) ou d'un coup avec **Modules de mon parcours**. Un doute sur un module ? Son **❓** rappelle en quelques lignes à quoi il sert, où il s'utilise, ce qu'il publie et le nom de la base qui sera créée.

**2. Créer.** Le bouton **Créer n base(s)** vérifie, juste avant d'écrire, qu'aucune base du module n'existe déjà sur ce site (rien n'est jamais remplacé). Pour chaque case, le portail :

- écrit la base vide dans le dossier de sa rubrique, sous un nom lisible : `sites/LYON/exploitation/Exploitation_LYON.werbexploitation.json` ;
- la **rattache** au groupe et au site ;
- la **déclare** dans `sites/LYON/werbsmsi.site.json` avec un libellé (« WerbExploitation — Usine de Lyon »).

Le compte rendu liste les bases créées, chacune avec son bouton **Ouvrir ↗**.

**3. Ouvrir et remplir.** Chaque base s'ouvre dans son module avec **votre compte de l'espace**, sans autre identification ni création de compte : le module complète la base vide (tables, paramètres par défaut) et l'éditeur du site commence la saisie. **Enregistrer** écrit au même endroit, sans fenêtre.

Un site arrivé plus tard ? Bouton **📍 Ajouter un site…** de la même page, puis cochez sa colonne.

:::plus Créer une base à la main, depuis le module

Utile pour une **deuxième base** du même module sur un site (une autre analyse EBIOS, un autre projet IEC 62443), que la page *Créer les bases* ne crée pas.

**1. Créer la base dans le module.** Ouvrez le module (bouton **Ouvrir** de sa carte sur l'accueil) : il **reprend votre compte**, sans nouvelle connexion. Cliquez **✨ Nouvelle base**.

**2. La rattacher à son site.** Dans le module, **Intégration WerbSMSI › Choisir l'espace…** : sélectionnez le dossier `SMSI_<SIGLE>`, choisissez le site, puis **Rattacher**.

**3. L'enregistrer au bon endroit.** **Enregistrer** (Ctrl+S) dans le dossier de la rubrique du site (`SMSI_<SIGLE>\sites\LYON\risques\` par exemple), en gardant la fin du nom (`.werbebios.json`).

**4. La déclarer dans le portail.** **Actualiser**, puis **🏢 Groupe et sites › Site LYON**, carte **🗂️ Bases du site** : la ligne « non déclarée » propose **Déclarer**. Donnez un libellé, validez : sa puce devient verte.

Dossiers et fins de nom, module par module :

| Module | Base du groupe | Base de site | Fin du nom de fichier |
|---|---|---|---|
| WerbGouvernance | `groupe/gouvernance/` | — | `.werbgouvernance.json` |
| WerbCyberDoc | `groupe/gouvernance/` | — | `.werbcyberdoc.json` |
| WerbMap | — | `sites/<CODE>/inventaires/` | `.werbmap.json` |
| WerbAssets | — | `sites/<CODE>/inventaires/` | `.werbassets.json` |
| WerbCartoSI | — | `sites/<CODE>/inventaires/` | `.werbcartosi.json` |
| WerbEBIOS | `groupe/risques/` | `sites/<CODE>/risques/` | `.werbebios.json` |
| WerbNIS2 | `groupe/conformite/` | `sites/<CODE>/conformite/` | `.werbnis2.json` |
| WerbIEC62443 | `groupe/conformite/` | `sites/<CODE>/conformite/` | `.werbiec62443.json` |
| WerbPresta | `groupe/conformite/` | `sites/<CODE>/conformite/` | `.werbpresta.json` |
| WerbRGPD | — | `sites/<CODE>/conformite/` | `.werbrgpd.json` |
| WerbExploitation | `groupe/exploitation/` | `sites/<CODE>/exploitation/` | `.werbexploitation.json` |
| WerbRecette | — | `sites/<CODE>/exploitation/` | `.werbrecette.json` |
| WerbPentest | — | `sites/<CODE>/exploitation/` | `.werbpentest.json` |
| WerbExploitAD | — | `sites/<CODE>/exploitation/` | `.werbexploitad.json` |
| WerbDocTech | `groupe/exploitation/` | — | `.werbdoctech.json` |
| WerbPCR | — | `sites/<CODE>/continuite/` | `.werbpcr.json` |
| WerbVeille | `groupe/continuite/` | `sites/<CODE>/continuite/` | `.werbveille.json` |
| WerbAcademie | `groupe/continuite/` | — | `.werbacademie.json` |
| WerbCyberArcade | `groupe/continuite/` | — | `.werbcyberarcade.json` |

WerbReferentiels n'a pas de base : il se consulte. Quelques modules ont leurs mots à eux : **WerbMap** (*➕ Créer une nouvelle base…* demande d'abord l'emplacement, le rattachement se fait dans *Administration › Intégration WerbSMSI*), **WerbIEC62443** (*Nouveau projet*), **WerbGouvernance** (base rattachée au **groupe**). WerbExploitAD s'ouvre seul (sans lien depuis le portail) : ouvrez le module, puis sa base.

:::

🎫 **Billet à composter**

- [ ] Les bases des modules du parcours sont créées : ✅ dans *Créer les bases*
- [ ] Chacune s'ouvre d'un clic dans son module, avec mon compte de l'espace
- [ ] Les éditeurs des sites savent quelle base remplir

---

:::plus Raccourcis et circulation des données

## 🚀 Station 6 — Prendre le raccourci

⏱ 5 minutes · 👤 chaque utilisateur

Désormais, on ne cherche plus les fichiers : on clique la **puce** de la base, sous la carte du module, dans la page du site (**🏢 Groupe et sites › Site LYON**, raccourcis colorés par étape en haut de page) ou dans la page du groupe (accès rapide aux bases du groupe).

| Puce | Signification |
|---|---|
| 📍 LYON (verte) | Base déclarée : un clic l'ouvre |
| 📍 LYON (orange) | Base présente mais pas encore déclarée (déjà cliquable) |
| 📍 NANTES (grise) | Aucune base pour ce site |
| 🔒 PARIS | Dossier du site absent, ou droits du drive insuffisants |

Ce qui se passe au clic :

- le module s'ouvre dans un nouvel onglet avec **votre compte** : le portail lui remet un **ticket** signé, valable 12 heures. Pas de nouvelle connexion ;
- avec l'option **🔗 Raccourcis** du portail (cochée par défaut, en haut à droite), la base **s'ouvre directement**. Si Edge demande d'abord d'autoriser l'accès au dossier, le module affiche *Base demandée par le portail* et son bouton **📂 Ouvrir** ;
- sans raccourci, la fenêtre de Windows demande un **dossier** : celui de l'espace de préférence (`SMSI_<SIGLE>`). Le module trouve la base tout seul ;
- vos **droits suivent** : Lecteur sur ce site, la base s'ouvre en **lecture seule** (bandeau « Lecture seule · compte … ») ;
- si un collègue a déjà la base ouverte, le bandeau l'indique (« Ouvert par … ») : vous choisissez la lecture seule ou la prise de main.

> 💡 Épinglez le dossier de l'espace dans **Accès rapide** de l'Explorateur Windows (clic droit › Épingler) : il sera à un clic dans la fenêtre de choix.

Un module ouvert **hors du portail**, sur l'espace, demande la connexion à son tour. Ouvert sur un fichier isolé, **hors espace**, il demande seulement votre nom.

🎫 **Billet à composter**

- [ ] J'ouvre ma base d'un clic sur sa puce
- [ ] Je sais lire le bandeau (lecture seule, ouvert par un collègue)

---

## 📡 Station 7 — Faire circuler

⏱ 5 minutes par module · 👤 les éditeurs des sites et du groupe

Une base qui ne publie pas reste muette pour le groupe. Dans chaque module : **Intégration WerbSMSI › 📤 Publier** (il faut le rôle **Éditeur** sur le site, ou sur le groupe pour une base du groupe). Le module dépose sa synthèse dans `publications/` : niveaux de risque, taux de conformité, compteurs. Jamais les détails.

Ces synthèses nourrissent :

- les **autres modules** du site (l'inventaire WerbMap alimente WerbEBIOS, WerbExploitation, WerbPCR…) ;
- le **📊 Tableau de bord GRC** du portail (menu 📊 Pilotage et audit) : chiffres clés, points à traiter, conformité, hygiène, matrice des risques et fraîcheur des publications. Voir le guide [Tableau de bord GRC](3-Tableau_de_bord_GRC.md) ;
- le **📚 Référentiel documentaire** (même menu) : politiques, procédures, fiches réflexes, schémas, documentation constructeur, site par site ;
- le **🗂️ dossier d'audit** (*📊 Pilotage et audit › Préparer un audit*) : profil NIS2 ou hygiène ANSSI, un PDF par famille de preuves à l'en-tête de votre modèle Word, le détail de chaque base en Excel, une synthèse avec la correspondance exigences → preuves, le tout dans une **archive chiffrée** dont vous donnez le mot de passe à l'auditeur. Voir le guide [Préparer un audit](4-Dossier_audit.md).

🎫 **Billet à composter**

- [ ] Chaque module en service a publié au moins une fois
- [ ] Le tableau de bord GRC affiche le site
- [ ] Dans *Préparer un audit*, les familles de preuves du site sont « à jour »

---


:::

## 🏁 Terminus — Le rythme de croisière

Vous voilà arrivé : l'espace est bâti, les badges distribués, les bases posées, les synthèses circulent. La suite se joue dans la durée :

- **republier** après chaque revue : le tableau de bord signale une publication de plus de 90 jours ;
- **revoir les droits** chaque trimestre : export de la matrice, désactivation des comptes qui partent, journal des comptes ;
- **sauvegarder l'espace** (bouton du bandeau, *Administration › Sauvegarde et restauration*) avant toute grosse opération ;
- **nettoyer l'espace** après une réorganisation (base supprimée, déplacée ou renommée, base de site reprise au groupe) : *⚙️ Administration › Nettoyage de l'espace* simule d'abord, sans rien écrire, puis sauvegarde chaque fichier touché dans `_sauvegardes/nettoyage/` avant de retirer les lignes cochées ;
- **préparer les audits** depuis *📊 Pilotage et audit › Préparer un audit*, après avoir fait republier les modules concernés ;
- suivre la feuille de route sur douze mois du guide [Démarrer avec WerbSMSI](1-Demarrer_avec_WerbSMSI.md).

:::plus Si quelque chose bloque

### 🩺 Si quelque chose bloque en chemin

| Symptôme | Cause probable et remède |
|---|---|
| Puce grisée | Fichier dans un autre dossier ou un sous-dossier (`exploitation\2026\`), ou extension modifiée ; ou base pas encore créée : *🏠 Accueil › Créer les bases* |
| Puce absente après l'enregistrement | Portail non relu : **Actualiser** |
| Pas d'entrée *Créer mon espace* dans le menu | Un espace est déjà ouvert : **Fermer l'espace** pour en créer un autre |
| Pas d'entrée *Créer les bases* | Réservée aux administrateurs, espace ouvert |
| 🔒 sur un site | Dossier du site absent ou droits du drive insuffisants |
| « Connexion requise » ou fenêtre de connexion dans un module | Module ouvert hors du portail, ou session de plus de 12 heures : connectez-vous |
| Base en « Lecture seule · compte … » | Votre compte n'est pas Éditeur sur ce site : demandez-le à un administrateur du groupe |
| « Écriture impossible à la racine de l'espace » | Créer ou modifier les comptes demande le droit d'écriture sur la racine (équipe SMSI du groupe) |
| « … pas celui de la base demandée » | Un autre espace a été choisi dans la fenêtre : choisissez l'espace d'origine |
| « Le dossier … ne mène pas à … » | Dossier choisi hors du chemin de la base : choisissez l'espace, le site ou le dossier du module |
| « Publications sans base à cet endroit » au-dessus des bases ou du tableau de bord | Base supprimée, déplacée ou reprise au groupe : ses anciennes publications sont ignorées ; un administrateur les retire avec *⚙️ Administration › Nettoyage de l'espace* |
| Une publication d'un autre module n'apparaît pas | Le module relit les publications au changement de page, au retour sur l'onglet et chaque minute : changez de page, ou attendez une minute |
| Mot de passe oublié | Un administrateur du groupe en donne un nouveau (🔑 dans *Comptes et droits*) |


:::

:::expert Bon à savoir

### 🔐 Bon à savoir

- Aucune donnée n'est conservée dans le navigateur. Seule exception, l'option **🔗 Raccourcis** : le portail y garde la **référence** au dossier de l'espace (pas son contenu), effacée à la fermeture du portail ou de l'espace.
- Le portail n'écrit que sur action explicite : création d'un espace ou d'un site, **création de bases vides** et déclaration d'une base, comptes, paramètres, le **dossier d'audit**, écrit hors de l'espace après votre autorisation, et le **nettoyage de l'espace**, qui ne touche que des fichiers de publication, après sauvegarde. Il ne modifie jamais une base existante.
- Les comptes tracent et guident ; la confidentialité reste celle des droits du drive.

Bonne route ! 🛣️


:::
