<!-- WerbReferentiels – Développé par @WerbHat -->
# Liste de contrôle par classe — systèmes industriels (ANSSI)

Liste des **214 recommandations** du guide (R1 à R214), plus **9 variantes** (R−, R+), soit 223 entrées, *La cybersécurité des systèmes industriels — Mesures détaillées* (ANSSI-PA-108, version 2.0, 27 novembre 2025), triées par **classe d'entrée**. Une recommandation de classe **C1** s'applique à tous les systèmes industriels ; **C2** à partir de la classe 2 ; **C3** à partir de la classe 3 ; **C4** en classe 4 seulement.

:::debutant Comment s'en servir

Déterminez d'abord la **classe** de chaque zone avec la [méthode de classification](2-systemes_industriels.md). Pour une zone de classe 2, parcourez les listes **C1 et C2**. Pour une zone de classe 3, **C1, C2 et C3**. Cochez ce qui est fait ; ce qui ne peut pas l'être est consigné comme **exception** avec une mesure compensatoire, dans le registre des risques. Les cases sont en lecture dans ce guide : reportez-les dans votre plan d'actions.

:::

> Les identifiants **R−** et **R+** sont des **variantes** d'une même recommandation (alternative de niveau moindre, renforcement). Les intitulés sont ceux du guide officiel ; le détail de chaque recommandation, ses exemples et ses variantes sont dans le guide.

| Classe d'entrée | Recommandations | À appliquer pour un système de classe… |
|---|---|---|
| **C1** | 84 | 1, 2, 3 et 4 |
| **C2** | 67 | 2, 3 et 4 |
| **C3** | 58 | 3 et 4 |
| **C4** | 14 | 4 |
| **Total** | 223 | |

## Classe d'entrée C1

### Mesures organisationnelles (31)

- [ ] **R1** — Mettre en place un cadre de gouvernance
- [ ] **R2** — Identifier les rôles et responsabilités
- [ ] **R4** — Etablir et maintenir à jour une cartographie de l’écosystème
- [ ] **R5** — Établir une cartographie du système
- [ ] **R8** — Sauvegarder les données
- [ ] **R9** — Sauvegarder les configurations
- [ ] **R10** — Tester le processus de restauration des sauvegardes
- [ ] **R11** — Mettre hors de portée d’un attaquant les données sauvegardées
- [ ] **R15** — Mettre en œuvre un processus de gestion des compétences
- [ ] **R27** — Intégrer au cahier des charges les exigences de cybersécurité identifiées lors de la phase de spécification
- [ ] **R28** — Exiger la définition d’un point de contact pour la cybersécurité
- [ ] **R29** — Intégrer dans le cahier des charges la liste des documents à fournir
- [ ] **R36** — Intégrer les mesures correspondant à la classe de cybersécurité
- [ ] **R37** — Prendre en compte la sécurité physique
- [ ] **R38** — Intégrer uniquement des outils nécessaires à la conduite et la gestion de l’installation
- [ ] **R40** — Limiter au maximum les interfaces et la complexité du système
- [ ] **R41** — Sélectionner les équipements selon leurs caractéristiques de cybersécurité
- [ ] **R42** — Définir des rôles pour les intervenants
- [ ] **R50** — Tracer les mises à jour et les modifications apportées aux systèmes
- [ ] **R58** — Intégrer des clauses relatives à la gestion de l’obsolescence
- [ ] **R60** — Définir une politique de contrôle d’accès physique
- [ ] **R61** — S’assurer que les accès aux locaux sont journalisés et auditables
- [ ] **R66** — Installer les serveurs dans des locaux fermés
- [ ] **R67** — Réduire le nombre de prises d’accès au réseau dans les endroits ouverts au public
- [ ] **R73** — Mettre en place un plan de sauvegarde et de restauration
- [ ] **R74** — Inclure les incidents de cybersécurité dans les PRA et PCA
- [ ] **R76** — Définir un ordre de reconstruction des sites industriels avec la direction
- [ ] **R77** — S’assurer que les mesures de cybersécurité ne portent pas atteinte au bon fonctionnment des modes dégradés
- [ ] **R79** — Mettre en place une procédure de gestion de crise
- [ ] **R80** — Inclure une procédure d’escalade
- [ ] **R81** — Définir une phase d’analyse post incident

