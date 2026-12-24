<!-- WerbNIS2 – Développé par @WerbHat -->
# Conduire un audit NIS2 — méthode et cotation

Ce guide accompagne l'audit de conformité NIS2 d'une entité ou d'un site avec WerbNIS2 : préparation, cotation des moyens acceptables de conformité du **référentiel NIS2**, plan d'actions et rapport (formats Complet et Direction).

:::debutant En une phrase

Un audit NIS2 se fait en cinq temps : **préparer**, **coter** chaque moyen de conformité, **lire la couverture**, **traiter les écarts**, **restituer**.

:::

## 1. Préparer

- **Statut de l'entité** : entité essentielle (EE) ou entité importante (EI). Il fixe le périmètre. Le référentiel NIS2 précise, pour chacun de ses 152 moyens acceptables, s'il est **attendu d'une EI** et **attendu d'une EE** : chaque mesure porte les étiquettes **EI ✓ / ✗** et **EE ✓ / ✗**.
  - Une **entité importante** est évaluée sur les **76** mesures attendues d'une EI ; les 76 autres, réservées aux entités essentielles (dont tous les moyens des objectifs 16 à 20), sont **hors périmètre** et exclues de la couverture.
  - Une **entité essentielle** est évaluée sur les **152** mesures.
  - Tant que le statut est « à déterminer », toutes les mesures restent proposées.
  - Le filtre **Applicabilité** de la grille montre les mesures applicables à l'entité, celles attendues d'une EI, celles réservées aux EE, ou celles hors périmètre.
- **Statut juridique et niveau d'exigence** (page **Entité**) : le statut juridique dit ce qu'est l'entité ; le **niveau retenu** fixe les mesures évaluées.
  - Entité **essentielle** ou **importante** : le niveau est le statut (EE ou EI).
  - Entité **non assujettie** : démarche volontaire, au niveau **EI par défaut** (EE au choix).
  - Statut **à déterminer** : niveau EE, **provisoire**, signalé au tableau de bord.
  - Dans un espace WerbSMSI, la base du **groupe** publie son statut (`groupe:nis2` : raison sociale, statut, annexe, secteur, date) et une base de **site** en **hérite**. Un site ne garde son propre statut que s'il s'agit d'une **autre entité juridique** (raison sociale différente), avec une justification ; l'écart avec le groupe est signalé.
- **Périmètre** : lister les activités et services de l'entité, leur responsable et les systèmes d'information qui les supportent. Les systèmes non exclus sont les **systèmes d'information réglementés (SIR)** ; une exclusion se justifie.
- **Point de contact** : la personne qui conseille le dirigeant exécutif est le point de contact privilégié de l'ANSSI (mesure 2.A.2-EE).
- **Documents à réunir** : PSSI et politiques associées, organisation et RACI, cartographies (SI, écosystème, flux), contrats des prestataires, procédures (MCO/MCS, incidents, crise, sauvegarde), analyses de risques, rapports d'audit antérieurs, preuves de tests et d'exercices.

## 2. Coter

| Cote | Signification | Compte dans la couverture |
|---|---|---|
| OK | Conforme : mesure en place, documentée, preuve consultée | Oui |
| PL + | Partiellement conforme, orientation conforme : la démarche engagée permet d'atteindre l'objectif | Oui |
| PL − | Partiellement conforme, orientation non conforme : la démarche actuelle ne permet pas d'atteindre l'objectif | Non |
| NC | Non conforme : aucune disposition constatée | Non |
| N/A | Non applicable, avec justification | Exclu du calcul |

Pour chaque mesure :

1. Lire l'exigence en entier : les exemples entre parenthèses illustrent, ils ne s'imposent pas.
2. Chercher la preuve (document, page, configuration, entretien) et la citer dans **Preuves, sources**.
3. Justifier la cote dans **Commentaire** : ce qui est conforme, ce qui manque, l'orientation.
4. Pour une alternative (« lorsque des raisons techniques ou opérationnelles ne permettent pas… »), vérifier les mesures de réduction du risque et leur traçabilité.

