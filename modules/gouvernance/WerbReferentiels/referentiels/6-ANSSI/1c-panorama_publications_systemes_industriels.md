<!-- WerbReferentiels – Développé par @WerbHat -->
# Panorama des guides ANSSI — systèmes industriels

L'ANSSI publie **plusieurs guides** sur la cybersécurité des systèmes industriels, de dates et de portées différentes. Cette page les range, dit **lequel lire pour quoi**, signale ceux qui sont **remplacés**, et renvoie vers les pages de ce référentiel qui les présentent.

:::debutant En termes simples

Il y a un **tronc commun** à lire en premier (la méthode de classification, puis le guide de mesures détaillées), puis des guides **spécialisés** : détecter les attaques, intégrer des objets connectés, encadrer les prestataires, former les équipes. Les anciens guides de 2012 à 2016 restent utiles pour comprendre l'origine des idées, mais **ce sont les versions 2.0 de 2025 qui font référence**.

:::

## Le panorama

| Publication | Référence et date | Rôle | Statut | Page |
|---|---|---|---|---|
| **La cybersécurité des systèmes industriels — Méthode de classification** | ANSSI-PA-107, v2.0, 10/03/2025 (version anglaise PA-107-EN, 04/12/2025) | **Quatre classes** de cybersécurité, d'après la gravité | **Référence actuelle** | [Classification](2-systemes_industriels.md) |
| **La cybersécurité des systèmes industriels — Mesures détaillées** | ANSSI-PA-108, v2.0, 27/11/2025 (en français seulement) | **Recommandations par classe**, avec équivalences IEC 62443 | **Référence actuelle** | [Faiblesses](3-faiblesses_installations_industrielles.md), [organisationnelles](4-mesures_organisationnelles.md), [techniques](5-mesures_techniques.md), [liste de contrôle](6-checklist_par_classe.md), [correspondance IEC 62443](7-correspondance_ANSSI_IEC62443.md) |
| **Doctrine de détection pour les systèmes industriels** | ANSSI-PA-084, v1.0, 03/12/2020 | Où et comment **détecter** une attaque | En vigueur, citée par les guides de 2025 | [Détection](7b-detection_systemes_industriels.md) |
| **Approche SSI pour l'Internet des objets industriels** | ANSSI-PG-109, v1.0, 30/05/2025 | Sécuriser l'**IIoT** et les consignes intelligentes | **Récent** | [IIoT](7c-iiot_approche_ssi.md) |
| **Exigences pour les prestataires d'intégration et de maintenance** | v1.0, 10/03/2016 | Clauses à exiger des **prestataires** | Ancien (basé sur la classe 2 de la v1) ; complété par les R16 à R35 de la v2.0 | [Prestataires](7d-prestataires_integration_maintenance.md) |
| **Guide pour une formation sur la cybersécurité des systèmes industriels** | v1.0, 01/02/2015, 36 pages | Contenu et exigences d'une **formation** pour automaticiens et informaticiens | Ancien, mais encore utile pour construire un parcours de sensibilisation | Voir ci-dessous |
| **Recommandations de sécurité pour l'architecture d'un système de journalisation** | ANSSI-PA-012, v2.0, 28/01/2022 | **Journaliser** (IT et OT) | En vigueur | [Journalisation](9-journalisation.md) |
| **Cartographie du système d'information** | Guide en 5 étapes, 2018 | Cartographier (recoupe R4 à R6) | En vigueur | [Sources](sources.md) |
| **Maîtriser la SSI pour les systèmes industriels** et son **Cas pratique** (tunnel routier) | 2012 | Premiers guides généraux | **Historique**, remplacés par les guides de classification et de mesures | — |

*Les deux guides de 2014 (classification en trois classes et mesures détaillées) sont remplacés par les versions 2.0 de 2025.*

## Quel guide lire selon votre besoin

| Vous voulez… | Lisez |
|---|---|
| Savoir **quelles mesures** appliquer à votre installation | Classification, puis mesures détaillées par classe |
| Faire un **premier diagnostic** pour un novice | Faiblesses courantes, puis la liste de contrôle C1 |
| **Surveiller** votre atelier | Doctrine de détection, puis journalisation |
| Brancher des **capteurs connectés** ou envoyer des données dans le nuage | IIoT |
| Rédiger un **cahier des charges** pour un intégrateur ou un mainteneur | Prestataires ; R16 à R35 ; IEC 62443-2-4 |
| **Former** vos équipes | Guide de formation ; guides IEC 62443 du référentiel |
| Relier ANSSI et **IEC 62443** | Correspondance (annexe A du guide de mesures) ; guide IEC 62443 |

## Le guide pour une formation (2015)

Il définit les **exigences pour un organisme** qui voudrait délivrer une formation à la cybersécurité des systèmes industriels :

- **Objectifs** : comprendre les enjeux et les particularités du domaine, savoir identifier les points faibles et appliquer une méthodologie de renforcement des systèmes existants, comprendre les points clés de la conception.
- **Public** : personnes en charge de la conception, du développement, de l'intégration, de l'exploitation ou de la maintenance, ainsi que les auditeurs ; deux profils, **automaticien** et **informaticien**, avec un vocabulaire commun pour travailler ensemble ; ce n'est pas une formation d'expert.
- **Durée** : au minimum **2,5 jours**.
- **Contenu** : quatre modules (deux modules de **mise à niveau**, un pour chaque profil, un module **principal** obligatoire, un module **complémentaire** optionnel) ; évaluation des stagiaires au début et à la fin, évaluation de la formation.

Dans WerbSMSI, WerbAcademie et WerbCyberArcade peuvent s'en inspirer pour un parcours de sensibilisation.

## Comment les citer

- Citer la **référence ANSSI** (PA-107, PA-108…), la **version** et la **date** : les guides évoluent (la classification est passée de trois à quatre classes en 2025).
- Ces guides sont publiés sur MesServicesCyber ([messervices.cyber.gouv.fr](https://messervices.cyber.gouv.fr)) ; les plus récents sous **Licence ouverte v2**. Pour les anciens documents (2015 et 2016) et la doctrine de détection, la licence n'est pas relevée dans les textes consultés : les pages de ce référentiel s'y limitent à des synthèses.

Retour à la [carte ANSSI](0-carte.md).
