<!-- WerbReferentiels – Développé par @WerbHat -->
# ReCyF — le Référentiel Cyber France pour NIS 2

Le **ReCyF** (*Référentiel de cybersécurité France*) est le document par lequel l'ANSSI traduit les exigences de la directive NIS 2 en **objectifs de sécurité** précis et en **moyens de les atteindre**. Il est consulté ici dans sa **version 2.5 du 17 mars 2026**, publiée par l'ANSSI sur MesServicesCyber. C'est un **document de travail** ; l'ANSSI le rattache au référentiel mentionné à l'article 14 du **projet de loi relatif à la résilience des infrastructures critiques et au renforcement de la cybersécurité**.

> **À vérifier avant tout usage officiel.** À la date de la version 2.5, le texte de loi et le décret d'application étaient en préparation et le référentiel n'avait pas de portée contraignante. Reportez-vous au site de l'ANSSI pour connaître la version en vigueur et l'état de la transposition.

:::debutant En termes simples

NIS 2 dit **ce que l'on attend** d'une entité (gérer les risques, réagir aux incidents, maîtriser ses fournisseurs…), sans dire comment. Le ReCyF **précise** : *voici 20 résultats à atteindre* (les objectifs) et, pour chacun, *voici des actions que l'ANSSI juge acceptables* (les moyens). Si vous appliquez ces moyens, vous pouvez vous en prévaloir lors d'un contrôle.

:::

## Sommaire

1. Comment le référentiel est construit
2. Les vingt objectifs de sécurité
3. Entités importantes et entités essentielles
4. Les quatre piliers
5. Qualifications et certifications
6. Comment s'en servir dans WerbSMSI

## 1. Comment le référentiel est construit

| Notion | Question | Caractère |
|---|---|---|
| **Objectif de sécurité** | *Quoi ?* | **Obligatoire** : c'est l'obligation fixée par le décret d'application ; il s'applique par défaut aux entités importantes (EI), aux entités essentielles (EE) et aux opérateurs d'importance vitale sur leurs systèmes autres que les SIIV |
| **Moyen acceptable de conformité** | *Comment ?* | **Non obligatoire** (sauf cas particuliers prévus par le projet de loi) : une mesure proposée par l'ANSSI, qui permet à l'entité qui l'applique de **se prévaloir** de sa mise en œuvre pour démontrer l'atteinte de l'objectif |

Le référentiel contient **20 objectifs** et **152 moyens acceptables de conformité**. Pour chaque moyen, un repère indique s'il est attendu d'une **entité importante** (EI), d'une **entité essentielle** (EE) ou des deux. Chaque moyen porte un identifiant composé du numéro de l'objectif, d'une lettre de rubrique éventuelle, d'un numéro d'ordre et du repère de catégorie d'entités (EI/EE ou EE). Parmi eux, **76** concernent les deux catégories d'entités et **76** les seules entités essentielles. Des annexes donnent les justifications (risques associés à chaque objectif) et les correspondances avec les dispositions de NIS 2, à titre pédagogique.

## 2. Les vingt objectifs de sécurité

| N° | Objectif | Moyens | Entités |
|---|---|---|---|
| 1 | Recensement des systèmes d'information | 3 | EI et EE |
| 2 | Mise en œuvre d'un cadre de gouvernance de la sécurité numérique | 11 | EI et EE |
| 3 | Maîtrise de l'écosystème | 4 | EI et EE |
| 4 | Intégration de la sécurité numérique dans la gestion des ressources humaines | 5 | EI et EE |
| 5 | Maîtrise des systèmes d'information | 10 | EI et EE |
| 6 | Maîtrise des accès physiques aux locaux | 4 | EI et EE |
| 7 | Sécurisation de l'architecture des systèmes d'information | 13 | EI et EE |
| 8 | Sécurisation des accès distants aux systèmes d'information | 5 | EI et EE |
| 9 | Protection des systèmes d'information contre les codes malveillants | 7 | EI et EE |
| 10 | Gestion des identités et des accès des utilisateurs | 17 | EI et EE |
| 11 | Maîtrise de l'administration des systèmes d'information | 14 | EI et EE |
| 12 | Identification et réaction aux incidents de sécurité | 7 | EI et EE |
| 13 | Continuité et reprise d'activité | 7 | EI et EE |
| 14 | Réaction aux crises d'origine cyber | 10 | EI et EE |
| 15 | Exercices, tests et entraînements | 4 | EI et EE |
| 16 | Mise en œuvre d'une approche par les risques | 4 | **EE seulement** |
| 17 | Audit de la sécurité des systèmes d'information | 5 | **EE seulement** |
| 18 | Sécurisation de la configuration des ressources | 4 | **EE seulement** |
| 19 | Administration des systèmes d'information depuis des ressources dédiées | 12 | **EE seulement** |
| 20 | Supervision de la sécurité des systèmes d'information | 6 | **EE seulement** |

Les nombres de moyens par objectif sont ceux relevés dans la version 2.5 (total : 152). Les objectifs **1 à 15** s'appliquent aux entités importantes **et** essentielles ; les objectifs **16 à 20** ne s'appliquent qu'aux entités essentielles, en application du principe de proportionnalité.

