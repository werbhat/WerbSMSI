<!-- WerbReferentiels – Développé par @WerbHat -->
# Mesures organisationnelles — systèmes industriels (ANSSI)

Synthèse de la partie « **Mesures organisationnelles de sécurité** » du guide *La cybersécurité des systèmes industriels — Mesures détaillées* (ANSSI-PA-108, version 2.0, 27 novembre 2025). Les recommandations sont repérées par une **classe d'entrée** : **C1** s'applique à tous les systèmes (classes 1 à 4), **C2** à partir de la classe 2, **C3** à partir de la classe 3, **C4** en classe 4 seulement. La classe d'un système se détermine avec la [méthode de classification](2-systemes_industriels.md).

:::debutant En termes simples

Avant les pare-feu et les mots de passe, il y a **l'organisation** : savoir qui est responsable, connaître son installation, encadrer ceux qui interviennent, préparer la sécurité dès l'achat, protéger physiquement les équipements et savoir réagir. Les mesures de cette page coûtent peu de technique et beaucoup de discipline.

:::

> **Lecture des variantes.** Une recommandation peut exister en plusieurs versions : **R** (niveau de l'état de l'art), **R−** (alternative de niveau moindre, quand la recommandation de référence n'est pas applicable) et **R+** (renforcement pour les entités matures). Dans les tableaux, elles sont signalées par le suffixe − ou +. Certaines recommandations reprennent des exigences de l'IEC 62443 : voir la [page de correspondance](7-correspondance_ANSSI_IEC62443.md).

> **Applicabilité.** Les mesures ont été pensées pour des systèmes **récemment installés**. Sur un système existant, il faut évaluer leurs impacts avant de les appliquer. Celles qu'on ne peut pas appliquer font l'objet d'une **procédure de gestion des exceptions**, consignées dans un registre des risques revu périodiquement.

## Sommaire

- 1. Connaître le système industriel
- 2. Maîtriser les intervenants
- 3. Intégrer la cybersécurité dans le cycle de vie
- 4. Sécurité physique et contrôle d'accès aux locaux
- 5. Anticiper et réagir en cas d'incident

## 1. Connaître le système industriel

On ne protège que ce que l'on connaît. Cette partie demande de **fixer les responsabilités** (qui décide, qui répond), de **cartographier** le système et son écosystème, de **conduire une analyse de risque**, de **sauvegarder** ce qui permet de reconstruire (données et configurations) et de **maîtriser la documentation** (qui peut contenir des éléments très sensibles : schémas, mots de passe, adresses).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R1** | C1 | Mettre en place un cadre de gouvernance |
| **R2** | C1 | Identifier les rôles et responsabilités |
| **R3** | C2 | Revoir périodiquement les limites de responsabilité |
| **R4** | C1 | Etablir et maintenir à jour une cartographie de l’écosystème |
| **R5** | C1 | Établir une cartographie du système |
| **R6** | C2 | Maintenir à jour une cartographie |
| **R7** | C2 | Réaliser une analyse de risque |
| **R8** | C1 | Sauvegarder les données |
| **R9** | C1 | Sauvegarder les configurations |
| **R10** | C1 | Tester le processus de restauration des sauvegardes |
| **R11** | C1 | Mettre hors de portée d’un attaquant les données sauvegardées |
| **R12** | C2 | Définir le niveau de sensibilité de la documentation |
| **R13** | C2 | Adapter le stockage et la diffusion des documents |
| **R14** | C3 | Revoir la documentation à intervalles réguliers |
| **R15** | C1 | Mettre en œuvre un processus de gestion des compétences |

> Trois points reviennent partout : la **cartographie** (R4 à R6), qui doit rester à jour et ne pas dépendre du système qu'elle décrit ; les **sauvegardes testées** et mises hors de portée d'un attaquant (R8 à R11) ; la **gestion des compétences** (R15).

## 2. Maîtriser les intervenants

Les intervenants (exploitants, mainteneurs, intégrateurs, fournisseurs) ont souvent des accès étendus. Le guide demande des **procédures de gestion** : qui intervient, avec quels comptes et quels outils, avec quelle formation ; une **revue régulière** des comptes ; un **encadrement** lorsqu'un intervenant apporte son propre matériel ; une **procédure d'intervention** intégrée à l'amélioration continue.

| Réf. | Classe | Recommandation |
|---|---|---|
| **R16** | C2 | Mettre en place des procédures de gestion des intervenants |
| **R17** | C2 | Effectuer une revue régulière des intervenants et de leurs comptes |
| **R18** | C2 | Sensibiliser les intervenants à la cybersécurité |
| **R19** | C3 | Habiliter et former les intervenants à la cybersécurité |
| **R20** | C3 | Former obligatoirement les intervenants avant toute intervention sur le système indutriel |
| **R21** | C3 | Choisir des prestataires labellisés |
| **R22** | C3 | Dispenser des séances de formation de cybersécurité en plus des formations de sûreté |
| **R23** | C2 | Définir une procédure de gestion des interventions |
| **R24** | C2 | Intégrer le processus d’intervention dans la démarche d’amélioration continue |
| **R25** | C2 | Mettre en place une procédure d’encadrement lorsqu’un intervenant utilise ses propres outils |
| **R26** | C3 | Recenser l’ensemble des matériels et logiciels utilisés pour les interventions |

> À partir de la classe 3, la formation à la cybersécurité devient **obligatoire avant toute intervention** (R20) et le choix de prestataires **labellisés** est recommandé (R21).

## 3. Intégrer la cybersécurité dans le cycle de vie

La sécurité se prépare dès le **cahier des charges** (point de contact, documents à fournir, plan d'assurance sécurité, tests), se conçoit avec la **sélection des équipements** selon leurs caractéristiques de cybersécurité, se vérifie par des **audits** (triennaux dès la classe 2, annuels par un prestataire qualifié en classe 4), se contrôle à la **mise en exploitation** (état des lieux, homologation à partir de la classe 3), puis se maintient par la **gestion des modifications**, la **veille** et la **gestion de l'obsolescence**.

| Réf. | Classe | Recommandation |
|---|---|---|
| **R27** | C1 | Intégrer au cahier des charges les exigences de cybersécurité identifiées lors de la phase de spécification |
| **R28** | C1 | Exiger la définition d’un point de contact pour la cybersécurité |
| **R29** | C1 | Intégrer dans le cahier des charges la liste des documents à fournir |
| **R30** | C2 | Exiger du prestataire un plan d’assurance sécurité |
| **R31** | C2 | Faire figurer des tests de cybersécurité dans le cahier des charges |
| **R32** | C3 | Prévoir une révision de l’analyse de risque pour chaque étape du projet |
| **R33** | C3 | S’assurer de l’utilisation d’un environnement de développement sécurisé |
| **R34** | C3 | Préciser une liste des équipements matériels et logiciels exigeant un Visa de sécurité |
| **R35** | C3 | Exiger la visibilité du processus de contrôle qualité |
| **R36** | C1 | Intégrer les mesures correspondant à la classe de cybersécurité |
| **R37** | C1 | Prendre en compte la sécurité physique |
| **R38** | C1 | Intégrer uniquement des outils nécessaires à la conduite et la gestion de l’installation |
| **R39** | C2 | Exiger du prestataire des procédures et des moyens techniques pour le maintien en condition de sécurité |
| **R40** | C1 | Limiter au maximum les interfaces et la complexité du système |
| **R41** | C1 | Sélectionner les équipements selon leurs caractéristiques de cybersécurité |
| **R42** | C1 | Définir des rôles pour les intervenants |
| **R43** | C2 | Conduire des audits triennaux |
| **R44** | C2 | Poursuivre les audits par un plan d’actions |
| **R45** | C3 | Concevoir un programme d’audit |
| **R46** | C4 | Confier les audits à un prestataire qualifié |
| **R47** | C4 | Effectuer les audits au moins une fois par an |
| **R48** | C2 | Établir un état des lieux avant la mise en exploitation |
| **R49** | C3 | Faire homologuer les systèmes industriels par l’entité responsable |
| **R50** | C1 | Tracer les mises à jour et les modifications apportées aux systèmes |
| **R51** | C3 | Vérifier que seules les modifications nécessaires ont été appliquées |
| **R52** | C3 | Évaluer les modifications dans un environnement de test |
| **R53** | C3 | Faire valider les impacts des modifications par l’entité responsable |
| **R54** | C4 | Mettre en place un processus de vérification des versions de programme en cours d’excution |
| **R55** | C2 | Se tenir informé des vulnérabilités critiques et des correctifs associés |
| **R56** | C2 | Mettre en place un processus de veille sur l'évolution des techniques d'attaque et de défense |
| **R57** | C3 | Contractualiser la diffusion des bulletins de vulnérabilités |
| **R58** | C1 | Intégrer des clauses relatives à la gestion de l’obsolescence |
| **R59** | C2 | Mettre en œuvre un plan de gestion de l’obsolescence |

> Les équipements industriels restent en service **vingt ans ou plus** : prévoir des clauses d'obsolescence (R58) et un plan de gestion de l'obsolescence (R59) est un levier important.

## 4. Sécurité physique et contrôle d'accès aux locaux

Un automate branché dans un couloir accessible est un équipement sans protection. Le guide demande une **politique de contrôle d'accès physique**, des **locaux fermés** pour les serveurs, des **armoires à accès contrôlé**, la **réduction des prises réseau** accessibles, l'obturation de celles de maintenance non utilisées, la protection des **câbles** et, en classes supérieures, la **détection d'intrusion** et la **vidéoprotection**.

| Réf. | Classe | Recommandation |
|---|---|---|
| **R60** | C1 | Définir une politique de contrôle d’accès physique |
| **R61** | C1 | S’assurer que les accès aux locaux sont journalisés et auditables |
| **R62** | C2 | S’assurer de la robustesse des mécanismes de contrôle d’accès |
| **R63** | C2 | Réserver aux seules personnes autorisées l’accès aux équipements |
| **R64** | C3 | Mettre en œuvre un système de détection d’intrusion pour les zones sensibles |
| **R65** | C3 | Placer les accès sous vidéoprotection ou vidéosurveillance |
| **R66** | C1 | Installer les serveurs dans des locaux fermés |
| **R67** | C1 | Réduire le nombre de prises d’accès au réseau dans les endroits ouverts au public |
| **R68** | C2 | Installer les équipements dans des armoires avec accès contrôlés |
| **R69** | C2 | Réduire le nombre de prises d’accès au réseau dans les zones sans surveillance |
| **R70** | C2 | Protéger l’intégrité physique des câbles |
| **R71** | C2 | Obturer les prises réseau dédiées à la maintenance lorsqu’elles ne sont pas utilisées |
| **R72** | C3 | Déployer un dispositif de détection d’ouverture avec remontée d’alarme |

> La sécurité physique alimente la sécurité logique : une prise réseau accessible court-circuite le pare-feu.

## 5. Anticiper et réagir en cas d'incident

Un incident cyber sur un site industriel doit être **inclus dans les plans de reprise et de continuité d'activité**, avec des **modes dégradés** (R77, R78), un **ordre de reconstruction** défini avec la direction (R76), une **gestion de crise** (procédure, escalade, analyse post-incident, exercices).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R73** | C1 | Mettre en place un plan de sauvegarde et de restauration |
| **R74** | C1 | Inclure les incidents de cybersécurité dans les PRA et PCA |
| **R75** | C2 | Tester régulièrement les PRA et PCA |
| **R76** | C1 | Définir un ordre de reconstruction des sites industriels avec la direction |
| **R77** | C1 | S’assurer que les mesures de cybersécurité ne portent pas atteinte au bon fonctionnment des modes dégradés |
| **R78** | C2 | Intégrer un mode d’urgence dans les procédures |
| **R79** | C1 | Mettre en place une procédure de gestion de crise |
| **R80** | C1 | Inclure une procédure d’escalade |
| **R81** | C1 | Définir une phase d’analyse post incident |
| **R82** | C2 | Réaliser des exercices de gestion de crise |

> Les mesures de cybersécurité ne doivent **pas porter atteinte au fonctionnement des modes dégradés** (R77) : c'est la même exigence que celle de la partie 3-3 de l'IEC 62443 (fonctions essentielles).

## Pour aller plus loin

- [Les mesures techniques](5-mesures_techniques.md) · [La liste de contrôle par classe](6-checklist_par_classe.md) · [La classification](2-systemes_industriels.md)
- Dans WerbSMSI : **WerbGouvernance** (rôles, politiques, plan d'actions), **WerbPresta** (cahier d'exigences cyber, consignes aux prestataires), **WerbPCR** (continuité), **WerbMap** (cartographie).

*Source : ANSSI, **La cybersécurité des systèmes industriels — Mesures détaillées**, ANSSI-PA-108, version 2.0, 27/11/2025 (Licence ouverte v2). Les intitulés des recommandations sont ceux du guide ; les explications sont une synthèse de l'auteur. Se reporter au guide officiel pour le texte complet, les exemples et les variantes.*
