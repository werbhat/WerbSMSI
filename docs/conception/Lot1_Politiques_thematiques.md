<!-- WerbSMSI – Développé par @WerbHat -->
# Lot 1 — Politiques thématiques dans WerbGouvernance (groupe)

**Statut** : conception à valider, aucun code écrit. **Module** : WerbGouvernance 1.26.0 → 1.27.0 (une seule version pour tout le lot). **Suite** : lot 2 (WerbPresta), lot 3 (WerbExploitation, déclinaison et dérogations par site), lot 4 (tableau de déploiement).

## 1. Pourquoi

WerbGouvernance sait produire **une** politique (la PSSI) et un catalogue de procédures. Il lui manque la couche intermédiaire que les sites appliquent vraiment : des **politiques thématiques** (sauvegarde, accès et comptes, prestataires et télémaintenance, supports amovibles, correctifs, cryptographie, télétravail…), chacune avec son cycle de vie, son périmètre et surtout des **règles précises, structurées et publiables**. Aujourd'hui une règle est une phrase dans un document : aucun module ne peut la lire, la citer ni la contrôler.

**Cas d'usage qui guide le lot** : la direction écrit « Interdit d'utiliser le poste du prestataire pour configurer un automate » une seule fois, dans la politique « Prestataires et télémaintenance », version 1.2 approuvée. Les sites la reçoivent ; au lot 2, WerbPresta la reprend telle quelle dans la consigne du prestataire, avec sa référence et sa version.

## 2. Périmètre du lot 1

