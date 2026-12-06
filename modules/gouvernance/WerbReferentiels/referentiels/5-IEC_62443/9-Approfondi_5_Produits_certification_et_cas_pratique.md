<!-- WerbReferentiels – Développé par @WerbHat -->
# Produits et cas pratique

**Fascicule 5 sur 5.** Il boucle le tour de la série : les exigences que doit respecter un **fabricant** (IEC 62443-4-1 et 4-2), la façon dont on **prouve** un niveau (certification et évaluation), puis un **cas pratique complet** qui relie toutes les parties. Il se termine par un questionnaire de révision, un glossaire et la liste des sources.

:::debutant L'essentiel en quelques phrases

Les fascicules 3 et 4 disaient *« ce qu'il faut »* pour une usine. Celui-ci dit **comment on fabrique et on achète les briques** : un fabricant doit **développer** ses produits de façon sûre (4-1) et leur donner des **capacités de sécurité** vérifiables (4-2). L'acheteur compare ensuite ces capacités avec ses besoins.

:::

## Sommaire

1. IEC 62443-4-1 : le cycle de développement sécurisé
2. IEC 62443-4-2 : les exigences techniques des composants
3. Relier 3-3 et 4-2 : choisir ses composants
4. Prouver : évaluations et certifications
5. Le cadre européen : le règlement sur la cyber-résilience
6. Cas pratique complet : la ligne de conditionnement
7. Questionnaire de révision globale
8. Glossaire
9. Sources et limites

---

## 1. IEC 62443-4-1 : le cycle de développement sécurisé

### 1.1 L'idée

La partie 4-1 (2018) s'adresse aux **fournisseurs de produits**. Elle ne dit pas ce que le produit doit faire (c'est la 4-2) mais **comment l'organisation qui le fabrique doit travailler** : de la spécification à la livraison, puis à la maintenance et au retrait. On parle de **SDL** (cycle de vie de développement sécurisé).

C'est une norme de **processus** : elle ne certifie pas un produit, elle certifie que le fabricant **sait produire** de manière sûre.

### 1.2 Huit pratiques, 47 exigences

| N° | Pratique | Sigle | Exigences | En une phrase |
|---|---|---|---|---|
| 1 | Gestion de la sécurité | **SM** | 13 | Organiser les activités de sécurité tout au long du cycle |
| 2 | Spécification des exigences de sécurité | **SR** | 5 | Définir ce que le produit doit offrir en sécurité |
| 3 | Conception sécurisée | **SD** | 4 | Appliquer des principes de sécurité de l'architecture aux composants |
| 4 | Mise en œuvre sécurisée | **SI** | 2 | Écrire du code sûr et le relire |
| 5 | Vérification et validation de la sécurité | **SVV** | 5 | Tester que la sécurité fonctionne |
| 6 | Gestion des problèmes de sécurité | **DM** | 6 | Recevoir, traiter et divulguer les vulnérabilités |
| 7 | Gestion des mises à jour de sécurité | **SUM** | 5 | Livrer les correctifs à temps |
| 8 | Lignes directrices de sécurité | **SG** | 7 | Documenter le déploiement sûr pour l'utilisateur |

> **Ne pas confondre** : « SR » désigne, en 4-1, la pratique « *Security Requirements* », alors qu'en 3-3 « SR » désigne une exigence de **système** (*System Requirement*). Le contexte lève l'ambiguïté : en 4-1 on écrit « SR-3 » (avec un tiret), en 3-3 « SR 3.3 ».

### 1.3 Les 47 exigences, une par une

**Pratique 1 — Gestion de la sécurité (SM)**

| Réf. | Exigence | Idée |
|---|---|---|
| SM-1 | Processus de développement | Un processus documenté, appliqué, cohérent avec les pratiques courantes : gestion de configuration avec contrôle des changements et journal d'audit, description du produit, etc. |
| SM-2 | Identification des responsabilités | Savoir qui est responsable de chaque processus requis |
| SM-3 | Identification de l'applicabilité | Savoir à quels produits (ou parties) la norme s'applique |
| SM-4 | Expertise en sécurité | Formation et évaluation des compétences de ceux qui ont ces rôles |
| SM-5 | Délimitation du processus | Justifier par une analyse de sécurité les parties applicables à un projet |
| SM-6 | Intégrité des fichiers | Permettre à l'utilisateur de vérifier l'intégrité des exécutables et scripts livrés |
| SM-7 | Sécurité de l'environnement de développement | Protéger le produit pendant la conception, l'implémentation, le test, la livraison |
| SM-8 | Contrôle des clés privées | Protéger les clés de signature de code : ce sont les racines de confiance |
| SM-9 | Exigences pour les composants externes | Gérer les risques de la chaîne d'approvisionnement logicielle |
| SM-10 | Composants développés sur mesure par des tiers | Imposer un cycle de développement équivalent aux sous-traitants concernés |
| SM-11 | Évaluer et traiter les problèmes de sécurité | Ne pas livrer tant que les problèmes de sécurité ne sont pas traités jusqu'à clôture |
| SM-12 | Vérification du processus | S'assurer, avant livraison, que tous les processus applicables ont été réalisés et documentés |
| SM-13 | Amélioration continue | Analyser les défauts échappés sur le terrain pour améliorer le processus |

