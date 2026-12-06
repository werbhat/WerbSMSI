<!-- WerbReferentiels – Développé par @WerbHat -->
# Mesures techniques — systèmes industriels (ANSSI)

Synthèse de la partie « **Mesures techniques de sécurité** » du guide *La cybersécurité des systèmes industriels — Mesures détaillées* (ANSSI-PA-108, version 2.0, 27 novembre 2025). Même lecture des classes que dans la page des [mesures organisationnelles](4-mesures_organisationnelles.md) : **C1** à **C4** indiquent la classe à partir de laquelle la recommandation s'applique.

:::debutant En termes simples

Les mesures techniques se rangent en quatre familles : **qui a le droit d'entrer** (comptes et authentification), **comment le réseau est découpé** (zones, filtrage, accès distants), **comment chaque équipement est durci et tenu à jour**, et **comment on surveille**. Elles reprennent, avec des mots d'atelier, les sept exigences fondamentales de l'IEC 62443.

:::

## Sommaire

- 1. Authentification et contrôle d'accès logique
- 2a. Cloisonner les systèmes industriels
- 2b. Interconnexion avec le système d'information de gestion
- 2c. Accès Internet et interconnexions entre sites distants
- 2d. Accès distants, télédiagnostic et télémaintenance
- 2e. Systèmes industriels distribués
- 2f. Communications sans fil
- 2g. Sécurité des protocoles
- 3a. Durcissement des équipements
- 3b. Gestion des vulnérabilités
- 3c. Interfaces de connexion : supports amovibles et points d'accès réseau
- 3d. Équipements mobiles, stations d'ingénierie et postes d'administration
- 3e. Développement sécurisé
- 4. Supervision de sécurité du système industriel
- Liste minimale des événements à journaliser

## 1. Authentification et contrôle d'accès logique

Chaque personne doit avoir **son compte** (R83, R84), les droits attribués doivent être **documentés** (R85), les comptes des personnes parties **supprimés** (R86), les **authentifiants par défaut changés** (R87). Les comptes à privilèges sont validés par un responsable (R89) et revus chaque année (R90). L'authentification se fait par identifiant et mot de passe, avec des mesures compensatoires documentées quand c'est impossible (R93-), un verrouillage **temporaire** plutôt que définitif (R94, pour ne pas bloquer un opérateur), des secrets protégés (R95, R96) et, dès la classe 2, une **authentification multifacteur** ou forte (R99).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R83** | C1 | Identifier chaque utilisateur à privilèges de manière individuelle |
| **R83+** | C1 | Identifier chaque utilisateur de manière individuelle |
| **R83-** | C1 | Appliquer des mesures palliatives d’imputabilité |
| **R84** | C1 | Éviter d’utiliser des comptes génériques |
| **R85** | C1 | Définir et documenter l’ensemble des droits attribués |
| **R86** | C1 | Supprimer les comptes appartenant à des personnels n’intervenant plus sur le système industriel |
| **R87** | C1 | Modifier tous les authentifiants par défaut |
| **R88** | C2 | Auditer les événements liés à l’utilisation des comptes |
| **R89** | C2 | Faire valider les comptes à privilèges par un responsable |
| **R90** | C2 | Conduire une revue annuelle des comptes |
| **R91** | C2 | Configurer un accès par défaut en lecture seule aux équipements |
| **R92** | C3 | Auditer la configuration de l’annuaire |
| **R93** | C1 | Authentifier les utilisateurs avec identifiant et mot de passe |
| **R93-** | C1 | Définir et documenter des mesures compensatoires en cas d’impossibilité d’authentifier |
| **R94** | C1 | Privilégier un verrouillage temporaire de compte en cas d’échec d’authentification |
| **R95** | C1 | Protéger les mots de passe en confidentialité et en intégrité |
| **R96** | C1 | Stocker les secrets de manière sécurisée |
| **R97** | C1 | Définir une procédure sécurisée pour la réinitialisation des mots de passe |
| **R98** | C1 | Journaliser les événements de sécurité liés à l’authentification des comptes à privilèges |
| **R98+** | C1 | Journaliser les événements de sécurité liés à l’authentification des comptes utilisateur |
| **R99** | C2 | Mettre en œuvre une authentification multifacteur |
| **R99+** | C2 | Mettre en œuvre une authentification forte |
| **R100** | C2 | Renforcer la politique de mots de passe |

