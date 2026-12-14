<!-- WerbGouvernance – Développé par @WerbHat -->
# Rédiger et déployer les politiques thématiques

La politique de sécurité (PSSI) fixe le cadre. Sur le terrain, ce sont des **règles précises** qui s'appliquent : « interdit d'utiliser le poste du prestataire pour configurer un automate », « une copie de sauvegarde hors du réseau de production », « un registre à remplir à chaque intervention ». Une **politique thématique** réunit ces règles par sujet (sauvegarde, accès, prestataires et télémaintenance, supports amovibles, correctifs…), avec son propre cycle de vie : rédaction, approbation, version, revue, publication pour les sites.

:::debutant L'idée à retenir

Une politique thématique = **un thème, des règles numérotées, un document approuvé**. Vous partez d'un **modèle** (12 thèmes prêts) ou du **catalogue PSSI**, vous relisez les règles, vous désignez le propriétaire, vous faites approuver, puis vous **publiez** : les sites reçoivent les règles de la politique approuvée.

:::

## 1. Créer une politique

Menu **Cadre › Politiques thématiques**. Trois façons de créer :

| Départ | Quand l'utiliser |
|---|---|
| **Modèle de thème** | Vous voulez un point de départ rédigé : sauvegarde et reprise, accès et comptes, administration, prestataires et télémaintenance, supports amovibles, correctifs, postes et serveurs, réseau et cloisonnement, systèmes industriels, cryptographie et secrets, journalisation, incidents. |
| **Catalogue PSSI** | Vous voulez reprendre les règles d'un domaine de la PSSI. Option « suivre les choix de l'assistant PSSI » : les principes écartés ne sont pas repris, les règles adaptées le sont. |
| **Vierge** | Le thème n'existe pas encore. |

Les règles créées sont des **propositions** : relisez-les, corrigez-les, complétez-les. Elles sont copiées : modifier la politique ne change ni le modèle ni la PSSI.

## 2. Écrire de bonnes règles

Chaque règle porte :

- un **identifiant stable** (`POL-SAU-03`) : il ne change jamais et n'est jamais réutilisé, même si la règle est retirée ;
- une **nature** : *interdit*, *obligatoire*, *recommandé* ou *information* ;
- un **niveau** : *essentiel* pour tous, *renforcé* pour les périmètres à fort besoin ;
- des **cibles** (tous, prestataires, postes, automates, serveurs, réseau) ;
- la **preuve attendue** : ce qui montre qu'elle est appliquée (registre, journal, compte rendu) ;
- des **références** normatives et la possibilité de **dérogation**.

:::plus Conseils de rédaction

- **Une règle, une idée**, vérifiable. « Les sauvegardes sont chiffrées et testées » devient deux règles.
- Écrivez ce qui doit être **fait ou évité**, pas une intention.
- Une règle obligatoire ou interdite **sans preuve** est signalée : indiquez comment on la contrôle.
- Une règle qui ne doit jamais être contournée n'est **pas dérogable**.
- Entre parenthèses, le modèle signale ce qu'il faut préciser (délai, version, nom du registre).

:::

## 3. Portée, propriétaire, approbation

- **Portée** : tous les sites, ou des sites choisis ; une règle peut être restreinte à certains sites.
- **Propriétaire** : un rôle du groupe (par exemple le RSSI), jamais une personne nommée.
- **Document** : le bouton **Générer le document (Word)** produit la politique au modèle de l'entreprise (objet, portée, rôles, règles par nature, dérogations, revue, historique). Déposez-le dans l'espace, liez-le dans la carte « Document maîtrisé », puis **Approuver** : six contrôles à cocher, empreinte du fichier relevée.
- Une politique approuvée est **figée** : pour la modifier, ouvrez une **nouvelle version** (carte Historique). Le tableau des versions indique, pour chacune, les règles **ajoutées, modifiées et retirées**.

## 4. Reprendre les politiques existantes depuis Excel

Si vos politiques existent déjà (Word, PDF, tableur), inutile de tout ressaisir : **Cadre › Importer des politiques**.

