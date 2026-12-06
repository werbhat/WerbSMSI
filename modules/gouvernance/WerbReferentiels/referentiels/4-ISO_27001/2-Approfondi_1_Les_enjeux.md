<!-- WerbReferentiels – Développé par @WerbHat -->
# Les enjeux de l'ISO 27001 — comprendre le système de management, la famille de normes et la version 2022

**Fascicule 1 sur 6** du guide approfondi sur l'ISO/IEC 27001. Il s'adresse à quelqu'un qui n'a jamais lu une norme de management : à la fin, il saura **ce que l'ISO 27001 demande, pourquoi, et comment elle s'articule avec les autres normes de la famille**. Ce guide complète le [guide général ISO/IEC 27000 et 27001](1-Guide_ISO_IEC_27000.md), qui donne le panorama ; ici on descend dans le détail, clause par clause et mesure par mesure.

:::debutant En termes simples

L'ISO 27001 ne dit **pas** quels pare-feu acheter. Elle dit comment **organiser** la sécurité de l'information comme on organise la qualité dans une usine : décider de ce qu'on protège, regarder ce qui peut mal tourner, choisir des mesures, **vérifier qu'elles marchent**, corriger, recommencer. Cette boucle s'appelle un **système de management de la sécurité de l'information (SMSI)**. Une organisation peut faire **certifier** son SMSI par un organisme indépendant.

:::

## Sommaire

1. Ce qu'est l'ISO/IEC 27001
2. Les mots à connaître
3. La famille des normes 27000
4. Pourquoi s'y intéresser
5. La structure commune des normes de management
6. Ce qui a changé entre 2013 et 2022
7. Les idées reçues
8. Pour vérifier que vous avez compris

---

## 1. Ce qu'est l'ISO/IEC 27001

**ISO/IEC 27001** est la norme internationale qui fixe les **exigences** d'un système de management de la sécurité de l'information. Son titre complet : *Sécurité de l'information, cybersécurité et protection de la vie privée — Systèmes de management de la sécurité de l'information — Exigences*. L'édition de référence est celle de **2022** (la précédente datait de 2013).

Trois caractéristiques la distinguent :

1. **C'est une norme d'exigences.** Elle énonce ce que le système de management **doit** contenir (le verbe « doit » est précis : c'est ce qu'un auditeur vérifie). Elle est **certifiable**.
2. **Elle porte sur le management, pas sur la technique.** Elle ne prescrit pas une technologie : elle demande que l'organisation **décide** des mesures à partir de ses risques, les **applique**, les **mesure** et les **améliore**.
3. **Elle est fondée sur les risques.** Rien n'est obligatoire a priori : c'est l'analyse de risques qui détermine les mesures nécessaires. Une **annexe** (l'Annexe A) sert de catalogue pour ne rien oublier.

Elle se compose de deux parties :

| Partie | Contenu | Statut |
|---|---|---|
| **Clauses 4 à 10** | Le système de management : contexte, leadership, planification, support, fonctionnement, évaluation, amélioration | **Obligatoires** : on ne peut en exclure aucune pour se déclarer conforme |
| **Annexe A** | 93 mesures de sécurité en quatre thèmes | Catalogue de référence ; chaque mesure est **retenue ou écartée avec justification** |

*Voir les fascicules [Les clauses 4 à 10](3-Approfondi_2_Les_clauses_4_a_10.md) et les deux pages sur l'Annexe A.*

### Les trois propriétés protégées

La sécurité de l'information vise à préserver trois propriétés :

| Propriété | Sens | Exemple de perte |
|---|---|---|
| **Confidentialité** | L'information n'est accessible qu'à ceux qui y ont droit | Fuite de données clients |
| **Intégrité** | L'information est exacte et n'a pas été altérée | Modification frauduleuse d'une recette ou d'un programme |
| **Disponibilité** | L'information est accessible quand on en a besoin | Rançongiciel qui paralyse la production |

La norme parle aussi parfois d'authenticité, de non-répudiation et de fiabilité (voir l'ISO/IEC 27000).

### La boucle d'amélioration

Le système de management suit un cycle de type « **planifier – déployer – contrôler – améliorer** » (PDCA) :