**Pratique 2 — Spécification des exigences (SR)**

| Réf. | Exigence | Idée |
|---|---|---|
| SR-1 | Contexte de sécurité du produit | Documenter l'environnement visé et les hypothèses sur lui |
| SR-2 | Modèle de menaces | Flux d'informations, frontières de confiance, processus, stockages, menaces plausibles |
| SR-3 | Exigences de sécurité du produit | Documenter les exigences de capacités : installation, exploitation, maintenance, retrait |
| SR-4 | Contenu des exigences | Périmètre et frontières, **SL-C** requis du produit |
| SR-5 | Revue des exigences | Revue approuvée, avec les disciplines concernées, en cohérence avec le modèle de menaces |

**Pratique 3 — Conception sécurisée (SD)**

| Réf. | Exigence | Idée |
|---|---|---|
| SD-1 | Principes de conception sécurisée | Documenter chaque interface, externe ou interne, physique ou logique |
| SD-2 | Conception en défense en profondeur | Plusieurs couches de défense, fondées sur le modèle de menaces |
| SD-3 | Revue de la conception de sécurité | Identifier et suivre à clôture les problèmes à chaque révision significative |
| SD-4 | Bonnes pratiques de conception | Appliquer des bonnes pratiques éprouvées |

**Pratique 4 — Mise en œuvre sécurisée (SI)**

| Réf. | Exigence | Idée |
|---|---|---|
| SI-1 | Revue de la mise en œuvre | Revoir le code pour trouver et suivre les problèmes de sécurité |
| SI-2 | Normes de codage sécurisé | Règles de codage revues régulièrement : éviter les constructions risquées et les fonctions interdites |

**Pratique 5 — Vérification et validation (SVV)**

| Réf. | Exigence | Idée |
|---|---|---|
| SVV-1 | Tests des exigences de sécurité | Tests fonctionnels, de performance, de robustesse (erreurs, entrées invalides) |
| SVV-2 | Tests de réduction des menaces | Vérifier que chaque mesure de réduction d'une menace du modèle est efficace |
| SVV-3 | Tests de vulnérabilités | Recherche de vulnérabilités connues (sources publiques) et inconnues |
| SVV-4 | Tests d'intrusion | Chercher activement à compromettre le produit |
| SVV-5 | Indépendance des testeurs | Niveau d'indépendance des testeurs par rapport aux développeurs, selon le type de test |

**Pratique 6 — Gestion des problèmes de sécurité (DM)**

| Réf. | Exigence | Idée |
|---|---|---|
| DM-1 | Réception des notifications | Accueillir les signalements internes et externes, les suivre jusqu'à clôture |
| DM-2 | Examen des problèmes | Vérifier applicabilité, vérifiabilité, menaces déclenchantes |
| DM-3 | Évaluation des problèmes | Mesurer l'impact dans le contexte réel, le contexte du produit et sa défense en profondeur |
| DM-4 | Traitement des problèmes | Corriger selon le résultat de l'évaluation et un niveau de risque résiduel défini |
| DM-5 | Divulgation | Informer les utilisateurs, avec description, score de gravité (CVSS ou équivalent) |
| DM-6 | Revue périodique du processus | Vérifier que la gestion des problèmes est complète et efficace |

**Pratique 7 — Gestion des mises à jour de sécurité (SUM)**

| Réf. | Exigence | Idée |
|---|---|---|
| SUM-1 | Qualification des mises à jour | Vérifier que le correctif résout bien la faille et sans régression |
| SUM-2 | Documentation des mises à jour | Versions concernées, impacts de l'installation |
| SUM-3 | Documentation des mises à jour des composants dépendants et du système d'exploitation | Dire si le produit est compatible avec les correctifs de ses dépendances |
| SUM-4 | Livraison | Mettre à disposition de façon à **vérifier l'authenticité** |
| SUM-5 | Livraison dans les délais | Une politique de délais, appliquée |

**Pratique 8 — Lignes directrices de sécurité (SG)**

| Réf. | Exigence | Idée |
|---|---|---|
| SG-1 | Défense en profondeur du produit | Décrire la stratégie et le rôle des fonctions de sécurité du produit |
| SG-2 | Mesures attendues de l'environnement | Dire ce que l'environnement doit fournir (réseau, physique…) |
| SG-3 | Guide de durcissement | Instructions pour installer et maintenir de façon sûre |
| SG-4 | Guide de mise au rebut sécurisée | Retirer le produit en sécurité (effacement des données…) |
| SG-5 | Guide d'exploitation sûre | Responsabilités des utilisateurs et administrateurs |
| SG-6 | Gestion des comptes | Droits requis, comptes recommandés |
| SG-7 | Revue de la documentation | Corriger erreurs et omissions des manuels |

### 1.4 Les niveaux de maturité (ML 1 à 4)

La 4-1 évalue **chaque pratique** selon un modèle de maturité à quatre niveaux, voisin de celui de la 2-4.

