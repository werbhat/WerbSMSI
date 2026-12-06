<!-- WerbReferentiels – Développé par @WerbHat -->
# Mettre en œuvre, auditer, certifier — conduire un projet ISO 27001 de bout en bout

**Fascicule 6 sur 6.** Après avoir compris la norme, les clauses, les risques et l'Annexe A, comment **conduire un projet** ? Ce fascicule propose une feuille de route, détaille la **déclaration d'applicabilité** en pratique, le **programme d'audit interne**, la **revue de direction**, le **parcours de certification**, un **cas pratique**, un questionnaire de révision, un glossaire et les sources.

:::debutant En termes simples

Un projet ISO 27001 se déroule en **dix étapes** : obtenir le mandat de la direction, fixer le périmètre, nommer les responsables, évaluer les risques, décider des mesures, les mettre en œuvre, former, auditer en interne, faire la revue de direction, puis (si on le souhaite) passer l'audit de certification. Comptez **plusieurs mois**, selon la taille et la maturité de l'organisation. Le plus dur n'est pas la technique : c'est de **faire vivre** le système.

:::

## Sommaire

1. Les principes de réussite
2. Une feuille de route
3. La déclaration d'applicabilité, colonne par colonne
4. Le programme d'audit interne
5. La revue de direction
6. L'intégration avec d'autres systèmes de management
7. La certification
8. Passer de l'édition 2013 à l'édition 2022
9. Cas pratique : l'usine de Lyon
10. Questionnaire de révision
11. Glossaire
12. Sources et limites

---

## 1. Les principes de réussite

Le guide d'implémentation de l'ISACA (2022) résume les facteurs de succès ainsi :

- **L'engagement visible de la direction** : mandat, ressources, exemple.
- **Des objectifs « SMART »** : spécifiques, mesurables, acceptés, réalistes, planifiés.
- **Un chef de projet** compétent et une **équipe** qualifiée et motivée.
- **Une approche adaptée** à l'organisation : ne pas copier un modèle, mais **traduire** la norme dans le contexte.
- **L'implication des métiers** : les risques sont portés par les propriétaires de processus, pas par l'informatique.
- **Le choix du bon niveau de détail** : assez pour piloter, pas plus.

Le même guide rappelle que ses recommandations vont **au-delà** du contenu normatif : tout n'est pas adapté à toutes les organisations.

---

## 2. Une feuille de route

| Étape | Livrables | Clauses |
|---|---|---|
| **1. Mandat** | Décision de la direction, budget, objectifs, chef de projet | 5.1 |
| **2. Contexte et périmètre** | Analyse du contexte, parties intéressées, **périmètre** | 4 |
| **3. Organisation** | Rôles, comité de sécurité, RSSI, propriétaires | 5.3 |
| **4. Politique** | **Politique de sécurité** signée et communiquée | 5.2 |
| **5. Risques** | Critères, appréciation, plan de traitement | 6.1 |
| **6. Mesures** | **Déclaration d'applicabilité**, mise en œuvre des mesures | 6.1.3, 8 |
| **7. Support** | Compétences, sensibilisation, communication, documents | 7 |
| **8. Fonctionnement et suivi** | Indicateurs, journaux, gestion des incidents et des changements | 8, 9.1 |
| **9. Contrôle** | **Audit interne**, **revue de direction**, actions correctives | 9.2, 9.3, 10 |
| **10. Certification** (facultative) | Audit de certification, puis surveillance | — |

### Exemple de calendrier sur douze mois

| Mois | Objectifs |
|---|---|
| 1 – 2 | Mandat, périmètre, rôles, politique, inventaire des actifs |
| 3 – 4 | Critères de risque, appréciation des risques, plan de traitement |
| 5 – 8 | Mise en œuvre des mesures prioritaires, procédures, sensibilisation |
| 9 | Indicateurs, tests (restauration, exercice d'incident) |
| 10 | **Audit interne** |
| 11 | **Revue de direction**, actions correctives |
| 12 | Audit de certification (étape 1 puis étape 2) |

*Ordres de grandeur, à adapter.*

---

## 3. La déclaration d'applicabilité, colonne par colonne

| Colonne | Contenu | Piège |
|---|---|---|
| Référence | A.5.1 à A.8.34 (les 93) | Oublier une mesure ; ajouter des mesures **propres** (la norme l'autorise) |
| Intitulé | Titre de la mesure | — |
| **Applicable** | Oui / Non | Tout « oui » par réflexe |
| **Justification** | **Pourquoi** : risque traité, exigence légale ou contractuelle, bonne pratique ; ou pourquoi **non** | Justification vide ou « fait » |
| **Mise en œuvre** | Fait, partiel, planifié | Statut optimiste non prouvé |
| **Preuve / référence** | Politique, procédure, enregistrement | Pas de lien vers la preuve |
| Risque(s) traité(s) | Identifiants des risques | Aucun lien avec le plan de traitement |

La DdA est **un point de contrôle majeur** : l'auditeur la parcourt, tire des mesures au hasard et demande les **preuves**. Voir les [pages sur l'Annexe A](5-Approfondi_4_Annexe_A_organisationnelles_et_personnes.md) pour les preuves typiques de chaque mesure.

---

## 4. Le programme d'audit interne

### Programme et activités

Le guide ISACA distingue :

- le **programme d'audit** (ensemble d'audits planifiés sur une période, avec **objectifs, étendue, ressources, méthodes, responsabilités, exigences de rapport**) ;
- les **activités d'audit** (chaque audit : préparation, réalisation, rapport, suivi).