| Étape | Clauses | Ce qu'on fait |
|---|---|---|
| Planifier | 4, 5, 6 | Comprendre le contexte, engager la direction, évaluer les risques, fixer les objectifs |
| Déployer | 7, 8 | Donner les moyens, mettre en œuvre les mesures, traiter les risques |
| Contrôler | 9 | Mesurer, auditer en interne, faire la revue de direction |
| Améliorer | 10 | Corriger les écarts, améliorer en continu |

---

## 2. Les mots à connaître

| Terme | Définition simple |
|---|---|
| **SMSI** | Système de management de la sécurité de l'information : l'ensemble des politiques, processus, rôles et moyens qui gèrent la sécurité de l'information |
| **Partie intéressée** | Personne ou organisation concernée par la sécurité de l'organisation : clients, régulateurs, actionnaires, salariés, fournisseurs |
| **Périmètre** | Ce que couvre le SMSI : activités, sites, systèmes |
| **Actif** | Tout ce qui a de la valeur et doit être protégé (informations, logiciels, matériels, personnes, services) |
| **Menace** | Cause potentielle d'un incident |
| **Vulnérabilité** | Faiblesse qu'une menace peut exploiter |
| **Risque** | Effet de l'incertitude sur les objectifs : combinaison de la vraisemblance d'un événement et de ses conséquences |
| **Propriétaire du risque** | Personne qui a la responsabilité et l'autorité pour gérer un risque |
| **Mesure** (ou *contrôle*) | Ce qui modifie un risque : technique, organisationnelle, humaine ou physique |
| **Risque résiduel** | Ce qui reste après traitement |
| **Déclaration d'applicabilité (DdA)** | Document qui liste les mesures nécessaires, indique si elles sont mises en œuvre et justifie l'inclusion ou l'exclusion de chaque mesure de l'Annexe A |
| **Non-conformité** | Exigence non satisfaite |
| **Audit interne** | Vérification par l'organisation elle-même, de façon indépendante de l'activité auditée |
| **Revue de direction** | Réunion périodique où la direction évalue le SMSI et décide |
| **Direction (*top management*)** | Les personnes qui dirigent et contrôlent l'organisation **dans le périmètre du SMSI** |

---

## 3. La famille des normes 27000

L'ISO 27001 n'est pas seule. Elle fait partie d'une série numérotée 27000, élaborée par un comité de l'ISO et de l'IEC. Voici les principales normes, avec leur rôle.