> Le guide rappelle que les comptes génériques sont fréquents en atelier : c'est l'une des faiblesses les plus répandues.

## 2a. Cloisonner les systèmes industriels

Le principe : **segmenter en zones cohérentes** (R101), **filtrer** entre les zones (R102), **sécuriser les interconnexions** (R103), **cloisonner le réseau d'administration** (R104). Selon la classe, on passe d'un cloisonnement logique à un cloisonnement **physique**, et à des **flux unidirectionnels** vers les systèmes de classe inférieure (R109, R111, R115). Les automates de sécurité fonctionnelle sont cloisonnés des automates standards (R112).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R101** | C1 | Segmenter les systèmes industriels en zones cohérentes |
| **R102** | C1 | Mettre en œuvre une politique de filtrage entre les zones |
| **R103** | C1 | Sécuriser les interconnexions entre les zones |
| **R104** | C1 | Cloisonner le réseau d’administration |
| **R105** | C2 | Réserver les postes d’administration à ce seul usage |
| **R106** | C2 | Privilégier un cloisonnement physique entre les zones fonctionnelles |
| **R106-** | C2 | Mettre en place un cloisonnement logique entre les zones fonctionnelles |
| **R107** | C2 | Identifier les équipements obsolètes et les cloisonner de manière appropriée |
| **R108** | C2 | Cloisonner physiquement le réseau d’administration |
| **R108-** | C2 | Cloisonner par le chiffre le réseau d’administration |
| **R109** | C2 | Utiliser des flux unidirectionnels entre les systèmes industriels de classe 2 et les systèmes industriels de classe 1 |
| **R110** | C2 | Mettre en œuvre des postes d’administration dédiés par classe |
| **R111** | C3 | Utiliser des flux unidirectionnels entre les systèmes industriels de classe 3 et les systèmes industriels de classes inférieures |
| **R112** | C3 | Privilégier un cloisonnement physique entre les automates de sécurité fonctionnelle (SIS) et les automates standards (BPCS) |
| **R112-** | C3 | Mettre en place un cloisonnement logique entre les automates de sécurité fonctionnelle (SIS) et les automates standards (BPCS) |
| **R113** | C3 | Effectuer un filtrage MAC pour les flux non IP |
| **R114** | C4 | Cloisonner physiquement les systèmes industriels de classe 4 des systèmes de classes inférieures |
| **R115** | C4 | Utiliser des flux unidirectionnels entre les systèmes industriels de classe 4 et les systèmes industriels de classes inférieures |

> Les équipements obsolètes sont identifiés et cloisonnés de manière appropriée (R107) : c'est la mesure compensatoire de référence.

## 2b. Interconnexion avec le système d'information de gestion

Entre le réseau industriel et le réseau bureautique : **un ou deux dispositifs de filtrage** (R116, R116+), flux **limités au strict nécessaire** (R117), filtrage des flux avec le système de gestion (R118), **flux unidirectionnels** depuis les classes 2, 3 et 4 vers le système d'information (R119 à R121).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R116** | C1 | Protéger l’interconnexion par un dispositif de filtrage réseau |
| **R116+** | C1 | Protéger l’interconnexion par deux dispositifs de filtrage réseau |
| **R117** | C1 | Limiter les flux au strict nécessaire |
| **R118** | C1 | Filtrer les flux avec le système informatique de gestion |
| **R119** | C2 | Autoriser les flux unidirectionnels depuis le système industriel de classe 2 vers le sytème d’information de gestion |
| **R120** | C3 | Autoriser les flux unidirectionnels depuis le système industriel de classe 3 vers le sytème d’information de gestion |
| **R121** | C4 | Autoriser les flux unidirectionnels depuis le système industriel de classe 4 vers le sytème d’information de gestion |