Les lignes directrices de l'**ISO 19011** (audit des systèmes de management) et de l'**ISO/IEC 27007** (audit des SMSI) servent de référence.

### Bonnes pratiques

| Pratique | Raison |
|---|---|
| **Couvrir tout le périmètre** sur un cycle (par exemple trois ans), avec **plus de fréquence** sur ce qui est critique ou récent | La norme demande des audits à intervalles planifiés |
| **Des auditeurs indépendants** de l'activité auditée | Objectivité et impartialité (clause 9.2) |
| **Distinguer** contrôle **documentaire** et contrôle **opérationnel** | Une procédure écrite n'est pas une pratique appliquée |
| **Échantillonner** et demander des **preuves** | Éviter le déclaratif |
| **Rédiger des constats clairs** : exigence, constat, preuve, classement (non-conformité majeure ou mineure, observation) | Traçabilité et traitement |
| **Suivre** les actions jusqu'à leur **efficacité** | Clause 10.2 |

### Les constats

| Type | Définition simple |
|---|---|
| **Non-conformité majeure** | Une exigence n'est pas satisfaite de façon à compromettre le SMSI (par exemple aucune appréciation de risques) |
| **Non-conformité mineure** | Écart isolé ou limité |
| **Observation / point sensible** | Pas un écart, mais un risque d'écart |
| **Point fort** | Pratique remarquable |

---

## 5. La revue de direction

| Rubrique | Contenu typique |
|---|---|
| **Entrées** | État des actions précédentes ; changements d'enjeux internes et externes ; retours sur la performance (non-conformités, résultats de mesure, audits, atteinte des objectifs) ; retours des parties intéressées ; résultats de l'appréciation des risques et état du plan de traitement ; **opportunités d'amélioration** |
| **Sorties** | **Décisions** : ressources, priorités, changements du SMSI, actions ; **comptes rendus conservés** (information documentée obligatoire) |
| **Fréquence** | Au moins **annuelle** ; plus souvent selon le contexte |

La direction doit **décider**, pas seulement écouter. Un ordre du jour type : indicateurs (KPI, KRI, KCI), risques majeurs, incidents, audits, fournisseurs, projets, ressources, objectifs de l'année suivante.

---

## 6. L'intégration avec d'autres systèmes de management

La structure commune des normes de management (Annexe SL) permet de **mutualiser** : une seule politique intégrée, un seul programme d'audit, une seule revue de direction, une seule gestion documentaire. Le guide ISACA y consacre un chapitre (intégration et opérationnalisation des systèmes de management). Exemples de normes proches : ISO 9001 (qualité), ISO 22301 (continuité d'activité), ISO 31000 (gestion des risques), ISO/IEC 27701 (vie privée).

Dans WerbSMSI, l'intégration passe par **WerbGouvernance** (politique, rôles, documents, revues, plan d'actions), qui sert de socle commun aux référentiels NIS2, RGPD, IEC 62443 et ISO 27001, et par le [tableau de correspondances](../correspondances.md).

---

## 7. La certification

### Les acteurs

| Acteur | Rôle |
|---|---|
| **Organisation candidate** | Met en place le SMSI, choisit son périmètre |
| **Organisme de certification** | Audite et délivre le certificat ; il est **accrédité** (en France, par le COFRAC), selon les exigences de l'ISO/IEC 27006 |
| **Organisme d'accréditation** | Reconnaît la compétence de l'organisme de certification |

### Le parcours