| Niveau | Nom | Description |
|---|---|---|
| **ML 1** | Initial | Développement souvent improvisé, peu documenté |
| **ML 2** | Géré | Le fournisseur sait conduire le développement selon des **directives écrites** |
| **ML 3** | Défini et pratiqué | Les pratiques sont **adaptées** d'un standard de l'organisation, avec adaptations documentées par famille de produits |
| **ML 4** | Amélioré | Amélioration continue pilotée par des mesures |

> **Attention.** La maturité qualifie un **processus**, pas un produit. Un fabricant ML 3 peut très bien livrer un produit au SL-C faible ; un produit SL 3 peut sortir d'un processus ML 2. Il faut les deux : un processus fiable (4-1) et des capacités du produit (4-2).

Un fabricant ne peut pas ne retenir que « les exigences qui l'arrangent » : la conformité vaut pour l'ensemble.

### 1.5 Les produits déjà sur le marché

La 4-1 **ne prévoit pas** d'exigences distinctes pour les produits anciens. Toutes s'appliquent, selon une approche **fondée sur le risque**. Pour chaque exigence, on se demande : le processus a-t-il été suivi à l'origine ? peut-il s'appliquer au produit existant ? peut-il encadrer les prochaines versions ? quels problèmes découverts faut-il corriger ?

- **Application rétroactive** (par exemple modèle de menaces, analyse statique) : on l'applique au produit existant et on **traite** les résultats, en commençant par le code à risque.
- **Application pour l'avenir** (par exemple revue de code) : appliquée au code nouveau ou modifié, plus un sous-ensemble choisi par le risque.
- **Correctifs et maintenance** (SUM-1) : les anciens correctifs sont acceptés tels quels si le processus est mis à jour pour les futurs.

### 1.6 Questions à poser à un fabricant

- Avez-vous un **modèle de menaces** pour ce produit ? À jour ?
- Qui signe votre code ? Comment protégez-vous vos **clés privées** (SM-8) ?
- Comment recevez-vous les **signalements de vulnérabilités** (DM-1) ? Politique de divulgation ?
- Quels sont vos **délais** de correction (SUM-5) ? Comment authentifier vos correctifs (SUM-4) ?
- Avez-vous un **guide de durcissement** (SG-3) ?
- Pouvez-vous fournir une **attestation d'évaluation** de votre processus ?

---

## 2. IEC 62443-4-2 : les exigences techniques des composants

### 2.1 L'idée

La partie 4-2 (2019) décrit les **capacités de sécurité d'un composant** : ce qu'il doit savoir faire pour être intégré dans un système de niveau donné. Elle suit la **même structure que la 3-3** (mêmes FR, mêmes numéros), en parlant de **CR** (*Component Requirement*) au lieu de SR.

### 2.2 Quatre types de composants

| Type | Sigle | Exemples |
|---|---|---|
| **Application logicielle** | SAR | Logiciel de supervision, d'exécution de la production, outils d'ingénierie |
| **Équipement embarqué** | EDR | Automate (PLC), RTU, équipement électronique intelligent, capteur connecté |
| **Équipement hôte** | HDR | Poste d'ingénierie, IHM, serveur sous système d'exploitation standard |
| **Équipement réseau** | NDR | Pare-feu, commutateur, routeur, passerelle |

La plupart des exigences sont **communes** (CR). Quand un type a une exigence spécifique, elle porte son préfixe, avec le même numéro : par exemple **EDR 3.14**, intégrité du processus d'amorçage.

### 2.3 Quatre contraintes communes (CCSC)

Avant les exigences, la partie 4-2 pose quatre contraintes valables pour tous les composants.

| CCSC | Contenu |
|---|---|
| **1 — Soutien des fonctions essentielles** | Le composant respecte les contraintes de la 3-3 (ne pas dégrader les fonctions essentielles) |
| **2 — Contre-mesures compensatoires** | Si une exigence ne peut être remplie sans mesure extérieure, la documentation décrit la contre-mesure à appliquer au niveau du système |
| **3 — Moindre privilège** | Le composant permet au système d'appliquer le moindre privilège : permissions granulaires, association aux rôles |
| **4 — Processus de développement** | Le composant est développé et maintenu selon la **4-1** |

### 2.4 Les exigences de composants par famille