### Mesures techniques (53)

- [ ] **R83** — Identifier chaque utilisateur à privilèges de manière individuelle
- [ ] **R83+** — Identifier chaque utilisateur de manière individuelle
- [ ] **R83-** — Appliquer des mesures palliatives d’imputabilité
- [ ] **R84** — Éviter d’utiliser des comptes génériques
- [ ] **R85** — Définir et documenter l’ensemble des droits attribués
- [ ] **R86** — Supprimer les comptes appartenant à des personnels n’intervenant plus sur le système industriel
- [ ] **R87** — Modifier tous les authentifiants par défaut
- [ ] **R93** — Authentifier les utilisateurs avec identifiant et mot de passe
- [ ] **R93-** — Définir et documenter des mesures compensatoires en cas d’impossibilité d’authentifier
- [ ] **R94** — Privilégier un verrouillage temporaire de compte en cas d’échec d’authentification
- [ ] **R95** — Protéger les mots de passe en confidentialité et en intégrité
- [ ] **R96** — Stocker les secrets de manière sécurisée
- [ ] **R97** — Définir une procédure sécurisée pour la réinitialisation des mots de passe
- [ ] **R98** — Journaliser les événements de sécurité liés à l’authentification des comptes à privilèges
- [ ] **R98+** — Journaliser les événements de sécurité liés à l’authentification des comptes utilisateur
- [ ] **R101** — Segmenter les systèmes industriels en zones cohérentes
- [ ] **R102** — Mettre en œuvre une politique de filtrage entre les zones
- [ ] **R103** — Sécuriser les interconnexions entre les zones
- [ ] **R104** — Cloisonner le réseau d’administration
- [ ] **R116** — Protéger l’interconnexion par un dispositif de filtrage réseau
- [ ] **R116+** — Protéger l’interconnexion par deux dispositifs de filtrage réseau
- [ ] **R117** — Limiter les flux au strict nécessaire
- [ ] **R118** — Filtrer les flux avec le système informatique de gestion
- [ ] **R122** — Interdire les accès directs vers Internet depuis le système industriel
- [ ] **R123** — Interdire les accès directs depuis Internet vers le système industriel
- [ ] **R124** — Garantir la confidentialité l’intégrité et l’authenticité des flux des interconnexions
- [ ] **R125** — Déployer un pare-feu au niveau des passerelles d’interconnexion
- [ ] **R129** — Sécuriser les opérations de télédiagnostic et de télémaintenance
- [ ] **R134** — Utiliser des protocoles sécurisés pour les flux transitant par des réseaux non protégés physiquement
- [ ] **R135** — Déployer des concentrateurs VPN aux extrémités des liaisons
- [ ] **R142** — Limiter l’usage de technologies sans-fil au strict nécessaire
- [ ] **R153** — Désactiver les protocoles non sécurisés
- [ ] **R156** — Désactiver certains composants sur les équipements
- [ ] **R157** — Supprimer ou désactiver les fonctions de développement
- [ ] **R158** — Désactiver les fonctions de débogage
- [ ] **R159** — Durcir les systèmes d’exploitation et les équipements réseau
- [ ] **R160** — Limiter les privilèges d’exécution des applications
- [ ] **R165** — Intégrer au processus de livraison logicielle un mécanisme de vérification de l’intégrité et de l’authenticité
- [ ] **R168** — Disposer d’un processus de gestion des vulnérabilités
- [ ] **R169** — Appliquer les correctifs de sécurité en priorité sur les équipements les plus exposés
- [ ] **R174** — Limiter l’usage des médias amovibles
- [ ] **R175** — Mettre à disposition des intervenants des médias amovibles dédiés
- [ ] **R181** — Identifier et recenser les points d’accès réseau
- [ ] **R182** — Désactiver les ports des points d’accès réseau non utilisés
- [ ] **R185** — Durcir le poste nomade
- [ ] **R186** — Proscrire le raccordement de périphériques personnels
- [ ] **R187** — Concevoir une charte d’utilisation des postes nomades
- [ ] **R188** — Identifier et valider les équipements autorisés à se connecter aux installations
- [ ] **R190** — Respecter les règles relatives à la fonction de console de programmation
- [ ] **R191** — Respecter les exigences relatives à la fonction de poste de maintenance
- [ ] **R192** — Ne pas installer d’outils de développement sur les postes et serveurs de production
- [ ] **R194** — Appliquer des règles de développement sécurisé
- [ ] **R203** — Définir une stratégie de supervision de sécurité

