<!-- WerbReferentiels – Développé par @WerbHat -->
# Faiblesses courantes d'une installation — systèmes industriels (ANSSI)

Synthèse du chapitre « **Considérations relatives à la cybersécurité des systèmes industriels** » du guide *La cybersécurité des systèmes industriels — Mesures détaillées* (ANSSI-PA-108, version 2.0, 27 novembre 2025, Licence ouverte v2). Le chapitre décrit **pourquoi la cybersécurité est difficile en atelier** (les contraintes) puis **les faiblesses que l'on retrouve le plus souvent** : c'est le meilleur point d'entrée pour comprendre ce que les mesures détaillées cherchent à corriger.

:::debutant En termes simples

Quand on visite une usine pour la première fois, on retrouve presque toujours les mêmes problèmes : des mots de passe d'usine jamais changés, un compte partagé sur le poste de supervision, des correctifs jamais installés, personne qui sait où passent les câbles réseau. L'ANSSI en a dressé la liste, avec pour chacun le risque encouru. Si vous reconnaissez votre installation dans cette page, vous savez par où commencer.

:::

## Sommaire

1. Les contraintes propres à l'industrie
2. Les faiblesses courantes, une par une
3. Comment s'en servir

## 1. Les contraintes propres à l'industrie

Le guide regroupe les contraintes par thèmes :