## 2c. Accès Internet et interconnexions entre sites distants

**Aucun accès direct vers Internet depuis le système industriel (R122), ni depuis Internet vers lui (R123)** ; flux d'interconnexion protégés en confidentialité, intégrité et authenticité (R124) ; pare-feu aux passerelles (R125) ; équipements **certifiés** (classe 3) puis **qualifiés** (classe 4).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R122** | C1 | Interdire les accès directs vers Internet depuis le système industriel |
| **R123** | C1 | Interdire les accès directs depuis Internet vers le système industriel |
| **R124** | C1 | Garantir la confidentialité l’intégrité et l’authenticité des flux des interconnexions |
| **R125** | C1 | Déployer un pare-feu au niveau des passerelles d’interconnexion |
| **R126** | C3 | Disposer d’équipements certifiés pour l’interconnexion |
| **R127** | C3 | Déployer un pare-feu distinct du concentrateur VPN pour les interconnexions |
| **R128** | C4 | Disposer d’équipements qualifiés pour l’interconnexion |

## 2d. Accès distants, télédiagnostic et télémaintenance

La télémaintenance est une porte d'entrée classique. Le guide demande de la **sécuriser** (R129), d'appliquer des règles à la solution (R130), de **surveiller** la passerelle par une sonde de détection en classe 3 (R131), de ne recourir qu'au **télédiagnostic** si besoin en classe 4 (R132) et, **en classe 4, de proscrire la télémaintenance** (R133).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R129** | C1 | Sécuriser les opérations de télédiagnostic et de télémaintenance |
| **R130** | C2 | Appliquer des règles de sécurisation pour la solution de télémaintenance |
| **R131** | C3 | Déployer une sonde de détection au niveau de la passerelle de connexion |
| **R132** | C4 | Mettre en œuvre si besoin une solution de télédiagnostic |
| **R133** | C4 | Proscrire la télémaintenance |

## 2e. Systèmes industriels distribués

Pour les installations réparties sur plusieurs sites : **protocoles sécurisés** sur les réseaux non protégés (R134), **concentrateurs VPN** aux extrémités (R135), liaisons maîtrisées (R136), équipements certifiés (R137), pare-feu avec VPN (R138), sondes de détection (R139) ; **proscrire les liaisons inter-sites sur réseaux publics** en classe 3 (R140) et exiger des équipements qualifiés en classe 4 (R141).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R134** | C1 | Utiliser des protocoles sécurisés pour les flux transitant par des réseaux non protégés physiquement |
| **R135** | C1 | Déployer des concentrateurs VPN aux extrémités des liaisons |
| **R136** | C2 | Privilégier des liaisons maîtrisées |
| **R137** | C3 | Disposer de concentrateurs VPN certifiées |
| **R138** | C3 | Déployer des concentrateurs VPN et un pare-feu aux extrémités des liaisons |
| **R139** | C3 | Déployer des sondes de détection au niveau des passerelles d’interconnexion |
| **R140** | C3 | Proscrire l’utilisation de liaisons inter-sites sur des réseaux publics |
| **R141** | C4 | Disposer de concentrateurs VPN qualifiés |

## 2f. Communications sans fil