| Dans le lot 1 | Hors lot 1 (lots suivants) |
|---|---|
| Registre des politiques thématiques (groupe) | Lecture par WerbPresta (lot 2) |
| Règles structurées à identifiant stable | Contrôles automatiques et déclinaison par site (lot 3) |
| Création depuis le catalogue PSSI, depuis un modèle de thème ou vierge | Dérogations tracées par site (lot 3) |
| Document maîtrisé par politique (mécanisme existant) | Tableau de déploiement par site (lot 4) |
| Cycle de vie : brouillon, validation, approbation, nouvelle version, revue | |
| Document Word de la politique (modèle de l'entreprise) | |
| Publication `groupe:politiques` (charte, schéma, démonstration) | |
| Alertes, tableau de bord, Excel, journal, guide, tests | |

## 3. Principes de conception

1. **On réutilise, on n'invente pas** : le mécanisme de document maîtrisé (approbation par contrôles, empreinte SHA-256, historique) est celui de la politique et des procédures ; le catalogue PSSI (16 domaines, règles à deux niveaux « essentiel » et « renforcé », références normatives, preuves attendues) alimente les règles ; la publication suit le patron de `groupe:mesuresSocle`.
2. **La règle est l'unité** : un identifiant stable, une nature, une portée, une preuve. Un identifiant n'est jamais réutilisé ; une règle supprimée est **retirée** (elle reste visible, marquée).
3. **Copie découplée du catalogue PSSI** : créer une politique depuis le catalogue **copie** les règles ; elles évoluent ensuite seules. Un témoin d'origine (`origine = GOV-1`) permet de voir l'écart avec la PSSI sans lien vivant fragile.
4. **Seul l'approuvé sort** : jamais de brouillon dans la publication.
5. **Facultatif** : WerbGouvernance fonctionne sans politiques thématiques ; rien d'obligatoire dans les modules lecteurs.

## 4. Modèle de données

Nouvelle table `politiques` (liste d'objets dans la base) ; pas de nouveau fichier.

```
politique {
  id            "POL-001"                      identifiant de ligne
  code          "SAU"                          3 à 4 lettres, sert à numéroter les règles (POL-SAU-01…)
  theme         domaine PSSI (GOV, ACC, FOU, CON…) ou "Autre"
  titre         "Politique de sauvegarde et de reprise"
  objet         texte court : ce que la politique encadre et pourquoi
  proprietaire  rôle de la gouvernance (liste des rôles du groupe)
  statut        brouillon | validation | approuvee | obsolete
  version       "1.2"        dateApprobation  approbateur  prochaineRevue
  portee        { sites: "tous" | ["LYON","NANTES"], description }   (lot 1 : niveau site seulement)
  regles        [ regle ]
  doc           document maîtrisé (lien, empreinte, approbation, historique)   ← mécanisme existant (dDoc)
  historique    [ { version, date, par, ajoutees, modifiees, retirees } ]
  commentaire   interne, jamais publié
}
regle {
  id        "POL-SAU-03"                       stable, jamais réutilisé
  texte     la règle, une idée par règle
  nature    interdit | obligatoire | recommande | information
  niveau    essentiel | renforce               graduation des moyens (comme le catalogue PSSI)
  portee    "" (toute la portée de la politique) | liste de sites (restriction)
  cibles    tous | prestataires | postes | automates | serveurs | réseau   (lot 1 : indicatif, texte contrôlé)
  preuve    ce qui prouve l'application (procédure, registre, journal…)
  refs      références normatives au format du socle (ISO27001:A.8.13, NIS2:21.2.c…)
  derogable booléen (lot 3 : une dérogation est possible ou non)
  origine   id du principe PSSI d'origine, vide si écrite à la main
  statut    active | retiree        versionRetrait (version où elle est retirée)
}
```

Normalisation : chaînes bornées comme le reste du module, natures et niveaux contrôlés, identifiants de règle dédupliqués ; `politiques` absent d'une ancienne base = liste vide (aucune migration).

## 5. Écrans

Menu **🏛️ Cadre › Politiques thématiques** (entre « Politique et périmètre » et « Rôles »).

### 5.1 Liste

```
Politiques thématiques                                   [➕ Nouvelle ▾]  [📄 Excel]
  Code  Titre                              Thème  Version  Statut      Règles  Revue
  SAU   Sauvegarde et reprise              CON    1.2      ● Approuvée  14      12/2027
  FOU   Prestataires et télémaintenance    FOU    1.0      ○ Validation  9      —
  USB   Supports amovibles                 SYS    0.3      ○ Brouillon   6      —
```
« Nouvelle » : **depuis le catalogue PSSI** (choix du domaine, niveau, règles à retenir) · **depuis un modèle de thème** (12 thèmes prêts) · **vierge**.

### 5.2 Fiche (cartes dans cet ordre)
1. **Identité et cycle de vie** : titre, code, thème, objet, propriétaire (rôle), version, approbation, prochaine revue ; boutons « Passer en validation », « Approuver », « Nouvelle version ».
2. **Portée** : sites concernés (tous ou liste, d'après `groupe:sites`), précisions.
3. **Règles** : tableau éditable (ID, texte, nature, niveau, cibles, preuve, références, dérogable) ; filtres par nature et niveau ; ajout, retrait (jamais suppression d'une règle d'une version approuvée) ; « ➕ depuis le catalogue PSSI » (propose les règles du domaine non encore reprises) ; « ➕ règle type » (modèles).
4. **Document de la politique** : fiche « document maîtrisé » existante (fichier référencé : espace, https ou chemin réseau ; contrôles avant approbation ; empreinte ; vérification), avec le bouton **« 📄 Générer le document (Word) »**.
5. **Historique** : versions, ce qui a changé règle par règle, publications.
6. **Publication** : état (publiée en version x, ou « modifications non publiées »), aperçu de ce qui sera publié.

### 5.3 Cycle de vie
`brouillon → validation → approuvée` ; toute modification de règle d'une politique approuvée oblige à **ouvrir une nouvelle version** (le texte approuvé n'est pas modifiable sur place). À l'approbation : contrôles cochés (périmètre défini, règles sans doublon, preuve renseignée pour les obligatoires, propriétaire désigné), date et approbateur, empreinte du document. La nouvelle version calcule le **différentiel** (règles ajoutées, modifiées, retirées) et l'inscrit à l'historique et au journal.

## 6. Génération depuis le catalogue PSSI

Domaines PSSI → thèmes proposés : CON (sauvegarde), ACC et ADM (accès, comptes, administration), FOU (prestataires), SYS (postes et serveurs, supports), NET (cloisonnement), OT (systèmes industriels), PHY, LOG, INC, CRY, RH, GOV. Pour un domaine choisi :
- règles = celles du catalogue au niveau choisi (« essentiel » seul, ou « essentiel » + « renforcé ») ;
- nature déduite du verbe de la règle (devoir, interdire, recommander), modifiable à la revue ;
- références et preuve attendue reprises du catalogue ;
- `origine` = id du principe ; si l'assistant PSSI a retenu ou écarté des principes, la proposition en tient compte (case « suivre les choix de la PSSI »).

Les **modèles de thème** (12) ajoutent des règles opérationnelles que le catalogue PSSI ne détaille pas, dont celles du cas d'usage : poste du prestataire interdit sur automate, logiciel et version imposés par le client, registre d'intervention obligatoire, annonce des interventions à distance, supports amovibles analysés, sortie de données.

## 7. Document Word de la politique

Même moteur que le document PSSI (modèle Word de l'entreprise, PDF et Word) ; plan type : 1. Objet et références · 2. Portée · 3. Rôles et responsabilités (propriétaire, rôles du groupe) · 4. Règles (par nature : interdictions, obligations, recommandations ; chaque règle avec son identifiant, son niveau et sa preuve) · 5. Dérogations (renvoi à la PSSI) · 6. Contrôle et revue · 7. Historique des versions. Le document généré peut être déposé comme fichier de la fiche (document maîtrisé).

## 8. Publication `groupe:politiques`

Un élément **par règle active d'une politique approuvée** (liste plate : simple à lire et à filtrer pour les modules) :

```json
{ "id": "POL-FOU-04", "politique": "POL-002", "code": "FOU", "titrePolitique": "Prestataires et télémaintenance",
  "version": "1.0", "approuveLe": "2026-12-10", "texte": "Il est interdit d'utiliser le poste du prestataire pour configurer ou programmer un automate.",
  "nature": "interdit", "niveau": "essentiel", "cibles": "prestataires", "sites": "tous",
  "preuve": "Registre d'intervention signé", "refs": ["IEC62443-2-4:SP.03.01"], "derogable": false,
  "source": "werbgouvernance", "majLe": "2026-12-10" }
```
- Jamais publiés : brouillons, politiques en validation, règles retirées, commentaires, historique, noms de personnes (le propriétaire est publié par son **rôle**).
- À faire : `OBJETS["groupe"]` du script de la charte, schéma `publication_groupe.schema.json`, ligne du tableau de la charte (producteur WerbGouvernance, lecteurs prévus : WerbPresta lot 2, WerbExploitation lot 3), `module.json › echanges.publie`.
- Bouton « Publier » dans Intégration WerbSMSI, avec les autres objets du groupe et confirmation du nombre de règles.

## 9. Intégrations internes

- **Alertes** : politique approuvée sans propriétaire, revue échue, brouillon vieux de plus de 90 jours, règle obligatoire sans preuve, règle sans nature, modifications non publiées.
- **Tableau de bord** : indicateurs « politiques approuvées / total », « règles publiées », « revues à venir ».
- **Plan d'actions** : action « Revoir la politique X » proposée à l'échéance de revue.
- **Journal, versions et empreinte** : comme les autres tables (toute modification journalisée).
- **Excel** : feuilles « Politiques » et « Règles » (export et import par clé : id de règle).
- **Lien avec « Lancer la gouvernance »** : une réponse du questionnaire pourra proposer les thèmes à créer (hors lot 1, noté).

## 10. Démonstration

Trois politiques dans l'espace de démonstration (groupe) : **Sauvegarde et reprise** (approuvée, 8 règles), **Prestataires et télémaintenance** (approuvée, 9 règles dont les consignes de PR-002 et PR-003), **Supports amovibles** (brouillon). Publication `groupe:politiques` dans `publications/werbgouvernance.json` ; contrôle `werb_charte espace` à 0 erreur.

## 11. Découpage de réalisation (une seule version 1.27.0)

| Étape | Contenu |
|---|---|
| 1.a | Modèle, normalisation, menu, liste, fiche, règles, cycle de vie et versions |
| 1.b | Création depuis le catalogue PSSI et depuis les 12 modèles de thème |
| 1.c | Document maîtrisé de la politique et génération Word / PDF |
| 1.d | Publication : charte, schéma, manifeste, démonstration |
| 1.e | Alertes, tableau de bord, Excel, guide « Rédiger et déployer les politiques thématiques » (niveaux Découverte / Pratique / Expert), README, CHANGELOG |
| 1.f | Tests (voir § 12), audit, publication complète dans WerbSMSI (portail, recueil, CHANGELOG, tests du portail) |

## 12. Tests prévus (`tests/test_politiques.py`)

Création vierge, depuis le PSSI et depuis un modèle ; identifiants de règle stables et sans doublon ; règle retirée conservée ; approbation bloquée tant que les contrôles manquent ; modification d'une politique approuvée impossible sans nouvelle version ; différentiel de version exact ; document maîtrisé (lien, empreinte) ; Word généré (plan, règles par nature, modèle de l'entreprise) ; publication limitée aux politiques approuvées et aux règles actives, conforme au schéma ; Excel (export puis import sans modification) ; alertes ; base ancienne sans `politiques` ; aucune erreur JavaScript ; rien dans le stockage du navigateur. Non-régression : tests existants de WerbGouvernance, de la charte (`espace`, `audit`) et du portail.

## 13. Décisions à valider avant de coder

| N° | Question | Ma recommandation |
|---|---|---|
| D1 | Granularité de la portée en lot 1 | Sites seulement (tous ou liste) ; les cibles (postes, automates, prestataires) sont des étiquettes indicatives, exploitées au lot 3 |
| D2 | Lien avec le catalogue PSSI | Copie découplée avec témoin d'origine, pas de lien vivant |
| D3 | Format des identifiants de règle | `POL-<CODE>-<NN>` avec code de politique de 3 à 4 lettres, jamais réutilisé |
| D4 | Un document par politique ou un seul pour toutes | Un par politique (versions et approbations indépendantes) |
| D5 | Modification d'une règle d'une politique approuvée | Nouvelle version obligatoire, texte approuvé figé |
| D6 | Nombre de modèles de thème | 12 au départ, extensibles ; vous validez la liste des thèmes |
| D7 | Qui approuve | L'approbateur de la fiche (rôle du groupe) ; double approbation hors lot 1 |

## 14. Risques

- **Volume de contenu** : 12 modèles de thème et leurs règles sont de la rédaction ; je les propose sobres et relisables (pas de texte réglementaire recopié), à valider par le RSSI.
- **Dérive entre PSSI et politiques** : traitée par le témoin d'origine et une alerte « règle écartée de la PSSI », sans lien vivant.
- **Complexité d'usage** : rester en dessous de dix champs visibles par règle et proposer les modèles avant la saisie libre.
- **Compatibilité** : ancienne base sans `politiques` supportée ; aucun changement du format des autres objets publiés.