| FR | CR | Intitulés (traduits) |
|---|---|---|
| **FR 1** | CR 1.1 à 1.14 | Identification et authentification des utilisateurs humains ; des processus et équipements ; gestion des comptes ; des identifiants ; des authentifiants ; accès sans fil ; robustesse des mots de passe ; certificats PKI ; authentification par clé publique ; retour d'information de l'authentifiant ; tentatives infructueuses ; notification d'utilisation ; accès par réseau non sûr ; **CR 1.14 authentification par clé symétrique** |
| **FR 2** | CR 2.1 à 2.13 | Autorisations ; sans fil ; appareils portables ; code mobile ; verrouillage de session ; fermeture à distance ; sessions simultanées ; événements auditables ; capacité des journaux ; défaillances d'audit ; horodatage ; non-répudiation ; **CR 2.13 interfaces physiques de diagnostic et d'essai** |
| **FR 3** | CR 3.1 à 3.14 | Intégrité des communications ; protection contre le code malveillant ; vérification des fonctions de sécurité ; intégrité des logiciels et informations ; validation des entrées ; sortie déterministe ; traitement des erreurs ; intégrité des sessions ; protection des journaux ; **CR 3.10 prise en charge des mises à jour ; 3.11 résistance à l'effraction physique et détection ; 3.12 racines de confiance du fournisseur ; 3.13 racines de confiance du propriétaire ; 3.14 intégrité du processus d'amorçage** |
| **FR 4** | CR 4.1 à 4.3 | Confidentialité ; persistance ; cryptographie |
| **FR 5** | CR 5.1 à 5.4 | Segmentation ; protection des frontières ; communications interpersonnelles ; partitionnement |
| **FR 6** | CR 6.1 à 6.2 | Accessibilité du journal ; surveillance continue |
| **FR 7** | CR 7.1 à 7.8 | Déni de service ; gestion des ressources ; sauvegarde ; reprise ; alimentation de secours ; paramètres de configuration ; fonctionnalités minimales ; inventaire |

Au total, **58 CR communes** (14 + 13 + 14 + 3 + 4 + 2 + 8), auxquelles s'ajoutent les exigences spécifiques par type.

### 2.5 Les exigences propres à chaque type

| Type | Exigences spécifiques |
|---|---|
| **SAR** (logiciel) | SAR 2.4 code mobile ; SAR 3.2 protection contre le code malveillant |
| **EDR** (embarqué) | EDR 2.4 code mobile ; **2.13 interfaces de diagnostic physiques** ; 3.2 code malveillant ; **3.10 mises à jour** ; **3.11 effraction physique** ; **3.12–3.13 racines de confiance** ; **3.14 amorçage** |
| **HDR** (hôte) | Mêmes numéros que les EDR |
| **NDR** (réseau) | NDR 1.6 sans fil ; 1.13 réseaux non sûrs ; 2.4, 2.13, 3.2, 3.10 à 3.14 ; **5.2 protection des frontières de zone ; 5.3 communications interpersonnelles** |

### 2.6 Les exigences propres aux composants : explication

**CR 2.13 — Interfaces physiques de diagnostic et d'essai.** Un équipement embarqué a souvent des ports de débogage (série, JTAG, USB). Cette exigence demande de les **protéger** (désactiver, authentifier, journaliser), parce qu'ils donnent un accès très puissant à qui a un accès physique.

**CR 3.10 — Prise en charge des mises à jour.** Le composant doit pouvoir être mis à jour de façon **authentifiée** : signature du micrologiciel, vérification avant installation, retour arrière possible. Sans cela, impossible de corriger une faille de manière sûre.

**CR 3.11 — Résistance à l'effraction physique et détection.** Joints, boîtiers, détecteurs d'ouverture : on décourage et on détecte l'accès physique non autorisé.

**CR 3.12 et 3.13 — Racines de confiance.** Le fournisseur installe dans le produit des **racines de confiance** (clés, certificats) qui servent à vérifier ses signatures ; le **propriétaire** doit pouvoir installer **les siennes** pour ne pas dépendre de celles d'usine.

**CR 3.14 — Intégrité du processus d'amorçage.** Du démarrage de base jusqu'au système, chaque étape vérifie la suivante : une altération du logiciel de démarrage est détectée.

**NDR 5.2 — Protection des frontières de zone.** Un équipement réseau qui fait office de frontière doit offrir un **filtrage** (pare-feu avec état, inspection de protocoles industriels) permettant d'appliquer les conduits de la 3-2.

### 2.7 Lire un niveau SL-C de composant

Comme en 3-3, chaque CR a une version de base et des renforcements (RE), et un composant déclare un **SL-C par FR**. Un composant peut avoir un SL-C de 2 pour FR 1 et de 1 pour FR 4. La **fiche de sécurité** du produit (parfois « *security guide* ») doit indiquer ces valeurs, **les hypothèses** (réglages requis) et **les mesures compensatoires** à prévoir.

---

## 3. Relier 3-3 et 4-2 : choisir ses composants

### 3.1 La mécanique

| Étape | Qui | Résultat |
|---|---|---|
| 1. Fixer le SL-T par zone et par FR | Propriétaire / intégrateur (3-2) | Vecteur de niveaux cibles |
| 2. Demander le SL-C des composants | Intégrateur (4-2) | Fiches de sécurité, certificats |
| 3. Repérer les écarts | Intégrateur | Tableau SL-T / SL-C par zone et FR |
| 4. Compenser | Intégrateur | Mesures compensatoires documentées (SR, CCSC 2) |
| 5. Vérifier | Intégrateur / propriétaire | Essais en usine et sur site : on mesure le **SL-A** |
| 6. Maintenir | Propriétaire | Suivi du SL-A dans le temps (correctifs, dérives) |

### 3.2 Les règles à retenir

- Le **SL-C d'un système** (3-3) est une **combinaison** des capacités de ses composants et des contre-mesures. Un composant de SL-C faible n'empêche pas forcément un système de SL-C plus élevé, **si** on compense au niveau du système.
- **Un certificat de composant n'est pas un certificat de système.** Il donne une capacité, pas le niveau atteint.
- **Un composant certifié peut être mal intégré** : mots de passe par défaut conservés, ports ouverts, segmentation absente.
- Les composants **sans** documentation de sécurité sont des **risques acceptés** par défaut : à consigner.