**Limiter le sans-fil au strict nécessaire** (R142), consulter les événements générés (R143) ; dès la classe 3, éviter le sans-fil (R144), sécuriser les données (R145), activer la sécurité des points d'accès (R146), cloisonner dans un réseau séparé (R147), réduire la puissance d'émission (R148), détecter (R149, R151) ; ne **pas** l'utiliser pour des liaisons ayant des besoins critiques de disponibilité (R150).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R142** | C1 | Limiter l’usage de technologies sans-fil au strict nécessaire |
| **R143** | C2 | Consulter régulièrement les événements générés par les équipements sans-fil |
| **R144** | C3 | Éviter d’utiliser des technologies sans-fil |
| **R145** | C3 | Sélectionner une technologie permettant de sécuriser les données sur le réseau sans-fil |
| **R146** | C3 | Activer des fonctions de sécurité pour les points d’accès sans-fil |
| **R147** | C3 | Cloisonner les périphériques sans-fil dans un réseau séparé |
| **R148** | C3 | Réduire autant que possible la puissance des émissions |
| **R149** | C3 | Déployer une sonde de détection entre le réseau sans-fil et les autres réseaux |
| **R150** | C3 | Proscrire l’utilisation de technologie sans-fil pour les liaisons ayant des besoins critiques de disponibilité |
| **R151** | C3 | Superviser les événements de sécurité générés par les équipements sans-fil |
| **R152** | C4 | Sécuriser les protocoles applicatifs transitant par un réseau sans-fil |

## 2g. Sécurité des protocoles

**Désactiver les protocoles non sécurisés** (R153) ; en classe 3, mettre en œuvre des **mesures compensatoires** pour les protocoles qui ne peuvent pas être sécurisés (R154) et privilégier des protocoles sécurisés et interopérables (R155).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R153** | C1 | Désactiver les protocoles non sécurisés |
| **R154** | C3 | Mettre en œuvre des mesures compensatoires pour les protocoles ne pouvant être sécurisés |
| **R155** | C3 | Privilégier l’usage de protocoles sécurisés et interopérables |

## 3a. Durcissement des équipements

**Désactiver** les composants, fonctions de développement et de débogage inutiles (R156 à R158), **durcir** les systèmes d'exploitation et équipements réseau (R159), limiter les privilèges d'exécution (R160), établir une **liste d'applications autorisées** (R161), activer les mécanismes de sécurité de l'automate (R162), puis recourir à un automate **certifié** (classe 3) ou **qualifié** (classe 4), et **vérifier l'intégrité** des logiciels livrés (R165 à R167).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R156** | C1 | Désactiver certains composants sur les équipements |
| **R157** | C1 | Supprimer ou désactiver les fonctions de développement |
| **R158** | C1 | Désactiver les fonctions de débogage |
| **R159** | C1 | Durcir les systèmes d’exploitation et les équipements réseau |
| **R160** | C1 | Limiter les privilèges d’exécution des applications |
| **R161** | C2 | Concevoir une liste des applications autorisées |
| **R162** | C2 | Activer les mécanismes de sécurité de l’automate |
| **R163** | C3 | Disposer d’un automate certifié |
| **R164** | C4 | Disposer d’un automate qualifié |
| **R165** | C1 | Intégrer au processus de livraison logicielle un mécanisme de vérification de l’intégrité et de l’authenticité |
| **R166** | C3 | Vérifier régulièrement l’intégrité des logiciels et programmes |
| **R167** | C3 | Vérifier le condensat et la signature du logiciel de l’équipement |

## 3b. Gestion des vulnérabilités

Un **processus de gestion des vulnérabilités** (R168), l'application des correctifs **en priorité sur les équipements les plus exposés** (R169), l'identification des vulnérabilités **non corrigées** (R170), la **validation** des correctifs (R171), la vérification de leur application effective (R172) et, en classe 4, un **environnement de test représentatif** (R173).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R168** | C1 | Disposer d’un processus de gestion des vulnérabilités |
| **R169** | C1 | Appliquer les correctifs de sécurité en priorité sur les équipements les plus exposés |
| **R170** | C2 | Identifier les vulnérabilités non corrigées |
| **R171** | C2 | Faire valider les correctifs de sécurité |
| **R172** | C3 | Vérifier l’application effective des correctifs de sécurité |
| **R173** | C4 | Mettre en œuvre un environnement de test représentatif |