## Classe d'entrée C2

### Mesures organisationnelles (29)

- [ ] **R3** — Revoir périodiquement les limites de responsabilité
- [ ] **R6** — Maintenir à jour une cartographie
- [ ] **R7** — Réaliser une analyse de risque
- [ ] **R12** — Définir le niveau de sensibilité de la documentation
- [ ] **R13** — Adapter le stockage et la diffusion des documents
- [ ] **R16** — Mettre en place des procédures de gestion des intervenants
- [ ] **R17** — Effectuer une revue régulière des intervenants et de leurs comptes
- [ ] **R18** — Sensibiliser les intervenants à la cybersécurité
- [ ] **R23** — Définir une procédure de gestion des interventions
- [ ] **R24** — Intégrer le processus d’intervention dans la démarche d’amélioration continue
- [ ] **R25** — Mettre en place une procédure d’encadrement lorsqu’un intervenant utilise ses propres outils
- [ ] **R30** — Exiger du prestataire un plan d’assurance sécurité
- [ ] **R31** — Faire figurer des tests de cybersécurité dans le cahier des charges
- [ ] **R39** — Exiger du prestataire des procédures et des moyens techniques pour le maintien en condition de sécurité
- [ ] **R43** — Conduire des audits triennaux
- [ ] **R44** — Poursuivre les audits par un plan d’actions
- [ ] **R48** — Établir un état des lieux avant la mise en exploitation
- [ ] **R55** — Se tenir informé des vulnérabilités critiques et des correctifs associés
- [ ] **R56** — Mettre en place un processus de veille sur l'évolution des techniques d'attaque et de défense
- [ ] **R59** — Mettre en œuvre un plan de gestion de l’obsolescence
- [ ] **R62** — S’assurer de la robustesse des mécanismes de contrôle d’accès
- [ ] **R63** — Réserver aux seules personnes autorisées l’accès aux équipements
- [ ] **R68** — Installer les équipements dans des armoires avec accès contrôlés
- [ ] **R69** — Réduire le nombre de prises d’accès au réseau dans les zones sans surveillance
- [ ] **R70** — Protéger l’intégrité physique des câbles
- [ ] **R71** — Obturer les prises réseau dédiées à la maintenance lorsqu’elles ne sont pas utilisées
- [ ] **R75** — Tester régulièrement les PRA et PCA
- [ ] **R78** — Intégrer un mode d’urgence dans les procédures
- [ ] **R82** — Réaliser des exercices de gestion de crise

### Mesures techniques (38)

- [ ] **R88** — Auditer les événements liés à l’utilisation des comptes
- [ ] **R89** — Faire valider les comptes à privilèges par un responsable
- [ ] **R90** — Conduire une revue annuelle des comptes
- [ ] **R91** — Configurer un accès par défaut en lecture seule aux équipements
- [ ] **R99** — Mettre en œuvre une authentification multifacteur
- [ ] **R99+** — Mettre en œuvre une authentification forte
- [ ] **R100** — Renforcer la politique de mots de passe
- [ ] **R105** — Réserver les postes d’administration à ce seul usage
- [ ] **R106** — Privilégier un cloisonnement physique entre les zones fonctionnelles
- [ ] **R106-** — Mettre en place un cloisonnement logique entre les zones fonctionnelles
- [ ] **R107** — Identifier les équipements obsolètes et les cloisonner de manière appropriée
- [ ] **R108** — Cloisonner physiquement le réseau d’administration
- [ ] **R108-** — Cloisonner par le chiffre le réseau d’administration
- [ ] **R109** — Utiliser des flux unidirectionnels entre les systèmes industriels de classe 2 et les systèmes industriels de classe 1
- [ ] **R110** — Mettre en œuvre des postes d’administration dédiés par classe
- [ ] **R119** — Autoriser les flux unidirectionnels depuis le système industriel de classe 2 vers le sytème d’information de gestion
- [ ] **R130** — Appliquer des règles de sécurisation pour la solution de télémaintenance
- [ ] **R136** — Privilégier des liaisons maîtrisées
- [ ] **R143** — Consulter régulièrement les événements générés par les équipements sans-fil
- [ ] **R161** — Concevoir une liste des applications autorisées
- [ ] **R162** — Activer les mécanismes de sécurité de l’automate
- [ ] **R170** — Identifier les vulnérabilités non corrigées
- [ ] **R171** — Faire valider les correctifs de sécurité
- [ ] **R176** — Utiliser une station de décontamination
- [ ] **R177** — Interdire la connexion des périphériques amovibles non vérifiés
- [ ] **R178** — Désactiver les ports de médias amovibles
- [ ] **R183** — Intégrer les alertes de connexion/déconnexion au réseau
- [ ] **R184** — Rendre accessibles les points d’accès réseau uniquement dans des locaux maîtrisés
- [ ] **R189** — Dédier les équipements mobiles au système industriel
- [ ] **R193** — Respecter les exigences relatives au poste d’administration
- [ ] **R195** — Dédier un environnement de développement au système industriel
- [ ] **R196** — Ajouter des contrôles au niveau de la logique fonctionnelle de l’automate
- [ ] **R197** — Programmer la logique de l’automate de façon modulaire
- [ ] **R198** — Privilégier la mise en œuvre de la logique fonctionnelle dans l’automate
- [ ] **R204** — Activer les fonctions de journalisation locale
- [ ] **R205** — Définir une politique de gestion des événements
- [ ] **R206** — Journaliser les modifications de paramètres
- [ ] **R207** — S’assurer de la conservation des événements de sécurité