---

## 4. Prouver : évaluations et certifications

### 4.1 Ce que l'on peut certifier

| Objet | Partie visée | Question à laquelle répond la certification |
|---|---|---|
| **Organisation de développement** | 4-1 | « Le fabricant développe-t-il de façon sûre ? » |
| **Composant** | 4-2 (et 4-1) | « Ce produit offre-t-il les capacités annoncées ? » |
| **Système** | 3-3 (et 4-1, 2-4 selon schéma) | « Ce système offre-t-il les capacités annoncées ? » |
| **Prestataire de services** | 2-4 (évaluation selon 6-1) | « Ce prestataire a-t-il les capacités et la maturité annoncées ? » |

Une **usine** n'est pas certifiée « IEC 62443 » comme un tout ; on **évalue** son programme de sécurité et ses niveaux atteints, mais le vocabulaire courant doit rester précis.

### 4.2 Les schémas existants

- **IECEE CB Scheme** : cadre multilatéral de l'IEC dans lequel un rapport d'essai d'un laboratoire accrédité peut servir à obtenir des reconnaissances nationales.
- **ISASecure** (ISA Security Compliance Institute) : programmes de certification pour les **systèmes** (SSA), les **composants** (CSA, ICSA pour l'IoT industriel), les **organismes de développement** (SDLA) ; un programme pour les **systèmes en exploitation** (ACSSA) annoncé en 2023. L'ancien programme d'évaluation des équipements embarqués (EDSA) a été arrêté après 2018.
- Les organismes d'évaluation sont **accrédités** (normes ISO/IEC 17011 pour l'accréditation, ISO/IEC 17020, 17025 ou 17065 pour les organismes).

Dans la bibliothèque de l'auteur figurent deux documents du programme ISASecure : **SSA-300** (exigences de certification) et **SSA-311** (évaluation de la sécurité fonctionnelle d'un système). Le module WerbIEC62443 rattache chaque exigence à son identifiant de la SSA-311.

### 4.3 Les étapes types d'une certification de composant