| Norme | Rôle | Lien avec l'ISO 27001 |
|---|---|---|
| **ISO/IEC 27000** | Vocabulaire et vue d'ensemble | Les définitions de référence |
| **ISO/IEC 27001** | Exigences du SMSI | **La norme certifiable** |
| **ISO/IEC 27002** | Catalogue de **mesures** détaillées (93 dans l'édition 2022) | Détaille les mesures de l'Annexe A de la 27001 |
| **ISO/IEC 27003** | Guide de mise en œuvre d'un SMSI | Aide à conduire le projet |
| **ISO/IEC 27004** | Mesure, indicateurs, analyse et évaluation | Aide pour la clause 9.1 |
| **ISO/IEC 27005** | Gestion des **risques** liés à la sécurité de l'information (édition 2022) | Aide pour les clauses 6.1 et 8 — voir [Gérer les risques](4-Approfondi_3_Gerer_les_risques_27005.md) |
| **ISO/IEC 27006** | Exigences pour les **organismes de certification** | Règle l'audit de certification |
| **ISO/IEC 27007** | Lignes directrices pour l'**audit** des SMSI | Aide pour les audits internes et de certification |
| **ISO/IEC 27014** | Gouvernance de la sécurité de l'information | Lien avec le leadership (clause 5) |
| **ISO/IEC 27017 / 27018** | Sécurité du **nuage** ; protection des données personnelles dans le nuage public | Complètent les mesures pour le nuage |
| **ISO/IEC 27019** | Sécurité de l'information pour le **secteur de l'énergie** (systèmes de contrôle) | Rapproche l'ISO 27001 de l'industrie |
| **ISO/IEC 27035** | Gestion des **incidents** | Aide pour les mesures A.5.24 à A.5.28 |
| **ISO/IEC 27036** | Relations avec les **fournisseurs** | Aide pour A.5.19 à A.5.22 |
| **ISO/IEC TR 27023** | Correspondances entre les éditions révisées de la 27001 et de la 27002 | Utile pour la transition 2013 → 2022 |
| **ISO/IEC 27701** | Extension pour la protection de la vie privée (gestion des informations de vie privée) | S'ajoute à la 27001 |

> **Retenir.** Pour être certifié, **seules les exigences de la ISO/IEC 27001** comptent. Les autres normes sont des **guides**.

---

## 4. Pourquoi s'y intéresser

- **Maîtriser ses risques** de façon méthodique plutôt qu'au coup par coup.
- **Rassurer** les clients, les partenaires et les régulateurs : une certification est une preuve indépendante. Le guide d'implémentation de l'ISACA note que les fournisseurs répondent de plus en plus aux demandes des clients par des certifications de ce type.
- **Répondre à des exigences réglementaires** : l'ANSSI, dans le référentiel ReCyF pour NIS 2, admet qu'un **SMSI certifié ISO/IEC 27001:2022** puisse être invoqué pour démontrer le respect de l'objectif de gouvernance (voir [ReCyF](../1-NIS2/2-ReCyF_referentiel_cyber_France.md)).
- **Structurer** : rôles, politiques, preuves, amélioration continue.
- **Se préparer** à d'autres démarches : les exigences de l'IEC 62443-2-1 de 2024 supposent qu'un système de management de la sécurité existe ou peut exister (voir le [guide IEC 62443](../5-IEC_62443/6-Approfondi_2_Programme_de_securite_et_prestataires.md)).

:::plus Certification et conformité : ce n'est pas la même chose

On peut **appliquer** l'ISO 27001 sans la faire certifier (« conformité » déclarée par l'organisation). La **certification** est l'attestation d'un organisme **accrédité** : audit initial en deux étapes, puis **audits de surveillance annuels** et renouvellement au bout de **trois ans** (règles de l'ISO/IEC 27006). L'attestation porte sur **un périmètre précis**, pas sur toute l'entreprise par défaut. Voir [Mettre en œuvre, auditer, certifier](7-Approfondi_6_Mettre_en_oeuvre_auditer_certifier.md).

:::

---

## 5. La structure commune des normes de management

Les clauses 4 à 10 ont **la même ossature** que celles d'autres normes de management (qualité ISO 9001, environnement ISO 14001, continuité ISO 22301). Cette ossature commune, issue de l'**Annexe SL** des directives ISO, permet d'**intégrer** plusieurs systèmes de management dans une même organisation : une seule politique, un seul programme d'audit, une seule revue de direction, avec des chapitres spécifiques par sujet. Le guide ISACA consacre un chapitre à cette intégration.

| Clause | Titre | Idée |
|---|---|---|
| 4 | Contexte de l'organisation | Comprendre l'organisation, ses parties intéressées, définir le périmètre |
| 5 | Leadership | Engagement de la direction, politique, rôles |
| 6 | Planification | Risques et opportunités, objectifs, planification des modifications |
| 7 | Support | Ressources, compétences, sensibilisation, communication, informations documentées |
| 8 | Fonctionnement | Planification opérationnelle, appréciation et traitement des risques |
| 9 | Évaluation des performances | Surveillance, audit interne, revue de direction |
| 10 | Amélioration | Amélioration continue, non-conformités, actions correctives |

---

## 6. Ce qui a changé entre 2013 et 2022

### Dans l'Annexe A

| Aspect | 2013 | 2022 |
|---|---|---|
| Nombre de mesures | 114 | **93** |
| Organisation | 14 domaines (A.5 à A.18) | **4 thèmes** : organisationnelles (A.5, 37), personnes (A.6, 8), physiques (A.7, 14), technologiques (A.8, 34) |
| Mesures nouvelles | — | **11** (A.5.7, A.5.23, A.5.30, A.7.4, A.8.9, A.8.10, A.8.11, A.8.12, A.8.16, A.8.23, A.8.28) |
| Fusions | — | Plusieurs mesures 2013 sont regroupées (par exemple l'ancien groupe sur les supports est regroupé en A.7.10) |

Les 11 mesures nouvelles correspondent à des pratiques devenues courantes : **renseignement sur les menaces**, **nuage**, **continuité des systèmes d'information**, **surveillance physique**, **gestion de la configuration**, **suppression**, **masquage**, **prévention des fuites**, **surveillance**, **filtrage web**, **codage sécurisé**.

### Dans les clauses (changements de formulation)

- La clause **6.3 « Planification des modifications »** est nouvelle : tout changement du SMSI doit être planifié.
- Le chapitre 10 est **réordonné** : l'amélioration continue vient avant les non-conformités.
- Plusieurs exigences sont précisées (critères des processus en 8.1, entrées de la revue de direction, besoins des parties intéressées).
- La relation entre l'Annexe A et la déclaration d'applicabilité est reformulée : on **détermine** d'abord les mesures nécessaires, on les **compare** ensuite à l'Annexe A.

> Un amendement de **2024** (« action sur le changement climatique ») ajoute à la clause 4 la prise en compte des enjeux climatiques ; vérifier son application dans l'édition en vigueur avant un audit.

### La transition

Les certificats délivrés selon l'édition 2013 ont dû être **migrés** vers l'édition 2022 dans un délai de transition de **trois ans** après la publication (date limite fin octobre 2025 selon les règles d'accréditation). Une organisation encore sur l'édition 2013 doit donc faire valider sa mise à jour auprès de son organisme de certification.

---

## 7. Les idées reçues

**« L'ISO 27001, c'est un projet informatique. »** Non : c'est un projet de **management**. La direction, les ressources humaines, les achats, la production sont concernés. L'informatique ne fait qu'une partie.

**« Il faut appliquer les 93 mesures. »** Non : on applique celles que **les risques justifient**, et on **justifie** les exclusions.

**« La certification garantit la sécurité. »** Non : elle garantit qu'un **système de management** existe, fonctionne et s'améliore, sur un **périmètre** donné. Elle n'est pas une assurance contre les incidents.

**« Un consultant peut faire le travail à notre place. »** Il peut **aider**, mais la direction doit s'engager, les risques doivent être évalués par ceux qui connaissent les activités, et les **propriétaires de risques** doivent décider.

**« Beaucoup de documents, donc bonne sécurité. »** Non : la norme exige des documents **utiles** (voir la liste des informations documentées obligatoires), pas une bureaucratie. L'important est que les règles soient **appliquées** et **vérifiées**.

**« C'est fait une fois pour toutes. »** Non : c'est un **cycle**. Les risques, le contexte et les menaces évoluent ; le SMSI aussi.

---

## 8. Pour vérifier que vous avez compris

1. Que signifie « certifiable » pour l'ISO 27001 ?
2. Quelle différence entre l'ISO 27001 et l'ISO 27002 ?
3. Que contiennent les clauses 4 à 10, et peut-on en écarter une ?
4. Combien de mesures compte l'Annexe A de 2022 ? En combien de thèmes ?
5. Quelles sont les trois propriétés protégées ?
6. Qu'est-ce que la déclaration d'applicabilité ?
7. Quelle norme de la famille traite de la gestion des risques ?
8. Quelle est la durée d'un certificat et comment est-il suivi ?

:::debutant Réponses

1. Un organisme accrédité peut en **auditer** les exigences et délivrer une attestation.
2. La **27001** fixe les **exigences** du système de management ; la **27002** est un **catalogue de mesures** détaillées (et un guide de mise en œuvre).
3. Le système de management (contexte, leadership, planification, support, fonctionnement, évaluation, amélioration). **Aucune** clause ne peut être écartée pour se déclarer conforme.
4. **93**, en **4 thèmes**.
5. Confidentialité, intégrité, disponibilité.
6. Le document qui liste les mesures **nécessaires**, leur état de mise en œuvre, et **justifie** l'inclusion ou l'exclusion de chaque mesure de l'Annexe A.
7. L'**ISO/IEC 27005** (édition 2022).
8. **Trois ans**, avec des **audits de surveillance annuels**.

:::

---

## Pour continuer

[Les clauses 4 à 10, une par une](3-Approfondi_2_Les_clauses_4_a_10.md).

*Sources : ISO/IEC 27001:2022 et ISO/IEC 27002:2022 (connaissance de l'auteur, aucun passage reproduit) ; guide d'implémentation ISO/IEC 27001:2022, ISACA Germany Chapter, 2022 (annexe 8.1, chapitres 3 et 4) ; ISO/IEC 27005:2022 (clauses 5 et 10) ; guide ISO/IEC 27000 du référentiel. Les points marqués « à vérifier » dépendent de l'édition en vigueur au moment de l'audit.*