## Classe d'entrée C3

### Mesures organisationnelles (19)

- [ ] **R14** — Revoir la documentation à intervalles réguliers
- [ ] **R19** — Habiliter et former les intervenants à la cybersécurité
- [ ] **R20** — Former obligatoirement les intervenants avant toute intervention sur le système indutriel
- [ ] **R21** — Choisir des prestataires labellisés
- [ ] **R22** — Dispenser des séances de formation de cybersécurité en plus des formations de sûreté
- [ ] **R26** — Recenser l’ensemble des matériels et logiciels utilisés pour les interventions
- [ ] **R32** — Prévoir une révision de l’analyse de risque pour chaque étape du projet
- [ ] **R33** — S’assurer de l’utilisation d’un environnement de développement sécurisé
- [ ] **R34** — Préciser une liste des équipements matériels et logiciels exigeant un Visa de sécurité
- [ ] **R35** — Exiger la visibilité du processus de contrôle qualité
- [ ] **R45** — Concevoir un programme d’audit
- [ ] **R49** — Faire homologuer les systèmes industriels par l’entité responsable
- [ ] **R51** — Vérifier que seules les modifications nécessaires ont été appliquées
- [ ] **R52** — Évaluer les modifications dans un environnement de test
- [ ] **R53** — Faire valider les impacts des modifications par l’entité responsable
- [ ] **R57** — Contractualiser la diffusion des bulletins de vulnérabilités
- [ ] **R64** — Mettre en œuvre un système de détection d’intrusion pour les zones sensibles
- [ ] **R65** — Placer les accès sous vidéoprotection ou vidéosurveillance
- [ ] **R72** — Déployer un dispositif de détection d’ouverture avec remontée d’alarme

### Mesures techniques (39)