> Une cote sans preuve ni justification ne tient pas en audit. Préférer PL − à PL + quand l'orientation n'est pas démontrée.

:::plus Lire la couverture

## 3. Lire la couverture

La couverture d'une rubrique est la part des mesures applicables cotées OK ou PL +. Elle se lit avec le nombre de mesures évaluées : une couverture élevée sur peu de mesures évaluées n'est pas un résultat.

Les 28 rubriques (2.A Rôles et responsabilités, 5.B Maintien en condition opérationnelle et de sécurité…) déclinent les **20 objectifs de sécurité** : la page **Les 20 objectifs** agrège la couverture par objectif, rappelle l'objectif (son atteinte est obligatoire), son pilier (gouvernance, protection, défense, résilience), les articles de la directive et la justification, et permet de résumer l'état actuel et ce qu'il reste à faire. Les moyens acceptables ne sont pas obligatoires : ils permettent de démontrer l'atteinte de l'objectif ; une autre mesure peut convenir si elle atteint le même objectif.


:::

## 4. Traiter les écarts

- Chaque écart (PL +, PL −, NC) reçoit une action au **plan d'actions**, avec un responsable et une échéance raisonnable (2.C.2-EI/EE).
- Le bouton « Créer les actions des écarts » prépare une action par écart qui n'en a pas encore.
- Les actions en retard apparaissent au tableau de bord.

## 5. Restituer

Avant de restituer, complétez dans **Entité et site** les cartes de la campagne : **Périmètre audité et méthode** (lieux et sites visités, systèmes et activités audités, méthode, personnes rencontrées par fonction, documents examinés, limites et réserves) et **Visa du rapport** (rédigé, relu, approuvé, avec les dates). Ces champs sont propres à chaque campagne.

Le **rapport d'audit** existe en deux formats :
- **Complet** : page de garde, synthèse et légende de la cotation, entité et assujettissement, gouvernance et contacts, périmètre réglementé et périmètre audité côte à côte, objet, méthode et limites de l'audit, les 20 objectifs, couverture par rubrique (colorée : rouge sous 50 %, orange de 50 à 80 %, vert au-delà), évolution depuis la campagne précédente, constats triés par gravité (chacun avec son action, ou « sans action » en rouge), plan d'actions (échéances dépassées en rouge), preuves reçues des autres modules, visa et annexes (méthode, glossaire, grille complète en option) ;
- **Direction** : page de garde, synthèse, entité, les 20 objectifs, écarts prioritaires (les NC, puis les mesures réservées aux entités essentielles à orientation non conforme) et visa, en quelques pages.

À l'impression, les couleurs sont gardées sans réglage, la **classification** est répétée en tête de chaque page et le pied porte la ligne de confidentialité, la signature du module et « Page n / N ». Imprimez, ou enregistrez en PDF avec « Microsoft Print to PDF ».

**📄 Word** produit le même rapport (format affiché) en document Word : titres en styles (sommaire possible), vrais tableaux, mêmes couleurs. Avec le **modèle de l'entreprise** (Intégration WerbSMSI › Modèle de l'entreprise : modèle commun de l'espace ou fichier), le document prend son en-tête, son logo, son pied et ses marges ; les balises (titre, référence, version, date, classification, organisation, site, campagne, dirigeant, auditeurs) sont remplies.

**Confidentialité** : la **classification** se choisit dans la même liste que le dossier d'audit du portail (Diffusion restreinte, Confidentiel, Usage interne). La **mention de confidentialité** (encadré de la page de garde) et la **ligne de confidentialité** (pied de chaque page) ont un texte par défaut qui rappelle le secret des affaires ; vous pouvez les adapter pour la campagne, puis revenir au texte par défaut (↺). Faites relire la mention par le service juridique si le rapport sort de l'entreprise.

## 6. Reconduire l'audit l'année suivante