| Thème | Ce que l'on constate |
|---|---|
| **Gouvernance de sécurité** | La cybersécurité des systèmes industriels n'est pas toujours intégrée à l'organisation, ni soutenue par la direction ; quand elle est confiée à une direction métier, la responsabilité des **interfaces** avec le système de gestion est mal définie |
| **Contraintes techniques** | Équipements déployés **au moins vingt ans** : l'obsolescence limite les mises à jour et l'ajout de fonctions de sécurité ; fonctions de sécurité insuffisantes sur certains équipements et protocoles ; besoins de performance qui n'admettent **aucune latence** |
| **Culture de la sécurité** | Le sentiment que la **sûreté de fonctionnement** règle aussi les problèmes de cybersécurité ; la cybersécurité n'est pas enseignée dans les cursus, notamment ceux des automaticiens |
| **Maturité des solutions techniques** | Expertise rare (à la frontière de l'industrie et de la cybersécurité) ; **croyance que l'isolation du site suffit**, alors que les modes opératoires des attaquants contournent l'isolement ; systèmes complexes que peu de personnes connaissent en entier (IT, OT, cybersécurité) |
| **Priorisation des besoins métier** | La cybersécurité passe après les besoins fonctionnels : les **correctifs sont reportés**, avec des conséquences fortes |

## 2. Les faiblesses courantes, une par une

Pour chacune, le tableau donne l'idée générale et renvoie aux recommandations du guide qui y répondent (références **R…** de la [liste de contrôle](6-checklist_par_classe.md)).

| Faiblesse | Ce qu'elle veut dire | Recommandations liées |
|---|---|---|
| **Gestion des correctifs de sécurité** | Les correctifs ne s'installent que pendant les phases de maintenance et peuvent imposer de **requalifier** le système pour la sûreté de fonctionnement ; l'entité n'a que rarement une plate-forme d'essai ; les mises à jour automatiques sont souvent incompatibles. Des vulnérabilités connues restent donc ouvertes. | R168 à R173 |
| **Veille sur les vulnérabilités et les menaces** | La veille active n'est pas suffisamment intégrée aux procédures, et ses résultats servent peu à améliorer la sécurité. Sans veille, on ne réagit pas à la publication d'une vulnérabilité ou d'une obsolescence. | R55 à R57 |
| **Politique de mots de passe** | Mots de passe **par défaut**, faibles, **notés sur papier**, **réutilisés** sur des systèmes de sensibilité différente. Pour un attaquant, c'est souvent la première porte. | R87, R93 à R100 |
| **Gestion des comptes** | Comptes **génériques** (rotation des opérateurs, multitude de sites), pas de procédure d'arrivée et de départ, comptes d'anciens employés non désactivés, usage injustifié de comptes à privilèges (certaines applications ne tournent qu'en administrateur). On ne sait plus qui a fait quoi. | R83 à R92 |
| **Contrôle des interfaces de connexion** | Ports **USB** non bloqués, ports Ethernet inutilisés mais ouverts, accès sans fil non contrôlé : autant de surface d'attaque. | R174 à R184 |
| **Cartographie** | Les entités cartographient rarement leur système d'information, et encore moins leurs systèmes industriels : pas de **topologies réseau**, pas de **matrices de flux**, pas d'**inventaire** des équipements matériels et logiciels. | R4 à R6 |
| **Maîtrise des configurations** | Pas de contrôle d'**intégrité** ou d'authenticité des micrologiciels, logiciels, programmes d'automates et applications SCADA (un attaquant peut diffuser une mise à jour piégée) ; sauvegardes partielles, inexistantes ou chez un tiers, rarement testées en restauration ; modification **en ligne** des programmes sans authentification ni journalisation ; équipements conçus à une époque où la présence d'un attaquant était rarement envisagée, d'où des **configurations par défaut** conservées. | R165 à R167, R8 à R11, R50 à R54, R87, R159 |
| **Protocoles réseau vulnérables** | Des protocoles **sans chiffrement ni authentification** : classiques (Telnet) ou propres à l'industrie (Modbus TCP, Profinet, EtherNet/IP). | R153 à R155 |
| **Contrôle d'accès physique** | Équipements accessibles sans surveillance (armoires ouvertes, prises réseau libres). | R60 à R72 |
| **Cloisonnement** | Il n'y a souvent **pas de cloisonnement effectif** entre le système industriel et le système d'information de gestion. | R101 à R115 |
| **Télémaintenance et télégestion** | Opérations parfois sensibles réalisées **hors du périmètre maîtrisé du site**, parfois par des réseaux publics comme Internet. | R129 à R133 |
| **Terminaux nomades** | Smartphones et tablettes de plus en plus utilisés par les intervenants, parfois **personnels**, sans maîtrise de leur sécurité. | R185 à R189 |
| **Technologies standards** | Pour le coût et l'interopérabilité, les technologies sont standardisées (Ethernet, TCP/IP, outils de développement et de maintenance courants) : elles apportent leurs **vulnérabilités connues** dans l'atelier. | R156 à R162 |
| **Formation et sensibilisation** | Les intervenants ne sont pas toujours formés, ni informés de la politique de sécurité du système sur lequel ils interviennent : multiplication des **comportements à risque**. | R15, R18 à R22 |
| **Supervision insuffisante** | L'analyse des événements est limitée ; la détection se borne à des scénarios non malveillants de sûreté de fonctionnement. | R203 à R214 |
| **Absence de plan de continuité** | Les PCA et PRA ne prennent pas systématiquement en compte les incidents cyber ; les équipes ont rarement des consignes (par exemple en cas de rançongiciel). | R73 à R82 |
| **Cybersécurité absente des projets** | Les documents de spécification et de conception n'intègrent généralement **aucune exigence de cybersécurité**. | R27 à R41 |
| **Absence de tests de cybersécurité** | Les essais avant mise en service (FAT, SAT) portent rarement sur la cybersécurité ; la maintenance prévoit des tests de sûreté mais pas d'audits de cybersécurité. | R31, R43 à R47 |
| **Maîtrise des fournisseurs et prestataires** | Pas toujours d'audit des fournisseurs et prestataires ni d'échanges sécurisés d'informations ; il peut être **plus discret d'attaquer le fournisseur** que le système cible. | R16 à R30, R39, R57, R58 |
| **Environnements de développement** | L'environnement de développement est rarement dédié ou sécurisé : postes de développement également bureautiques, avec accès Internet. | R33, R192, R194 à R202 |
| **Accès libre aux outils de développement** | Les outils de développement sont présents sur le réseau de production (produits qui ne distinguent pas production et développement, stations d'ingénierie servant aussi de consoles de supervision). | R190 à R192 |
| **Cloisonnement des moyens d'administration** | Les mêmes postes servent aux mises à jour, au développement et à l'exploitation des applications SCADA. | R104, R105, R108, R110, R193 |
| **Définition des responsabilités** | Responsabilités mal identifiées entre fournisseur, intégrateur et entité responsable, et entre directions métier et direction informatique. | R1 à R3, R42 |

> Le guide illustre certaines faiblesses par des encadrés « **tactiques, techniques et procédures** » inspirés de la matrice MITRE pour les systèmes de contrôle industriels (ATT&CK pour ICS). Ils ne prétendent pas à l'exhaustivité.

## 3. Comment s'en servir

1. **Faire un premier tour de l'installation** en cochant les faiblesses qui s'y retrouvent (un atelier, avec l'automaticien, l'exploitant et le mainteneur).
2. **Prioriser** : les mots de passe par défaut, les comptes génériques et les accès distants non contrôlés sont, de loin, les plus faciles à corriger et les plus rentables.
3. **Relier** chaque faiblesse à une recommandation de la [liste de contrôle](6-checklist_par_classe.md), selon la classe de la zone.
4. **Consigner** dans WerbSMSI : les faiblesses constatées comme actions de **WerbGouvernance**, les comptes et les correctifs dans **WerbExploitation**, les zones et les flux dans **WerbMap**.

:::plus Pour un audit rapide

Une demi-journée suffit à repérer les cinq faiblesses les plus lourdes : *comptes partagés*, *mots de passe d'usine*, *accès distant permanent*, *absence de sauvegarde testée*, *réseau à plat*. Si ces cinq-là sont traitées, l'installation sort du niveau le plus exposé. Les autres faiblesses se traitent dans un plan à douze mois.

:::

Voir aussi la [classification](2-systemes_industriels.md), les [mesures organisationnelles](4-mesures_organisationnelles.md) et les [mesures techniques](5-mesures_techniques.md).

*Source : ANSSI, **La cybersécurité des systèmes industriels — Mesures détaillées**, ANSSI-PA-108, version 2.0, 27/11/2025 (Licence ouverte v2), chapitre 2. Synthèse et reformulation de l'auteur ; les rapprochements avec les recommandations sont ceux de l'auteur.*