| Phase | Contenu |
|---|---|
| **Choix** | Choisir un organisme accrédité pour le **périmètre** et le secteur ; clarifier ce qu'est la « direction » dans un groupe |
| **Audit de certification, étape 1** | Revue de la documentation et de la préparation : périmètre, politique, appréciation des risques, déclaration d'applicabilité |
| **Audit de certification, étape 2** | Audit sur site : **application réelle** du SMSI |
| **Décision** | Délivrance du certificat après traitement des non-conformités |
| **Surveillance** | **Audits annuels** de surveillance |
| **Renouvellement** | Audit complet au bout de **trois ans** |

### Ce que le certificat dit… et ne dit pas

- Il porte sur **un périmètre** et une **déclaration d'applicabilité** précis ; il faut lire le **domaine de certification**.
- Il atteste d'un **système de management** conforme, pas de l'absence d'incident.
- Pour s'en servir dans un achat : demander le **certificat** (périmètre, DdA en vigueur, dates), pas une simple mention.

### Les certifications des fournisseurs

Le guide ISACA signale que les fournisseurs répondent de plus en plus aux demandes de leurs clients par des certifications : **ISO/IEC 27001:2022**, **IT-Grundschutz** (méthode allemande), **ISO/IEC 27018** (données personnelles dans le nuage), le rapport **ISAE 3402** (organisation de services) ; **TISAX** dans l'automobile. Pour les fournisseurs critiques, demander un rapport complet : le **périmètre** de l'audit peut varier d'un rapport à l'autre. Le **droit d'audit** devrait figurer dans tous les contrats, même s'il est rarement accordé tel quel par les fournisseurs en nuage : on examine alors des alternatives (rapports d'audits externes, certificats avec leurs périmètres).

---

## 8. Passer de l'édition 2013 à l'édition 2022

| Étape | Action |
|---|---|
| 1. **Écart** | Comparer les mesures de la DdA 2013 à l'Annexe A 2022 (la table de correspondance est dans les pages sur l'Annexe A) |
| 2. **Nouvelles mesures** | Traiter les **11 nouvelles mesures** : renseignement sur les menaces, nuage, préparation des TIC à la continuité, surveillance physique, gestion de la configuration, suppression, masquage, prévention des fuites, surveillance, filtrage web, codage sécurisé |
| 3. **Clauses** | Prendre en compte la planification des modifications (6.3) et les précisions (8.1, 9.3, 10) |
| 4. **DdA et plan de traitement** | Mettre à jour, réapprouver |
| 5. **Audit** | Validation par l'organisme de certification |

Le rapport technique **ISO/IEC TR 27023** (cité dans le guide ISACA) donne la correspondance entre les éditions révisées de la 27001 et de la 27002.

---

## 9. Cas pratique : l'usine de Lyon

Cas **fictif**, repris des autres guides de WerbSMSI.

**Contexte.** Une entreprise de fabrication de pièces mécaniques de 400 personnes, deux sites, une production 24 h/24. Deux grands clients exigent une certification.

**Étape 1 — Mandat et périmètre.** La direction générale décide la certification. Périmètre : le système d'information de gestion et le système de production des deux sites, avec les fonctions support qui les soutiennent. Exclusion justifiée : l'activité de négoce, sans lien avec la production.

**Étape 2 — Organisation.** Un RSSI rattaché au directeur général (**pas** au directeur informatique), un comité de sécurité trimestriel, des **propriétaires de risques** dans les directions métier.

**Étape 3 — Risques.** Approche **par les événements** pour les enjeux stratégiques (arrêt de production, fuite de plans), approche **par les actifs** pour les systèmes critiques. Critères validés par la direction. Principaux risques : télémaintenance compromise (niveau 16), arrêt de ligne (15), fuite de plans (12).

**Étape 4 — Mesures.** Authentification multifacteur et cloisonnement des accès distants ; sauvegardes hors ligne et tests de restauration ; politique de classification ; clauses de sécurité chez les prestataires. **Déclaration d'applicabilité** : 81 mesures retenues, 12 écartées avec justification (développement logiciel absent, par exemple).

**Étape 5 — Support.** Plan de formation par profil, campagne annuelle de sensibilisation, plan de communication, gestion documentaire.

**Étape 6 — Contrôle.** Sept indicateurs (KPI, KRI, KCI) suivis chaque trimestre ; audit interne mené par un auditeur d'une autre direction ; première revue de direction avec trois décisions.

**Étape 7 — Certification.** Audit étape 1 puis étape 2, trois non-conformités mineures traitées, certificat délivré, premier audit de surveillance un an plus tard.

---

## 10. Questionnaire de révision