- **Campagnes d'audit** (menu Audit) : une campagne par année. Une base existante devient la campagne de son année d'évaluation.
- **Reprendre la campagne N pour N+1** recopie cotations, commentaires, preuves et actions ouvertes ; chaque mesure reprise est marquée **à revoir**. Le filtre « À revoir » les liste ; « ✓ Confirmer la cotation » valide une cotation inchangée, une nouvelle cotation efface la marque. La nouvelle campagne garde la mention de son origine.
- Les campagnes passées restent consultables et peuvent être rouvertes. Le **tableau de bord** montre une vignette par campagne (couverture, écarts, évolution) et la page des campagnes compare N-1 et N par rubrique.
- **Versions** : chaque enregistrement crée une version numérotée, avec un commentaire facultatif ; la page **Journal** liste les versions, puis le journal des modifications.

:::expert Repères

## 7. Échanger un audit et comparer deux campagnes

- **Exporter un audit** (menu Audit › Campagnes d'audit, sur la ligne de la campagne) :
  - **⇩ Excel** : la grille de l'audit (ID de la mesure, rubrique, mesure, attendus EI / EE, cotation, commentaire, preuves) et un mode d'emploi. C'est le fichier à confier à un **auditeur externe** : il remplit les colonnes Cotation (OK, PL+, PL-, NC, NA), Commentaire et Preuves, sans toucher à la colonne ID.
  - **⇩ JSON** : l'audit au format WerbNIS2, pour passer des éléments d'audit d'une base de groupe à une base de site (ou l'inverse).
- **📥 Importer un audit (Excel ou JSON)** : une grille Excel remplie (toute feuille qui a une colonne « ID » ou « Mesure » et une colonne « Cotation »), un audit JSON ou une base WerbNIS2. Les lignes dont la mesure ou la cotation n'est pas reconnue sont **ignorées et listées**. Trois choix :
  - **Nouvelle campagne** (par défaut) : par exemple « Audit externe 2026 », à côté de votre propre campagne ;
  - **Compléter la campagne ouverte** : seulement les mesures que vous n'avez pas encore cotées ;
  - **Remplacer** les cotations de la campagne ouverte par celles du fichier.
  Chaque mesure importée garde son **origine** (fichier et date), visible dans la grille. Les actions du plan ne sont pas importées.
- **Comparer deux campagnes** : en bas de la page Campagnes d'audit, choisissez « De » et « à » (par exemple votre auto-évaluation et l'audit externe, ou 2025 et 2026). Vous obtenez la couverture par rubrique, puis mesure par mesure les **progrès**, les **régressions**, les mesures **nouvellement cotées** ou **plus cotées**, avec un filtre et 🖨 Imprimer.

## Repères

- La grille reprend le **référentiel NIS2 du 17/03/2026** (document de travail) : 20 objectifs de sécurité, 152 moyens acceptables de conformité avec leurs identifiants officiels (1.1-EI/EE, 5.B.1-EE…) et leurs colonnes « Attendu d'une EI / d'une EE ». Deux mesures du document ont un identifiant qui ne concorde pas avec ces colonnes (12.6-EI/EE, non attendue d'une EI ; 14.5-EE, attendue d'une EI) : la colonne fait foi, le module le signale (⚠). Les textes de référence sont la directive (UE) 2022/2555 et sa transposition nationale.
- **Bases créées avant WerbNIS2 1.12.0** (grille 2025, 152 points en 28 thématiques) : à l'ouverture, chaque cotation est reportée sur la mesure NIS2 correspondante (146 points sur 152). Les cotations sans correspondance restent visibles dans **Administration › Reprise de la grille 2025**, à reporter à la main ; enregistrer la base conserve la reprise.
- Le module de lecture **WerbReferentiels** présente la directive (champ d'application, articles 20, 21 et 23) et ses correspondances avec ISO/IEC 27001, le NIST CSF 2.0 et IEC 62443.


:::