1. **⬇ Télécharger le modèle Excel** : un classeur préformaté (mode d'emploi, feuille « Politiques », feuille « Règles », listes déroulantes).
2. Remplissez une ligne par politique (code de 3 à 4 caractères, titre, thème, propriétaire, version, statut, approbation, sites, lien du document) et une ligne par règle, rattachée à sa politique par le code. L'identifiant de la règle est facultatif.
3. **📂 Choisir le classeur** : un **rapport** contrôle chaque ligne avant toute écriture : code invalide ou en double, règle sans politique, nature, niveau, cibles ou contrôle inconnus, identifiants incohérents ou en double, dates illisibles, lien invalide. Vous décochez ce que vous ne voulez pas reprendre.
4. **Importer** : une politique **approuvée** dans le classeur est reprise comme approuvée (date, approbateur, version, lien du document, règles figées, historique « approbation reprise de l'existant ») si ces éléments sont renseignés ; sinon elle est reprise en **brouillon**. L'empreinte du document est à relever ensuite.

Une politique déjà approuvée dans la base n'est **jamais modifiée** par l'import ; une politique en brouillon est complétée (règles ajoutées ou mises à jour). Le bouton **⬇ Exporter les politiques actuelles** produit le même format, pour reprendre ou transmettre les politiques d'une base à l'autre.

## 5. Contrôle automatique d'une règle

Pour certaines règles, WerbExploitation sait **vérifier automatiquement** l'application sur les registres du site. Dans le tableau des règles, la colonne **Contrôle automatique** rattache la règle à l'un de ces contrôles : tests de restauration des sauvegardes à moins d'un an, MFA des accès depuis l'extérieur, date de fin des accès depuis l'extérieur, revue annuelle des comptes à privilège, matériels et logiciels hors support, certificats expirés. Une règle sans contrôle est évaluée par le site à la main (déclarative).

Les contrôles **Durcissement** (supports amovibles, réseau, comptes, accès distant, journaux, services, système, mises à jour, ou **politiques listées**) s'appuient sur les **rapports de conformité de WerbOTHarden** importés par le site. Pour ces règles, deux champs apparaissent sous le contrôle : la **liste des politiques WerbOTHarden** qui vérifient la règle (identifiants `WIN-USB-001`…, séparés par des virgules ; vide = toute la famille du contrôle ; la liste prime sur la famille) et la **couverture** : *complète* si la configuration de la machine suffit à satisfaire la règle, *partielle* si une preuve organisationnelle reste attendue (analyse d'un support avant usage, par exemple). Sans rapport récent, la règle n'est jamais « appliquée ».

### Règles de configuration des équipements réseau

Le modèle **« Configuration des équipements réseau » (CFG)** reprend, reformulées, des recommandations de deux publications de l'ANSSI : la note technique sur le **nettoyage d'une politique de filtrage réseau d'un pare-feu** (DAT-NT-32, 2016) et le guide de **configuration des commutateurs et pare-feux Hirschmann** (ANSSI-BP-033, 2022). Ses règles portent une **cible** :

- **Équipements réseau** : ce qui vaut pour tout pare-feu et tout commutateur (administration dédiée et filtrée, protocoles chiffrés, comptes nominatifs, journaux centralisés, sauvegardes chiffrées des configurations, firmware suivi) ;
- **Pare-feu** : refus par défaut, objets nommés, règles commentées et datées, nettoyage périodique, désactivation avant suppression, journalisation des refus ;
- **Commutateurs** : trunks limités aux VLAN utiles (**jamais tous les VLAN**), VLAN natif inutilisé, ports inutilisés désactivés, port security, protection STP, DHCP snooping et inspection ARP, 802.1X.

Les références `ANSSI-NT-32:Rn` et `ANSSI-BP-033:Rn` renvoient au numéro de recommandation du document d'origine. Adaptez les règles comme toute règle (niveau, dérogeabilité, preuve), puis faites approuver la politique. Une fois publiée, **WerbAssets** en fait la check-list des **fiches de revue** des pare-feu (équipements réseau + pare-feu) et des switch (équipements réseau + commutateurs).

## 6. Publier pour les sites

**Intégration WerbSMSI › Publier** : seules les règles **actives des politiques approuvées** sont publiées (`groupe:politiques`). Jamais de brouillon, de règle retirée, de commentaire ni de nom de personne. WerbPresta les reprend comme **consignes** des prestataires ; WerbExploitation les reçoit, permet au site d'indiquer où il en est et calcule les contrôles automatiques.

## 7. Suivre le déploiement sur les sites

Chaque site publie le **déploiement** de ses règles (`site:deploiementPolitiques`). Le menu **Cadre › Déploiement des politiques** présente :

- les **indicateurs** : règles à déployer, taux d'application, écarts, dérogations, règles non évaluées ou à réévaluer ;
- l'**application par site** et, pour chaque politique, la **matrice règles × sites** (appliquée, écart, dérogation, sans objet, non évaluée), avec le taux d'application de la politique pour chaque site ;
- les **dérogations** : motif, risque accepté, mesure compensatoire, fonction qui l'accorde et échéance, à arbitrer et à surveiller ; une dérogation dure un an au plus ;
- le bouton **+ Action** sur un écart : il l'ajoute au plan d'actions.

Quand une règle change de version, les sites qui l'avaient évaluée sont signalés **« à réévaluer »** (↻). Un site qui n'a rien publié est signalé au tableau de bord. La fiche de chaque politique reprend sa propre application par site.

:::expert Dans WerbGouvernance : données et publication

- Table `politiques` de la base : code, thème (domaine PSSI), titre, objet, propriétaire (rôle), statut (brouillon, validation, approuvée, obsolète), version, approbation, revue, portée, règles, **règles figées** à la dernière approbation (base du différentiel), versions, document maîtrisé.
- Objet `groupe:politiques` : une ligne par règle (`id`, `politique`, `code`, `titrePolitique`, `version`, `approuveLe`, `proprietaire`, `texte`, `nature`, `niveau`, `cibles`, `tousSites`, `sites`, `preuve`, `references`, `derogable`).
- Alertes : revue échue, politique non approuvée depuis plus de 90 jours, sans propriétaire, sans règle active, règles obligatoires ou interdites sans preuve, document non lié ou modifié.

:::