> C'est la traduction industrielle de la partie 2-3 de l'IEC 62443 : un correctif se qualifie, se teste, s'installe pendant une fenêtre d'arrêt ou se compense.

## 3c. Interfaces de connexion : supports amovibles et points d'accès réseau

**Limiter les médias amovibles** (R174), fournir des médias **dédiés** aux intervenants (R175), utiliser une **station de décontamination** (R176) ou un **sas** (R179, R180) ; interdire les périphériques non vérifiés (R177) ; désactiver les ports (R178) ; **recenser** les points d'accès réseau, **désactiver** ceux qui ne servent pas (R181, R182), signaler les connexions et déconnexions (R183), les réserver à des locaux maîtrisés (R184).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R174** | C1 | Limiter l’usage des médias amovibles |
| **R175** | C1 | Mettre à disposition des intervenants des médias amovibles dédiés |
| **R176** | C2 | Utiliser une station de décontamination |
| **R177** | C2 | Interdire la connexion des périphériques amovibles non vérifiés |
| **R178** | C2 | Désactiver les ports de médias amovibles |
| **R179** | C3 | Utiliser un sas ou une station blanche pour échanger des données avec un média amvible |
| **R180** | C3 | Disposer d’un Visa de sécurité pour le sas ou la station blanche |
| **R181** | C1 | Identifier et recenser les points d’accès réseau |
| **R182** | C1 | Désactiver les ports des points d’accès réseau non utilisés |
| **R183** | C2 | Intégrer les alertes de connexion/déconnexion au réseau |
| **R184** | C2 | Rendre accessibles les points d’accès réseau uniquement dans des locaux maîtrisés |

## 3d. Équipements mobiles, stations d'ingénierie et postes d'administration

**Durcir** les postes nomades (R185), **proscrire** les périphériques personnels (R186), donner une **charte d'utilisation** (R187), valider les équipements autorisés à se connecter (R188) et **dédier** les équipements mobiles au système industriel (R189) ; respecter les règles des consoles de programmation, postes de maintenance et postes d'administration (R190, R191, R193) ; **ne pas installer d'outils de développement** sur les machines de production (R192).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R185** | C1 | Durcir le poste nomade |
| **R186** | C1 | Proscrire le raccordement de périphériques personnels |
| **R187** | C1 | Concevoir une charte d’utilisation des postes nomades |
| **R188** | C1 | Identifier et valider les équipements autorisés à se connecter aux installations |
| **R189** | C2 | Dédier les équipements mobiles au système industriel |
| **R190** | C1 | Respecter les règles relatives à la fonction de console de programmation |
| **R191** | C1 | Respecter les exigences relatives à la fonction de poste de maintenance |
| **R192** | C1 | Ne pas installer d’outils de développement sur les postes et serveurs de production |
| **R193** | C2 | Respecter les exigences relatives au poste d’administration |

## 3e. Développement sécurisé

Appliquer des **règles de développement sécurisé** (R194), dédier un environnement de développement (R195), ajouter des **contrôles dans la logique de l'automate** (R196), programmer de façon **modulaire** (R197) et privilégier la logique fonctionnelle dans l'automate (R198) ; en classe 3 : audit de code, règles de bonnes pratiques, **analyse statique** systématique, vérification de la sécurité de l'environnement de développement (R199 à R202).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R194** | C1 | Appliquer des règles de développement sécurisé |
| **R195** | C2 | Dédier un environnement de développement au système industriel |
| **R196** | C2 | Ajouter des contrôles au niveau de la logique fonctionnelle de l’automate |
| **R197** | C2 | Programmer la logique de l’automate de façon modulaire |
| **R198** | C2 | Privilégier la mise en œuvre de la logique fonctionnelle dans l’automate |
| **R199** | C3 | Effectuer un audit de code |
| **R200** | C3 | Appliquer et vérifier les règles de bonnes pratiques de programmation |
| **R201** | C3 | Utiliser de manière systématique des outils d’analyse statique |
| **R202** | C3 | Vérifier le niveau de sécurité de l’environnement de développement |