### Ce que disent quelques objectifs

- **Objectif 1.** L'entité tient à jour la **liste de ses activités et services** et des systèmes d'information qui les supportent, et peut justifier, sur la base d'une analyse de risques, qu'un système n'est exposé à aucun des trois risques (dégradation ou interruption des activités, divulgation d'informations sensibles, altération d'informations nécessaires). La liste est **revue chaque année** et lors de tout changement notable.
- **Objectif 2.** Un **cadre de gouvernance** placé sous la responsabilité du **dirigeant exécutif** : organisation, rôles et responsabilités, processus de gestion de la conformité, politique de sécurité (avec au minimum le chiffrement, le contrôle d'accès physique et logique, la revue de l'application des mesures), analyse des écarts et **plan d'action** suivi dans la durée. La certification ISO/IEC 27001:2022 d'un SMSI peut être invoquée pour démontrer cet objectif sur son périmètre.
- **Objectif 8.** Les accès distants passent par un canal **chiffré** (VPN TLS ou IPsec, protocoles chiffrés) et une **authentification** conforme à l'objectif 10 ; pour les entités essentielles, l'authentification est **multifacteur** et les postes utilisés hors des locaux ont des disques chiffrés.
- **Objectif 16 à 20.** Pour les entités essentielles seulement : approche par les risques, **audit**, **configuration sécurisée**, **administration depuis des ressources dédiées** et **supervision** de la sécurité.

## 3. Entités importantes et entités essentielles

| | Entités importantes (EI) | Entités essentielles (EE) |
|---|---|---|
| Objectifs applicables | **15** (1 à 15) | **20** (1 à 20) |
| Moyens acceptables attendus | **76** | **152** |
| Exemple d'écart | Authentification multifacteur pour les accès distants non exigée | Exigée (l'un des moyens de l'objectif 8) |

Si votre organisation relève de NIS 2, le premier travail est de **déterminer sa catégorie**. Le module WerbNIS2 de WerbSMSI et la page [Les obligations NIS 2](1-obligations.md) y aident ; le service **MonEspaceNIS2** de l'ANSSI permet de vérifier l'assujettissement et de se déclarer.

## 4. Les quatre piliers

Le référentiel regroupe les objectifs en quatre piliers, une présentation utile pour l'organisation du travail :

| Pilier | Objectifs |
|---|---|
| **Gouvernance** | 1 recensement ; 2 cadre de gouvernance ; 3 écosystème ; 4 ressources humaines ; 5 maîtrise des SI ; 16 approche par les risques ; 17 audit |
| **Protection** | 6 accès physiques ; 7 architecture ; 8 accès distants ; 9 codes malveillants ; 10 identités et accès ; 11 administration ; 18 configuration ; 19 administration depuis des ressources dédiées |
| **Défense** | 12 incidents ; 20 supervision |
| **Résilience** | 13 continuité et reprise ; 14 crises ; 15 exercices |

## 5. Qualifications et certifications

Le référentiel précise comment une entité peut, lors d'un contrôle de l'ANSSI, **s'appuyer sur une prestation qualifiée** (audit, détection, réponse aux incidents, informatique en nuage…) ou sur une **certification** à une norme internationale ou européenne pour démontrer qu'elle respecte tout ou partie d'un objectif. L'exemple le plus net : un **SMSI certifié ISO/IEC 27001:2022** peut être invoqué pour l'objectif 2 sur les systèmes qu'il couvre.

## 6. Comment s'en servir dans WerbSMSI

| Besoin | Où le suivre |
|---|---|
| Mesurer son écart au référentiel | **WerbNIS2** (évaluation) ; **WerbGouvernance** pour le plan d'action de l'objectif 2 |
| Recensement des systèmes (objectif 1) | **WerbMap**, **WerbCartoSI**, **WerbAssets** |
| Analyse de risques (objectif 16) | **WerbEBIOS** |
| Identités, architecture, administration (objectifs 7, 10, 11, 19) | **WerbExploitation** (comptes, accès, sauvegardes, supports) ; fiches [ReCyF en pratique](3-ReCyF_en_pratique.md) |
| Incidents, continuité, crises (objectifs 12 à 15) | **WerbPCR** |
| Fournisseurs (objectif 3) | **WerbPresta** |
| Supervision (objectif 20) | Journalisation : [guide ANSSI sur la journalisation](../6-ANSSI/9-journalisation.md) |

Voir aussi : le [tableau de correspondances](../correspondances.md) et la [carte ANSSI](../6-ANSSI/0-carte.md).

*Source : ANSSI, **ReCyF : Référentiel de cybersécurité France**, version 2.5 du 17/03/2026, document de travail (messervices.cyber.gouv.fr). Synthèse et reformulation de l'auteur ; la licence de réutilisation du document n'est pas précisée dans le PDF : cette page ne reprend ni le texte des moyens ni leurs numéros d'ordre, hors quelques exemples cités.*