(Ordres de grandeur issus de pages publiques ; à confirmer avec l'organisme.)

1. **Pré-demande** : auto-évaluation contre les CR, définition du périmètre.
2. **Demande** auprès d'un organisme accrédité.
3. **Revue documentaire** : cible de sécurité, modèle de menaces, architecture, guide de sécurité.
4. **Évaluation des vulnérabilités** : analyse par couches, balayages, tests d'intrusion.
5. **Tests de robustesse des communications** : fuzzing des protocoles, paquets malformés, résistance au déni de service.
6. **Décision** et délivrance du certificat.
7. **Surveillance** annuelle, renouvellement périodique.

### 4.4 Utiliser les certificats dans un achat

- Exiger le **numéro du certificat**, sa **portée** (quel produit, quelle version, quel SL-C par FR), sa **date**.
- Vérifier que la **version livrée** est celle certifiée (le certificat peut ne couvrir qu'un micrologiciel donné).
- Rapprocher le SL-C du **SL-T** de la zone où le produit sera placé.
- Exiger la **fiche de sécurité** et les réglages nécessaires.
- Prévoir dans le contrat la **maintenance de la conformité** (correctifs, fin de support annoncée).

---

## 5. Le cadre européen : le règlement sur la cyber-résilience

Le règlement européen sur la **cyber-résilience** (*Cyber Resilience Act*, CRA) impose des exigences de sécurité aux **produits comportant des éléments numériques** mis sur le marché de l'Union. Des parties de l'IEC 62443 sont en cours d'adaptation en **normes européennes harmonisées** ; une analyse du centre commun de recherche (JRC) et de l'ENISA a relevé des points forts (développement sécurisé, gestion des correctifs) et une portée limitée à l'automatisation industrielle.

**Ce que cela change pour vous** : si vous fabriquez ou intégrez des produits, la 4-1 (processus) et la 4-2 (capacités) deviennent des **références utiles** pour démontrer votre conformité ; si vous les achetez, le marquage CE de conformité au règlement s'ajoutera aux certificats volontaires de la série.

Le référentiel CRA est détaillé dans WerbReferentiels, avec sa correspondance vers l'IEC 62443.

---

## 6. Cas pratique complet : la ligne de conditionnement

On reprend le cas fil rouge du [fascicule 3](7-Approfondi_3_Analyser_les_risques_zones_et_conduits.md). La ligne de conditionnement L2 de l'usine de Lyon (fictive) a sept zones, sept conduits et des SL-T par FR.

### 6.1 Étape 1 — Cadrage et gouvernance (2-1)

| Action | Responsable | Preuve |
|---|---|---|
| Mandat de la direction et périmètre | Directrice d'usine | Note signée |
| Nommer un responsable de la sécurité OT et un comité IT/OT | Directrice d'usine | Lettre de mission |
| Fixer le **risque tolérable** | Direction, RSSI | Matrice de risques approuvée |
| Politique d'accès distant, de supports amovibles, de comptes | RSSI | Politiques approuvées |

### 6.2 Étape 2 — Analyse de risques (3-2)

Voir fascicule 3 : SUC, évaluation initiale, zones et conduits, SL-T, scénarios, CRS, approbation.

### 6.3 Étape 3 — Exigences techniques par zone (3-3)

Extrait de la **matrice de conformité** pour la zone **Z4 — Contrôle-commande** (SL-T : FR 1 = 2, FR 2 = 2, FR 3 = 3, FR 4 = 1, FR 5 = 3, FR 6 = 2, FR 7 = 3).

| Exigence | Niveau requis | Réalisé par | Statut | Preuve |
|---|---|---|---|---|
| SR 1.1 identification et authentification des humains (avec RE 1) | SL 2 | Comptes nominatifs sur le serveur d'authentification, automates en mode « rôles » | **Conforme** | Liste des comptes, capture de configuration |
| SR 1.2 identification des équipements | SL 2 | Certificats sur les passerelles ; automates anciens non compatibles | **Écart** → mesure compensatoire (conduit filtré) | Schéma, règles du pare-feu |
| SR 2.1 autorisations par rôles (avec RE 1, RE 2) | SL 2 | Rôles opérateur / régleur / automaticien | **Conforme** | Matrice rôles-droits |
| SR 3.4 intégrité des logiciels (RE 1 : notification) | SL 3 | Empreintes des programmes d'automates + alerte | **En cours** | Plan d'action 14 |
| SR 5.1 segmentation (RE 1, RE 2) | SL 3 | Réseau physique dédié aux automates | **Conforme** | Schéma réseau |
| SR 5.2 frontières de zone (RE 1 : refus par défaut) | SL 3 | Pare-feu industriel, règles minimales | **Conforme** | Export des règles |
| SR 6.2 surveillance continue | SL 2 | Sonde passive sur le réseau de supervision | **En cours** | Devis |
| SR 7.3 sauvegarde (RE 1 vérification) | SL 3 | Sauvegarde automatique des programmes, test de restauration semestriel | **Conforme** | Compte rendu de test |
| SR 7.7 fonctionnalités minimales | SL 3 | Désactivation des services web des automates | **Conforme** | Rapport de configuration |

### 6.4 Étape 4 — Composants (4-2) et fabricant (4-1)

| Composant | Zone | SL-C annoncé (FR 1/2/3/5) | SL-T requis | Écart | Décision |
|---|---|---|---|---|---|
| Automate principal (nouveau) | Z4 | 2 / 2 / 3 / 3 | 2 / 2 / 3 / 3 | Aucun | Retenu |
| Automates d'îlot (anciens) | Z4 | 1 / 1 / 1 / — | 2 / 2 / 3 / 3 | FR 1, 2, 3 | Compenser : conduit filtré, supports interdits, surveillance |
| Pare-feu industriel | C2, C5 | — / — / 2 / 3 | — / — / 2 / 3 | Aucun | Retenu |
| Poste d'ingénierie | Z3 | 2 / 2 / 2 / 2 | 2 / 2 / 2 / 2 | Aucun | Retenu |

On demande aussi au fabricant de l'automate principal : certificat de processus (4-1) et fiche de sécurité (SG-3, SG-5).

### 6.5 Étape 5 — Prestataires (2-4)

Le constructeur de la ligne assure la télémaintenance. Le cahier des charges reprend les domaines **SP.07 accès distants**, **SP.09 comptes**, **SP.10 logiciels malveillants**, **SP.11 correctifs**, **SP.12 sauvegarde**. Le prestataire doit répondre pour chacun, avec son niveau de maturité (ML 3 minimum pour SP.07 et SP.09) et ses preuves.

### 6.6 Étape 6 — Exploitation (2-1, 2-3)

- **Correctifs** : inventaire des équipements pouvant être mis à jour ; trimestre : mise à jour des états (installé, autorisé, effectif, publié) ; fenêtre d'arrêt annuelle.
- **Revue des comptes** : chaque trimestre.
- **Test de restauration** : chaque semestre.
- **Incident** : procédure écrite, exercice annuel.
- **Revue du risque** : à chaque changement, au moins annuelle ; revue du SL-A.

### 6.7 Étape 7 — Vérification

| Contrôle | Fréquence | Responsable |
|---|---|---|
| Écarts entre SL-T et SL-A par zone | Annuelle | RSSI OT |
| Audit des prestataires (SP.07, SP.09) | Annuelle | Achats / RSSI |
| Revue des règles de pare-feu | Semestrielle | Réseau |
| Test de restauration | Semestriel | Exploitation |
| Revue de la CRS | À chaque changement | Propriétaire |

### 6.8 Feuille de route type sur douze mois

| Mois | Objectifs |
|---|---|
| 1 – 2 | Mandat, périmètre, inventaire, schéma réseau, risque tolérable |
| 3 – 4 | Évaluation initiale, zones et conduits, SL-T, CRS (approbation) |
| 5 – 6 | Actions rapides : comptes nominatifs, mots de passe d'usine, supports amovibles, accès distants |
| 7 – 9 | Segmentation, pare-feu de zone, sauvegardes testées, surveillance |
| 10 – 11 | Cahier des charges des prestataires, plan de correctifs |
| 12 | Premier audit interne, mesure du SL-A, revue de direction |

Les modules de WerbSMSI accompagnent ce parcours : **WerbGouvernance** (programme, politiques, revue de direction), **WerbIEC62443** (zones, conduits, SL-T, exigences, plan de traitement), **WerbExploitation** (inventaires, correctifs, comptes, sauvegardes), **WerbPresta** (cahier d'exigences et suivi des prestataires), **WerbReferentiels** (textes et correspondances).

---

## 7. Questionnaire de révision globale

1. Citez les quatre acteurs que distingue la série.
2. Pourquoi la disponibilité passe-t-elle en premier en OT ?
3. Quelles sont les sept étapes de la méthode de la 3-2 ?
4. Qu'est-ce qu'un SL-T, un SL-C, un SL-A ?
5. Quelle est la différence entre SR et CR ?
6. Citez trois familles d'exigences fondamentales et une exigence de chacune.
7. Qu'est-ce qu'une mesure compensatoire ? Qui l'approuve ?
8. À quoi sert la 4-1 ? Qu'est-ce qu'elle ne certifie pas ?
9. Que veut dire ML 3 pour un prestataire ?
10. Pourquoi un certificat de composant ne prouve-t-il pas le niveau d'un système ?
11. Citez trois points d'une politique d'accès distant à demander à un prestataire.
12. Quels événements doivent déclencher une nouvelle analyse de risques ?

:::debutant Réponses

1. Propriétaire d'actifs, intégrateur de systèmes, prestataire de services, fournisseur de produits.
2. Parce qu'une machine à l'arrêt a des conséquences physiques et économiques immédiates ; l'intégrité vient ensuite, la confidentialité souvent en dernier.
3. ZCR 1 : SUC ; 2 : risque initial ; 3 : zones et conduits ; 4 : comparaison au risque tolérable ; 5 : analyse détaillée ; 6 : exigences ; 7 : approbation.
4. Cible (voulu), capacité (ce que le produit sait faire), atteint (obtenu réellement).
5. SR : exigence du **système** (3-3) ; CR : exigence du **composant** (4-2). Même numérotation par FR.
6. Par exemple FR 1 : SR 1.1 ; FR 5 : SR 5.2 ; FR 7 : SR 7.3.
7. Une mesure qui réduit le risque quand l'exigence ne peut pas être satisfaite directement ; elle est documentée, et le **propriétaire** accepte le risque résiduel.
8. À organiser le **processus de développement sécurisé** du fabricant ; elle ne certifie pas les **capacités** d'un produit (c'est le rôle de la 4-2).
9. Que le service a été **pratiqué** au moins une fois conformément à une procédure écrite et que le personnel est formé.
10. Parce qu'il donne une **capacité**, pas le niveau **atteint** après intégration, configuration et exploitation.
11. Approbation de chaque connexion, authentification multifacteur, session enregistrée et fermée à l'inactivité, comptes nominatifs, retrait des accès en fin de mission.
12. Nouveau conduit ou fournisseur, changement d'architecture ou de procédé, évolution de la menace ou de la réglementation, incident, revue périodique.

:::

---

## 8. Glossaire

| Terme | Définition |
|---|---|
| **Actif** | Ce qui a de la valeur et doit être protégé |
| **Authentifiant** | Secret ou jeton qui prouve l'identité (mot de passe, clé, certificat) |
| **BR / RE** | Exigence de base / renforcement d'exigence |
| **BPCS** | Système de contrôle de base du procédé |
| **CCSC** | Contraintes communes de sécurité des composants (4-2) |
| **Conduit** | Regroupement de canaux de communication partageant les mêmes exigences |
| **Contre-mesure compensatoire** | Mesure de remplacement quand l'exigence ne peut pas être satisfaite directement |
| **CR** | Exigence de composant (4-2) |
| **CRS** | Spécification des exigences de cybersécurité (3-2) |
| **CSMS** | Système de gestion de la cybersécurité (2-1:2010) |
| **DCS** | Système de contrôle distribué |
| **Défense en profondeur** | Superposition de contre-mesures indépendantes |
| **EDR / HDR / NDR / SAR** | Exigences d'équipement embarqué / hôte / réseau / application logicielle |
| **FR** | Exigence fondamentale (7) |
| **Fonction essentielle** | Fonction nécessaire à la santé, la sécurité, l'environnement et la disponibilité |
| **IACS** | Système d'automatisation et de contrôle industriels |
| **IHM** | Interface homme-machine |
| **Intégrateur** | Organisation qui conçoit, assemble et met en service une solution |
| **ML** | Niveau de maturité (1 à 4) |
| **OT** | Technologies opérationnelles |
| **PLC / automate** | Automate programmable industriel |
| **Propriétaire d'actifs** | Exploitant de l'installation |
| **Purdue (modèle)** | Modèle en niveaux d'architecture d'une usine (du terrain à l'entreprise) |
| **Risque résiduel** | Risque restant après les contre-mesures |
| **Risque tolérable** | Risque que l'organisation accepte de supporter |
| **SCADA** | Système de supervision et d'acquisition de données |
| **SDL** | Cycle de développement sécurisé |
| **SIF / SIS** | Fonction instrumentée de sécurité / système instrumenté de sécurité |
| **SL** | Niveau de sécurité (1 à 4) |
| **SL-T / SL-C / SL-A** | Niveau cible / de capacité / atteint |
| **SPE** | Élément de programme de sécurité (2-1:2024) |
| **SR** | Exigence système (3-3) ; en 4-1 : spécification des exigences de sécurité |
| **SUC** | Système étudié |
| **Vecteur de niveaux** | Les sept valeurs SL d'une zone, une par FR |
| **Zone** | Regroupement d'actifs partageant les mêmes exigences |
| **ZCR** | Exigence relative aux zones et conduits (3-2) |

---

## 9. Sources et limites

### 9.1 Textes des normes consultés

- IEC TS 62443-1-1:2009, *Terminologie, concepts et modèles*.
- IEC 62443-2-1:2010, *Établissement d'un programme de cybersécurité pour les IACS* (anglais et français).
- IEC TR 62443-2-3:2015, *Gestion des correctifs dans l'environnement IACS*.
- IEC 62443-2-4:2015+AMD1:2017, *Exigences de sécurité pour les prestataires de services*.
- IEC TR 62443-3-1:2009, *Technologies de sécurité pour les IACS*.
- IEC 62443-3-2:2020, *Évaluation des risques de sécurité pour la conception d'un système*.
- IEC 62443-3-3:2013 (et corrigendum 1), *Exigences de sécurité du système et niveaux de sécurité*.
- IEC 62443-4-1:2018, *Exigences du cycle de vie de développement sécurisé des produits*.
- IEC 62443-4-2:2019, *Exigences techniques de sécurité pour les composants*.
- ISASecure SSA-300 et SSA-311 (documents de la bibliothèque de l'auteur, parcourus pour le vocabulaire de certification).

### 9.2 Sources publiques

- ISA — [La série ISA/IEC 62443](https://www.isa.org/standards-and-publications/isa-standards/isa-iec-62443-series-of-standards) : liste des parties, publics visés.
- IEC — [Fiche IEC 62443-3-2:2020](https://webstore.iec.ch/en/publication/30727) ; [fiche IEC TS 62443-1-5:2023](https://webstore.iec.ch/en/publication/67461) ; [aperçu de l'IEC 62443-2-1:2024](https://webstore.iec.ch/en/iec_catalog/product/preview/?id=L3B1Yi9wZGYvcHJldmlldy9pbmZvX2llYzYyNDQzLTItMXtlZDIuMH1iLnBkZg%3D%3D).
- Wikipédia — [IEC 62443](https://en.wikipedia.org/wiki/IEC_62443) : parties, états, schémas de certification, relations avec d'autres normes.
- Industrial Cyber — [Publication de l'IEC 62443-2-1:2024](https://industrialcyber.co/isa-iec-62443/iec-publishes-iec-62443-2-12024-setting-security-standards-for-industrial-automation-and-control-systems/).
- Synthèses techniques publiques sur les exigences : [3-3](https://teeptrak.com/en/iec-62443-3-3-system-requirements-2026/), [4-1](https://craci.com/iec-62443-4-1), [4-2](https://teeptrak.com/en/iec-62443-4-2-component-requirements-2026/), [niveaux de sécurité](https://iec62443.au/security-levels.html), [2-4](https://www.aebok.net/cybersecurity/iec-62443-2-4-service-provider-requirements), [correctifs](https://www.aebok.net/cybersecurity/iec-62443-2-3-patch-management), [exida — produits existants](https://www.exida.com/blog/risky-business-iec-62443-and-legacy-products).
- ANSSI — [La cybersécurité des systèmes industriels](https://messervices.cyber.gouv.fr/guides/la-cybersecurite-des-systemes-industriels) et [mesures détaillées](https://messervices.cyber.gouv.fr/guides/la-cybersecurite-des-systemes-industriels-mesures-detaillees).

### 9.3 Limites de ce guide

- Il **explique et reformule** ; il ne remplace pas la norme. Pour un contrat, un audit ou une certification, utilisez la **version officielle** dans l'édition qui s'applique.
- Les correspondances de niveaux (« à partir de SL n ») et le comptage du fascicule 4 ont été **relevés dans les textes consultés** ; ils doivent être **revérifiés** sur l'édition en vigueur avant tout usage contractuel.
- Les éditions **récentes** (2-1:2024, 2-4 édition 2.0, 6-1, 1-5, 2-2) sont décrites **à partir de sources publiques** : leurs textes complets n'ont pas été consultés. Le détail doit être confirmé auprès de l'IEC ou de l'ISA.
- Les chiffres de durée et de coût de certification, les exemples de produits et de fournisseurs cités par des sites tiers ne sont **pas repris** ici comme références ; ils varient et se négocient.
- Les cas, noms et valeurs de l'**usine fictive** sont des exemples pédagogiques.

Retour au [fascicule 1](5-Approfondi_1_Comprendre_les_enjeux_et_la_serie.md).