## 4. Supervision de sécurité du système industriel

**Définir une stratégie de supervision** (R203), activer la **journalisation locale** (R204), définir une **politique de gestion des événements** (R205), journaliser les **modifications de paramètres** (R206), conserver les événements (R207) ; dès la classe 3, **gestion centralisée**, journalisation distante, **corrélation** des journaux, **détection d'intrusion** et centralisation de ses résultats (R208 à R212), puis système de détection **certifié** (classe 3) ou **qualifié** (classe 4).

| Réf. | Classe | Recommandation |
|---|---|---|
| **R203** | C1 | Définir une stratégie de supervision de sécurité |
| **R204** | C2 | Activer les fonctions de journalisation locale |
| **R205** | C2 | Définir une politique de gestion des événements |
| **R206** | C2 | Journaliser les modifications de paramètres |
| **R207** | C2 | S’assurer de la conservation des événements de sécurité |
| **R208** | C3 | Mettre en œuvre un système de gestion centralisée |
| **R209** | C3 | Activer les fonctions de journalisation distante |
| **R210** | C3 | Mettre en œuvre une solution de corrélation des journaux |
| **R211** | C3 | Mettre en œuvre des moyens de détection d’intrusion |
| **R212** | C3 | Centraliser les éléments collectés par les systèmes de détection d’intrusion |
| **R213** | C3 | Disposer d’un système de détection certifié |
| **R214** | C4 | Disposer d’un système de détection qualifié |

> L'annexe C du guide donne une **liste minimale des événements à journaliser** (voir ci-dessous).

## Liste minimale des événements à journaliser (annexe C du guide)

La liste est « minimale mais non exhaustive » :

- tentatives d'authentification (réussies ou en échec) ;
- actions des utilisateurs dans le système ;
- utilisations des comptes à privilèges ;
- défaillances des mécanismes de sécurité ;
- tentatives de connexion réseau ;
- démarrage et arrêt des fonctions de journalisation ;
- activation, désactivation et modification des mécanismes de sécurité (authentification, génération de journaux, etc.) ;
- actions entreprises à cause d'une défaillance du stockage des journaux ;
- tentatives d'exportation d'informations ;
- modifications du groupe d'utilisateurs d'un rôle ;
- détections d'une violation physique ;
- tentatives d'établissement d'une session utilisateur ;
- tentatives de chargement, modification ou récupération d'un programme ou d'un micrologiciel ;
- modifications de paramètres système (heure, adresse IP ou MAC, temps de cycle, chien de garde…) ;
- modifications ou forçages de données applicatives ;
- modifications du mode de fonctionnement d'un automate ou d'une unité de terminaison (démarrage, arrêt, redémarrage).

## Pour aller plus loin

- [Les mesures organisationnelles](4-mesures_organisationnelles.md) · [La liste de contrôle par classe](6-checklist_par_classe.md) · [La correspondance avec l'IEC 62443](7-correspondance_ANSSI_IEC62443.md)
- Dans WerbSMSI : **WerbIEC62443** (exigences de la série 62443), **WerbExploitation** (comptes, correctifs, sauvegardes, journaux), **WerbMap** (zones, flux, interconnexions).

*Source : ANSSI, **La cybersécurité des systèmes industriels — Mesures détaillées**, ANSSI-PA-108, version 2.0, 27/11/2025 (Licence ouverte v2). Les intitulés des recommandations sont ceux du guide ; les explications sont une synthèse de l'auteur. Se reporter au guide officiel pour le texte complet, les exemples et les variantes.*