- [ ] **R92** — Auditer la configuration de l’annuaire
- [ ] **R111** — Utiliser des flux unidirectionnels entre les systèmes industriels de classe 3 et les systèmes industriels de classes inférieures
- [ ] **R112** — Privilégier un cloisonnement physique entre les automates de sécurité fonctionnelle (SIS) et les automates standards (BPCS)
- [ ] **R112-** — Mettre en place un cloisonnement logique entre les automates de sécurité fonctionnelle (SIS) et les automates standards (BPCS)
- [ ] **R113** — Effectuer un filtrage MAC pour les flux non IP
- [ ] **R120** — Autoriser les flux unidirectionnels depuis le système industriel de classe 3 vers le sytème d’information de gestion
- [ ] **R126** — Disposer d’équipements certifiés pour l’interconnexion
- [ ] **R127** — Déployer un pare-feu distinct du concentrateur VPN pour les interconnexions
- [ ] **R131** — Déployer une sonde de détection au niveau de la passerelle de connexion
- [ ] **R137** — Disposer de concentrateurs VPN certifiées
- [ ] **R138** — Déployer des concentrateurs VPN et un pare-feu aux extrémités des liaisons
- [ ] **R139** — Déployer des sondes de détection au niveau des passerelles d’interconnexion
- [ ] **R140** — Proscrire l’utilisation de liaisons inter-sites sur des réseaux publics
- [ ] **R144** — Éviter d’utiliser des technologies sans-fil
- [ ] **R145** — Sélectionner une technologie permettant de sécuriser les données sur le réseau sans-fil
- [ ] **R146** — Activer des fonctions de sécurité pour les points d’accès sans-fil
- [ ] **R147** — Cloisonner les périphériques sans-fil dans un réseau séparé
- [ ] **R148** — Réduire autant que possible la puissance des émissions
- [ ] **R149** — Déployer une sonde de détection entre le réseau sans-fil et les autres réseaux
- [ ] **R150** — Proscrire l’utilisation de technologie sans-fil pour les liaisons ayant des besoins critiques de disponibilité
- [ ] **R151** — Superviser les événements de sécurité générés par les équipements sans-fil
- [ ] **R154** — Mettre en œuvre des mesures compensatoires pour les protocoles ne pouvant être sécurisés
- [ ] **R155** — Privilégier l’usage de protocoles sécurisés et interopérables
- [ ] **R163** — Disposer d’un automate certifié
- [ ] **R166** — Vérifier régulièrement l’intégrité des logiciels et programmes
- [ ] **R167** — Vérifier le condensat et la signature du logiciel de l’équipement
- [ ] **R172** — Vérifier l’application effective des correctifs de sécurité
- [ ] **R179** — Utiliser un sas ou une station blanche pour échanger des données avec un média amvible
- [ ] **R180** — Disposer d’un Visa de sécurité pour le sas ou la station blanche
- [ ] **R199** — Effectuer un audit de code
- [ ] **R200** — Appliquer et vérifier les règles de bonnes pratiques de programmation
- [ ] **R201** — Utiliser de manière systématique des outils d’analyse statique
- [ ] **R202** — Vérifier le niveau de sécurité de l’environnement de développement
- [ ] **R208** — Mettre en œuvre un système de gestion centralisée
- [ ] **R209** — Activer les fonctions de journalisation distante
- [ ] **R210** — Mettre en œuvre une solution de corrélation des journaux
- [ ] **R211** — Mettre en œuvre des moyens de détection d’intrusion
- [ ] **R212** — Centraliser les éléments collectés par les systèmes de détection d’intrusion
- [ ] **R213** — Disposer d’un système de détection certifié

## Classe d'entrée C4

### Mesures organisationnelles (3)

- [ ] **R46** — Confier les audits à un prestataire qualifié
- [ ] **R47** — Effectuer les audits au moins une fois par an
- [ ] **R54** — Mettre en place un processus de vérification des versions de programme en cours d’excution

### Mesures techniques (11)

- [ ] **R114** — Cloisonner physiquement les systèmes industriels de classe 4 des systèmes de classes inférieures
- [ ] **R115** — Utiliser des flux unidirectionnels entre les systèmes industriels de classe 4 et les systèmes industriels de classes inférieures
- [ ] **R121** — Autoriser les flux unidirectionnels depuis le système industriel de classe 4 vers le sytème d’information de gestion
- [ ] **R128** — Disposer d’équipements qualifiés pour l’interconnexion
- [ ] **R132** — Mettre en œuvre si besoin une solution de télédiagnostic
- [ ] **R133** — Proscrire la télémaintenance
- [ ] **R141** — Disposer de concentrateurs VPN qualifiés
- [ ] **R152** — Sécuriser les protocoles applicatifs transitant par un réseau sans-fil
- [ ] **R164** — Disposer d’un automate qualifié
- [ ] **R173** — Mettre en œuvre un environnement de test représentatif
- [ ] **R214** — Disposer d’un système de détection qualifié


*Source : ANSSI, **La cybersécurité des systèmes industriels — Mesures détaillées**, ANSSI-PA-108, version 2.0, 27/11/2025 (Licence ouverte v2). Les intitulés des recommandations sont ceux du guide ; les explications sont une synthèse de l'auteur. Se reporter au guide officiel pour le texte complet, les exemples et les variantes.*