1. Citez les trois premières étapes d'un projet ISO 27001.
2. À quoi sert la déclaration d'applicabilité ?
3. Quelles sont les trois familles d'indicateurs et à quoi servent-elles ?
4. Qui peut être auditeur interne ?
5. Que doit produire une revue de direction ?
6. Décrivez le parcours de certification.
7. Pourquoi le périmètre figure-t-il sur le certificat ?
8. Quelles sont les mesures nouvelles de 2022 ?
9. Comment réagir à une non-conformité ?
10. Pourquoi intégrer l'ISO 27001 à d'autres normes de management ?

:::debutant Réponses

1. Le **mandat** de la direction, le **contexte et le périmètre**, l'**organisation** (rôles).
2. À **lister les mesures nécessaires**, dire si elles sont mises en œuvre et **justifier** l'inclusion ou l'exclusion de chaque mesure de l'Annexe A.
3. KPI (performance des processus), KRI (évolution du risque), KCI (efficacité des mesures).
4. Quelqu'un de **compétent et impartial**, indépendant de l'activité auditée.
5. Des **décisions** et des **comptes rendus conservés**.
6. Choix d'un organisme accrédité, audit étape 1 (documentation), étape 2 (application sur site), décision, audits de surveillance annuels, renouvellement tous les trois ans.
7. Parce que la certification atteste d'un **système de management sur un périmètre précis**, pas de toute l'entreprise par défaut.
8. A.5.7, A.5.23, A.5.30, A.7.4, A.8.9, A.8.10, A.8.11, A.8.12, A.8.16, A.8.23, A.8.28.
9. La **maîtriser et corriger**, traiter la **cause**, **vérifier l'efficacité**, conserver les enregistrements.
10. Pour **mutualiser** politique, audits, revue de direction et documentation grâce à la structure commune.

:::

---

## 11. Glossaire

| Terme | Définition |
|---|---|
| **Actif** | Ce qui a de la valeur pour l'organisation |
| **Annexe SL** | Structure commune des normes de management |
| **Appréciation des risques** | Identification, analyse et évaluation des risques |
| **Audit interne** | Audit réalisé par l'organisation sur son propre système |
| **Déclaration d'applicabilité (DdA, SoA)** | Liste justifiée des mesures nécessaires et des mesures de l'Annexe A retenues ou écartées |
| **KCI, KPI, KRI** | Indicateurs de contrôle, de performance, de risque |
| **Mesure (contrôle)** | Ce qui modifie un risque |
| **Non-conformité** | Exigence non satisfaite |
| **Partie intéressée** | Personne ou organisation concernée par le SMSI |
| **PDCA** | Planifier – Déployer – Contrôler – Améliorer |
| **Périmètre** | Limites du SMSI |
| **Plan de traitement** | Actions pour traiter les risques |
| **Propriétaire du risque** | Responsable de la gestion d'un risque |
| **RACI** | Responsable, Autorité (qui répond), Consulté, Informé |
| **Risque résiduel** | Risque restant après traitement |
| **RSSI** | Responsable de la sécurité des systèmes d'information |
| **SMSI** | Système de management de la sécurité de l'information |

---

## 12. Sources et limites

### Textes et guides consultés

- **ISO/IEC 27005:2022** (quatrième édition), *Préconisations pour la gestion des risques liés à la sécurité de l'information* — texte de la bibliothèque de l'auteur (licence mono-utilisateur) : reformulé, aucun passage reproduit.
- **Guide d'implémentation ISO/IEC 27001:2022** (ISACA Germany Chapter e.V., 2022, traduction automatique en anglais) — chapitres 3.1 à 3.14, 4, annexe 8.1 (correspondance Annexe A 2022 / 2013) : source des intitulés et correspondances.
- **Guide ISO/IEC 27000 et 27001** du référentiel WerbReferentiels.

### Limites

- Les textes de l'**ISO/IEC 27001:2022** et de l'**ISO/IEC 27002:2022** ne sont **pas** dans la bibliothèque consultée : les descriptions des clauses et des mesures sont des **reformulations** fondées sur le guide ISACA, l'ISO/IEC 27005 et la connaissance de l'auteur. Pour une décision de conformité, un audit ou une certification, utilisez les **textes officiels** de l'édition en vigueur.
- Les **délais de transition**, les **règles de certification** et l'**amendement de 2024** sont donnés à titre indicatif : à confirmer auprès de l'organisme de certification.
- Les exemples (matrices, registre, usine de Lyon, calendrier) sont **pédagogiques et fictifs**.

Retour au [fascicule 1](2-Approfondi_1_Les_enjeux.md) ou à la [carte ISO/IEC 27001](0-carte.md).
