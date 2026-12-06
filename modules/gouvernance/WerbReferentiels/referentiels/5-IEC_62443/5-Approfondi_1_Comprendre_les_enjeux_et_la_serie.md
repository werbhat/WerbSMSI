<!-- WerbReferentiels – Développé par @WerbHat -->
# Les enjeux de l'IEC 62443

**Fascicule 1 sur 5** du guide approfondi. Il s'adresse à quelqu'un qui n'a jamais ouvert une norme de cybersécurité industrielle et qui doit, à la fin de la lecture, comprendre **pourquoi** l'IEC 62443 existe, **comment** elle est organisée et **quelles idées** reviennent dans toutes ses parties.

:::debutant L'essentiel en quelques phrases

Une usine n'est pas un bureau. Quand un ordinateur de bureau tombe en panne, on perd du temps. Quand un automate de production est détourné, on peut casser une machine, polluer, blesser quelqu'un. L'IEC 62443 est la boîte à outils internationale pour **éviter cela** : elle dit qui doit faire quoi (propriétaire de l'installation, intégrateur, fabricant), comment découper l'installation en **zones** protégées, et quel **niveau de protection** viser pour chaque zone.

:::

## Sommaire

1. Comment lire ce guide
2. Pourquoi la cybersécurité industrielle est différente
3. Le vocabulaire minimum
4. La série IEC 62443 : plan d'ensemble
5. Qui doit lire quoi : les rôles
6. Les concepts de la partie 1-1
7. Les idées reçues à corriger
8. Pour vérifier que vous avez compris

---

## 1. Comment lire ce guide

### Les cinq fascicules

| Fascicule | Contenu | Parties de la série |
|---|---|---|
| **1 — ce fascicule** | Enjeux, vocabulaire, plan de la série, concepts de base | 1-1 |
| [2 — Programme de sécurité et prestataires](6-Approfondi_2_Programme_de_securite_et_prestataires.md) | Gouverner la sécurité, gérer les correctifs, encadrer les prestataires, panorama des technologies | 2-1, 2-3, 2-4, 3-1 |
| [3 — Analyser les risques : zones et conduits](7-Approfondi_3_Analyser_les_risques_zones_et_conduits.md) | La méthode complète, étape par étape | 3-2 |
| [4 — Les exigences techniques du système](8-Approfondi_4_Exigences_du_systeme.md) | Les 7 exigences fondamentales et les 51 exigences système, une par une | 3-3 |
| [5 — Produits, certification et cas pratique](9-Approfondi_5_Produits_certification_et_cas_pratique.md) | Développement sécurisé, exigences des composants, certifications, exemple complet, exercices, glossaire | 4-1, 4-2 |

Ce guide **complète** le [guide général](1-Guide_IEC_62443.md), la [checklist d'audit](2-checklist_audit_iec62443.md), le [plan de mise en œuvre](3-plan_de_mise_en_oeuvre_iec62443.md) et les [modèles et registres](4-modeles_et_registres_iec62443.md) : ceux-ci vous donnent la démarche et les outils, celui-ci vous donne la **compréhension détaillée de chaque partie de la norme**.

### Trois parcours de lecture

| Votre objectif | Durée | Lire |
|---|---|---|
| Comprendre l'essentiel pour dialoguer avec un automaticien ou un prestataire | 45 min | Ce fascicule, puis les encadrés « En termes simples » des autres |
| Piloter un projet de conformité (RSSI, chef de projet) | 3 à 4 h | Fascicules 1, 2 et 3 en entier, puis le cas pratique du fascicule 5 |
| Spécifier, acheter ou auditer (intégrateur, achats, auditeur) | 1 jour | Les cinq fascicules, avec les tableaux de référence du fascicule 4 à portée de main |

### Les niveaux de lecture

Le lecteur d'aide de WerbSMSI propose trois niveaux (choix en haut de la page) :

- **🌱 Découverte** : les encadrés « En termes simples » sont ouverts ;
- **🧭 Pratique** : les encadrés « Aller plus loin » sont ouverts ;
- **🛡️ Expert** : les encadrés « Pour les experts » sont ouverts aussi.

Le texte de base se lit sans ouvrir aucun encadré ; les encadrés servent à descendre d'un cran dans la simplicité (Découverte) ou dans la précision (Expert).

### D'où viennent les informations

Ce guide s'appuie sur :

1. **les textes des normes** : IEC 62443-1-1:2009, IEC 62443-2-1:2010, IEC TR 62443-2-3:2015, IEC 62443-2-4:2015+AMD1:2017, IEC TR 62443-3-1:2009, IEC 62443-3-2:2020, IEC 62443-3-3:2013, IEC 62443-4-1:2018 et IEC 62443-4-2:2019, consultés dans la bibliothèque documentaire de l'auteur ;
2. **des sources publiques** : pages de l'ISA et de l'IEC, de l'ANSSI, articles de synthèse et guides techniques (liste en fin de fascicule 5) ;
3. **le savoir-faire de l'auteur** pour la pédagogie (exemples, comparaisons, ordre d'apprentissage).

> **Important.** Les normes IEC sont protégées par le droit d'auteur. Ce guide **reformule** et **explique** ; il ne reproduit pas le texte des exigences. Pour une décision contractuelle, une certification ou un audit, il faut **la version officielle** de la norme, dans l'édition qui s'applique. Les parties de la série évoluent séparément : citez toujours la partie **et** son édition (par exemple « IEC 62443-3-3:2013 »).

Les références du type *(3-3, 5.3)* renvoient à la partie de la norme et au numéro de chapitre.

---

## 2. Pourquoi la cybersécurité industrielle est différente

### 2.1 Ce que l'on protège

Dans une entreprise, on distingue deux mondes :

- **l'informatique de gestion (IT)** : messagerie, comptabilité, serveurs de fichiers, postes de bureau ;
- **l'informatique industrielle (OT, pour *Operational Technology*)** : automates, variateurs, capteurs, supervision, tout ce qui **commande des machines et des procédés physiques**.

L'IEC 62443 traite l'OT. Son nom de référence est **IACS** (*Industrial Automation and Control System*, « système d'automatisation et de contrôle industriels ») : l'ensemble des personnes, procédures, matériels et logiciels qui exploitent ou influencent l'exploitation sûre d'un procédé industriel. Vous croiserez aussi les termes ICS et SCADA (voir le vocabulaire plus bas).

### 2.2 Les priorités sont inversées

La partie 1-1 le dit clairement *(1-1, 5.2)* : en informatique de gestion, on protège d'abord la **confidentialité** (qui lit quoi), puis l'**intégrité**, puis la **disponibilité**. Dans un système de contrôle industriel, l'ordre usuel est **inversé** : la **disponibilité** passe en premier (la machine doit continuer à tourner), puis l'**intégrité** (la commande ne doit pas être falsifiée), la confidentialité venant souvent en dernier, car les données brutes d'un procédé ont peu de valeur hors contexte.

| Priorité | Informatique de gestion | Système industriel |
|---|---|---|
| 1 | Confidentialité | Disponibilité |
| 2 | Intégrité | Intégrité |
| 3 | Disponibilité | Confidentialité |

La norme nuance : selon l'installation, l'intégrité peut passer devant, et dans certains cas les priorités se renversent complètement. Ce qu'il faut retenir : **on ne copie pas les réflexes de l'IT**. Redémarrer un serveur de nuit est banal ; redémarrer un automate qui pilote un four ne l'est pas.

:::debutant Un exemple concret

Un antivirus qui lance une analyse complète à 14 h sur un poste de bureau ralentit la machine. Le même antivirus sur un poste de supervision peut retarder l'affichage d'une alarme de quelques secondes, et c'est trop. En OT, **toute mesure de sécurité doit être testée pour ne pas gêner le fonctionnement**. La partie 3-3 en fait une règle explicite (voir fascicule 4, « fonctions essentielles »).

:::

### 2.3 Les contraintes propres à l'industrie

Les parties 1-1 et 3-1 détaillent les particularités, qu'on peut résumer ainsi :

- **temps de réponse** très courts (de l'ordre de la milliseconde pour certaines boucles de contrôle, là où un système de gestion tolère des secondes) ;
- **durée de vie très longue** des équipements : plusieurs décennies n'est pas rare, alors qu'un poste de bureau est renouvelé en quelques années ;
- **systèmes difficiles à arrêter** : un arrêt se planifie à l'avance, parfois une fois par an ;
- **correctifs rarement applicables tels quels** : il faut l'accord du fabricant, des tests, une fenêtre d'arrêt ;
- **protocoles historiques sans sécurité** : conçus à l'époque de réseaux isolés, ils n'authentifient pas leurs interlocuteurs ;
- **conséquences physiques** : sécurité des personnes, environnement, qualité du produit, destruction d'équipements ;
- **des acteurs multiples** : le propriétaire de l'installation, le constructeur de la machine, l'intégrateur qui l'a mise en service, le prestataire qui la maintient à distance.

### 2.4 Pourquoi une norme dédiée

Parce que ni l'ISO/IEC 27001 (le système de management de la sécurité de l'information) ni les guides IT ne répondent à ces questions : *comment découper une usine en zones ? quel niveau de protection pour un automate de sécurité ? que doit prouver un fabricant d'automates ? que doit contractualiser un exploitant avec son intégrateur ?* L'IEC 62443 y répond, et elle est conçue pour **coexister** avec l'ISO/IEC 27001 plutôt que la remplacer. La partie 2-1 dans son édition 2010 comporte d'ailleurs un chapitre sur ses relations avec l'ISO/IEC 27001, et l'édition 2024 supprime les exigences qui font doublon avec un système de management de la sécurité de l'information.

:::plus Quelques exemples publics largement documentés

Les attaques sur systèmes industriels ne sont plus théoriques. Parmi les cas connus : le ver **Stuxnet** (découvert en 2010), qui a modifié le comportement d'automates ; les coupures d'électricité en **Ukraine** (décembre 2015 puis 2016) ; le logiciel **Triton/Trisis** (2017), conçu pour atteindre des automates de sécurité d'un site pétrochimique. Ces exemples sont largement analysés par les agences de cybersécurité ; ils illustrent trois leçons que l'IEC 62443 formalise : séparer les réseaux (zones et conduits), protéger les accès distants et les comptes, et traiter les systèmes de sécurité fonctionnelle à part.

(Ces exemples ne proviennent pas des normes : ils sont donnés pour situer les enjeux. Consultez les publications de l'ANSSI, du CISA ou de l'ENISA pour les analyses détaillées.)

:::

---

## 3. Le vocabulaire minimum

Ce tableau suffit pour comprendre le reste. Le glossaire complet est à la fin du fascicule 5.

| Terme | Sens | À retenir |
|---|---|---|
| **IACS** | Système d'automatisation et de contrôle industriels | Le « périmètre » de la norme |
| **OT** | Technologies opérationnelles | Le monde de l'atelier, par opposition à l'IT |
| **ICS / SCADA / DCS** | Systèmes de contrôle industriels / de supervision et d'acquisition de données / de contrôle distribué | Trois façons de commander un procédé |
| **PLC / automate** | Automate programmable industriel | Le « cerveau » d'une machine |
| **IHM / HMI** | Interface homme-machine | L'écran de l'opérateur |
| **Poste d'ingénierie** | Ordinateur sur lequel on programme les automates | Cible de choix : il peut modifier les automates |
| **SIS** | Système instrumenté de sécurité | Ce qui met le procédé en position sûre en cas de danger (arrêt d'urgence, par exemple) |
| **SIF** | Fonction instrumentée de sécurité | Une action précise du SIS |
| **Fonction essentielle** | Fonction nécessaire à la santé, à la sécurité, à l'environnement et à la disponibilité de l'équipement commandé *(3-3, 3.1.22)* | On ne doit jamais la dégrader par une mesure de sécurité sans analyse |
| **SUC** | *System under consideration* — le système étudié | Le périmètre d'une analyse de risques |
| **Zone** | Regroupement d'actifs qui partagent les mêmes exigences de sécurité | La brique de base |
| **Conduit** | Canal de communication contrôlé entre zones | Là où passent (et sont filtrés) les flux |
| **FR** | *Foundational Requirement*, exigence fondamentale | Les 7 grandes familles d'exigences |
| **SR / RE** | Exigence système / renforcement d'exigence | Le détail d'une FR pour un système (3-3) |
| **CR** | Exigence de composant | Le détail d'une FR pour un produit (4-2) |
| **SL** | *Security Level*, niveau de sécurité (1 à 4, plus un niveau 0 sans exigence) | Résistance face à un type d'attaquant |
| **SL-T / SL-C / SL-A** | Niveau cible / de capacité / atteint | Voir la section 6 |
| **ML** | *Maturity Level*, niveau de maturité (1 à 4) | Qualité d'un **processus**, pas d'un produit |
| **CSMS** | Système de gestion de la cybersécurité | Le nom donné au « programme de sécurité » dans la 2-1 de 2010 |
| **Propriétaire d'actifs** | *Asset owner*, exploitant | Celui qui possède et fait fonctionner l'installation |
| **Intégrateur** | *System integrator* | Celui qui assemble et met en service |
| **Fournisseur de produits** | *Product supplier*, fabricant | Celui qui conçoit automates, switches, logiciels |
| **Prestataire de services** | *Service provider* | Celui qui intègre ou maintient |

---

## 4. La série IEC 62443 : plan d'ensemble

![Plan d'ensemble de la série IEC 62443 : quatre familles de parties et leurs lecteurs](../5-IEC_62443/serie_62443.svg)

La série est née du comité **ISA99** de l'ISA (*International Society of Automation*) à partir de 2002, puis a été alignée avec la commission électrotechnique internationale (IEC), dont le groupe de travail TC65/WG10 la maintient. L'ISA la publie sous le nom **ANSI/ISA-62443**, l'IEC sous le nom **IEC 62443**. L'IEC la considère comme un socle « horizontal » sur lequel peuvent s'appuyer des normes sectorielles.

Elle se range en **quatre familles**, numérotées par le premier chiffre :

| Famille | Idée | Parties |
|---|---|---|
| **1 — Généralités** | Le vocabulaire, les concepts, les modèles | 1-1, 1-5 |
| **2 — Politiques et procédures** | Comment une **organisation** gère la sécurité de ses installations | 2-1, 2-2, 2-3, 2-4 |
| **3 — Système** | Comment **analyser les risques** et **concevoir** un système sûr | 3-1, 3-2, 3-3 |
| **4 — Composants** | Ce que doit respecter un **produit** et son **fabricant** | 4-1, 4-2 |

### Les parties et leur état

| Partie | Titre | Nature et édition de référence | Remarque |
|---|---|---|---|
| **1-1** | Terminologie, concepts et modèles | Spécification technique, 2009 | Base conceptuelle, encore valable pour comprendre |
| **1-5** | Schéma des profils de sécurité | Spécification technique, 2023 | Regroupe des exigences en « profils » pour un secteur |
| **2-1** | Exigences du programme de sécurité du propriétaire d'actifs | **Édition 2.0 : 2024** (édition 2010 : ancienne) | Réécriture complète en 2024 |
| **2-2** | Dispositif de protection de la sécurité de l'IACS | Rapport technique (ISA : 2025) | Récent, guide de mise en œuvre de la 2-1 |
| **2-3** | Gestion des correctifs | Rapport technique, 2015 | Pas certifiable, guide pratique |
| **2-4** | Exigences pour les prestataires de services | 2015 + amendement 2017 ; **édition 2.0 : 2023** (ANSI/ISA : 2018) | Évaluation décrite dans la 6-1 |
| **3-1** | Technologies de sécurité pour les IACS | Rapport technique, 2009 | Catalogue de technologies : vieillissant mais pédagogique |
| **3-2** | Évaluation des risques de sécurité pour la conception d'un système | **2020** | Le cœur de la méthode |
| **3-3** | Exigences du système et niveaux de sécurité | **2013** | Les 7 FR et leurs SR |
| **4-1** | Exigences du cycle de vie de développement sécurisé | **2018** | Pour les fabricants |
| **4-2** | Exigences techniques de sécurité des composants | **2019** | Pour les produits |
| **6-1** | Méthodologie d'évaluation de la 2-4 | Spécification technique, 2024 | Pour les évaluateurs |

> **Attention aux éditions.** Dans ce guide, les chapitres détaillés des parties 2-1 et 2-4 s'appuient sur les éditions **2010** (2-1) et **2015+AMD1:2017** (2-4) lorsqu'elles sont citées, et sur les **sources publiques** pour décrire les éditions plus récentes. Chaque fois que l'édition compte, elle est indiquée. Vérifiez toujours quelle édition votre client, votre régulateur ou votre organisme de certification retient.

### Le cycle de vie couvert

La série couvre **toute la vie** d'une installation :

1. **spécifier et concevoir** (3-2, 3-3, 2-4) ;
2. **fabriquer les produits** (4-1, 4-2) ;
3. **intégrer et mettre en service** (2-4, 3-3) ;
4. **exploiter et maintenir** (2-1, 2-3, 2-4) ;
5. **retirer** les équipements en sécurité (2-1, 3-3 : purge des informations).

### Le chemin d'une exigence

Pour voir comment les parties s'enchaînent, suivez une règle : « l'accès à distance doit être authentifié et enregistré ».

1. Le **propriétaire** l'écrit dans sa politique de sécurité (2-1).
2. L'analyse de risques (3-2) conclut que la zone « accès distants » a besoin d'un SL-T de 3 pour l'authentification (FR 1) et le contrôle d'usage (FR 2).
3. La partie 3-3 détaille ce que cela implique techniquement (authentification multifacteur, approbation explicite des accès, journalisation).
4. L'**intégrateur** choisit des composants dont la capacité (SL-C, partie 4-2) suffit, et un **prestataire** de maintenance s'engage à respecter la règle (2-4).
5. Le **fabricant** du produit prouve qu'il le développe et le met à jour de façon sûre (4-1).
6. Le propriétaire **vérifie** régulièrement que la règle tient, et la fait évoluer (2-1, 2-3).

---

## 5. Qui doit lire quoi : les rôles

La série distingue **quatre acteurs**, et chaque partie s'adresse principalement à l'un d'eux.

| Rôle | Il fait quoi | Parties à lire en priorité |
|---|---|---|
| **Propriétaire d'actifs** (exploitant) | Possède et exploite l'installation ; décide du niveau de risque acceptable ; **approuve** les exigences | 2-1, 2-3, 3-2 (il y est responsable), 3-3 (pour spécifier) |
| **Intégrateur de systèmes** | Conçoit, assemble, configure, met en service ; démontre que le système atteint le niveau visé | 3-2, 3-3, 2-4, 4-2 (pour choisir ses composants) |
| **Prestataire de services** | Intègre ou maintient (correctifs, sauvegardes, télémaintenance) | 2-4 (et 6-1 pour son évaluation) |
| **Fournisseur de produits** (fabricant) | Conçoit et met à jour automates, réseaux, logiciels | 4-1, 4-2, 2-3 (sa part des correctifs) |

:::debutant Une règle d'or

Le propriétaire d'actifs **ne peut pas déléguer** la responsabilité du risque. Il peut faire réaliser l'analyse de risques par un intégrateur, mais c'est **lui** qui valide et accepte le risque résiduel. La partie 3-2 le dit en toutes lettres : la dernière exigence de l'analyse (ZCR 7) est l'approbation par le propriétaire.

:::

### Le plus petit parcours utile

Si vous ne deviez retenir que cinq parties :

1. **1-1** pour comprendre les idées ;
2. **3-2** pour savoir **quoi protéger** et **jusqu'où** ;
3. **3-3** pour savoir **avec quelles mesures** ;
4. **2-4** pour **encadrer vos prestataires** ;
5. **4-2** pour **acheter des produits** adaptés.

---

## 6. Les concepts de la partie 1-1

La partie 1-1 (2009) pose le décor. Elle est ancienne, mais tous les concepts qu'elle introduit sont repris par les parties plus récentes. Voici les huit à maîtriser.

### 6.1 Le contexte de sécurité : menaces, vulnérabilités, risques, contre-mesures

La norme présente les éléments d'un raisonnement simple *(1-1, 5.5 et 5.6)* :

- un **actif** est ce qu'on veut protéger (un automate, une recette, une production) ;
- une **menace** est ce qui peut lui nuire (un employé imprudent, un prestataire dont le poste est infecté, un attaquant extérieur) ;
- une **vulnérabilité** est la faiblesse qu'exploite la menace (compte partagé, mot de passe d'usine, réseau à plat) ;
- le **risque** est la combinaison de la **probabilité** qu'un scénario se produise et de sa **conséquence** ;
- une **contre-mesure** réduit le risque : technique (pare-feu, antivirus), administrative (politique, procédure) ou physique (porte verrouillée, armoire fermée à clé).

### 6.2 La défense en profondeur

Aucune mesure ne suffit seule. La norme préconise d'**empiler** des contre-mesures, comme les enceintes d'un château : si la première cède, la deuxième retarde l'attaquant et la troisième le détecte *(1-1, 5.4)*. Exemple donné par la norme : un système de détection d'intrusion signale la pénétration d'un pare-feu.

### 6.3 Les politiques

Une politique transforme une intention en règle. La 1-1 distingue la politique **au niveau de l'entreprise** (principes, responsabilités) et les politiques et procédures **opérationnelles** (comment on fait, concrètement, sur le site) *(1-1, 5.8)*. Les parties 2-1 et 2-4 détaillent ce qu'elles doivent contenir.

### 6.4 Les zones de sécurité

Une **zone** est un regroupement d'actifs (logique ou physique) qui partagent les **mêmes exigences de sécurité**. On ne protège pas chaque équipement individuellement ; on les range dans des zones aux frontières claires et on protège la zone. Une zone peut être divisée en sous-zones, et peut inclure des zones de niveaux différents. Les caractéristiques d'une zone (nom, frontière logique et physique, points d'accès, flux de données, actifs, niveau de sécurité cible, politiques applicables) sont reprises et complétées en 3-2 (voir fascicule 3).

### 6.5 Les conduits

Un **conduit** est un regroupement de **canaux de communication** qui partagent les mêmes exigences de sécurité, entre deux zones ou à l'intérieur d'une zone. C'est l'endroit où l'on place pare-feu, filtres de protocole, passerelles à sens unique, serveurs de rebond. La zone dit **qui est protégé**, le conduit dit **comment on communique avec lui**.

![Exemple de zones et de conduits pour une ligne de production fictive](../5-IEC_62443/zones_conduits.svg)

### 6.6 Les modèles de référence

La 1-1 propose un **modèle de référence par niveaux**, voisin du modèle de Purdue, du terrain jusqu'à l'entreprise : capteurs et actionneurs, contrôle (automates), supervision, exploitation et ordonnancement, entreprise. Il aide à repérer **où passent les flux** et à dessiner des zones cohérentes. Les modèles d'actifs (entreprise, sites, zones géographiques, lignes, cellules, équipements) et le modèle de zones et conduits montrent comment décrire une installation de façon homogène.

### 6.7 Les exigences fondamentales (FR)

Au-delà du triptyque disponibilité / intégrité / confidentialité, la norme identifie **sept familles d'exigences fondamentales**. Dans la 1-1 (2009) leurs noms diffèrent légèrement de la 3-3 (2013), qui est la référence actuelle :

| N° | Nom dans la 3-3 (à utiliser) | Question à laquelle elle répond |
|---|---|---|
| **FR 1** | Identification et authentification (IAC) | *Qui es-tu ?* |
| **FR 2** | Contrôle d'utilisation (UC) | *Qu'as-tu le droit de faire ?* |
| **FR 3** | Intégrité du système (SI) | *Le système est-il intact ?* |
| **FR 4** | Confidentialité des données (DC) | *Qui peut lire quoi ?* |
| **FR 5** | Flux de données restreints (RDF) | *Qui peut parler à qui ?* |
| **FR 6** | Réponse rapide aux événements (TRE) | *Voit-on et réagit-on vite ?* |
| **FR 7** | Disponibilité des ressources (RA) | *Le système tient-il et se rétablit-il ?* |

Les FR sont le fil conducteur de toute la série : on les retrouve dans les niveaux de sécurité (3-2, 3-3) et dans les exigences des composants (4-2). Le fascicule 4 les détaille toutes.

### 6.8 Les niveaux de sécurité et leur cycle de vie

La 1-1 introduit trois types de niveaux *(1-1, 5.11)* :

- **SL-T** (cible) : le niveau qu'on **veut** pour une zone ou un conduit, décidé par l'analyse de risques ;
- **SL-A** (atteint) : le niveau **réellement** obtenu, une fois la zone installée et exploitée ;
- **SL-C** (capacité) : ce qu'un composant ou un système **sait faire** s'il est bien configuré.

![SL-T, SL-C et SL-A : cible, capacité et niveau atteint](../5-IEC_62443/sl_t_c_a.svg)

L'objectif énoncé par la norme : à tout moment, **SL-A ≥ SL-T**. Or le SL-A **baisse avec le temps** : les contre-mesures se dégradent, de nouvelles vulnérabilités apparaissent, les menaces évoluent. La 1-1 décrit donc un **cycle de vie du niveau de sécurité** en trois phases *(1-1, 5.12)* :

1. **Évaluer** : définir les frontières de la zone et fixer le SL-T ;
2. **Développer et mettre en œuvre** : déployer les contre-mesures pour atteindre le SL-T ;
3. **Maintenir** : auditer, tester, mettre à niveau pour que le SL-A ne retombe pas sous le SL-T.

:::plus Les quatre niveaux, en une phrase chacun

Les définitions précises (3-3 et 3-2) se résument par le **type d'attaquant** que la zone doit pouvoir repousser :

| Niveau | Protège contre… | Attaquant typique |
|---|---|---|
| **SL 1** | Une violation **fortuite ou accidentelle** | Un employé curieux, une erreur de manipulation |
| **SL 2** | Une violation **intentionnelle avec des moyens simples**, peu de ressources, compétences générales, faible motivation | Un petit malfaiteur opportuniste |
| **SL 3** | Une violation intentionnelle avec des moyens **sophistiqués**, des ressources modérées, des compétences **spécifiques aux systèmes industriels**, une motivation modérée | Un groupe criminel organisé |
| **SL 4** | Une violation intentionnelle avec des moyens sophistiqués, des ressources **étendues**, des compétences spécifiques, une motivation **élevée** | Un acteur étatique |
| **SL 0** | Aucune exigence particulière | (niveau de référence) |

Ces niveaux **ne sont pas des classes d'importance** : un SL 4 n'est pas « meilleur », il est justifié si la conséquence d'une attaque est inacceptable et l'attaquant crédible.

:::

---

## 7. Les idées reçues à corriger

**« L'IEC 62443 est une norme que l'on certifie pour toute l'usine. »**
Non. La certification porte sur des **objets précis** : un produit (4-2), un processus de développement (4-1), un système (3-3) ou, de façon plus récente, des prestataires (2-4). Une usine ne « devient 62443 » : elle **met en œuvre** la démarche et **démontre** ses niveaux de sécurité atteints.

**« Un niveau SL 2, c'est un seul chiffre pour toute l'usine. »**
Non. Le niveau se lit **par zone** et **par exigence fondamentale**. Une zone peut avoir un SL-T de 3 pour l'authentification et de 1 pour la confidentialité.

**« Si mes composants sont certifiés SL 2, ma zone est SL 2. »**
Non. Un certificat de composant atteste une **capacité** (SL-C). Le niveau **atteint** (SL-A) dépend de l'intégration, de la configuration, des mesures compensatoires et de l'exploitation. Le fascicule 5 y revient.

**« La 62443 impose des technologies précises. »**
Non. Elle exprime des **capacités** (« le système doit pouvoir identifier et authentifier tous les utilisateurs humains ») ou des **processus** (« un modèle de menaces doit exister »). Le choix de la technologie reste libre.

**« On commence par acheter un pare-feu industriel. »**
Non. On commence par **savoir ce qu'on protège** (inventaire, SUC), **contre quoi** (risques) et **où passent les flux** (zones et conduits). Le pare-feu vient après, et il est configuré selon les conduits.

**« La sécurité, c'est l'affaire du service informatique. »**
Non. L'ingénierie, la production, la maintenance, la sûreté et la direction sont concernées. L'IEC 62443 est justement construite pour faire dialoguer ces métiers.

**« Un correctif, ça s'installe tout de suite. »**
Pas en OT. Un correctif se **qualifie** avec le fabricant, se **teste**, s'installe pendant une fenêtre d'arrêt, ou est **remplacé par une mesure compensatoire** si l'installation est impossible (partie 2-3, fascicule 2).

---

## 8. Pour vérifier que vous avez compris

Répondez de mémoire ; les réponses sont juste après.

1. Quelle différence entre **zone** et **conduit** ?
2. Dans un système industriel, quelle propriété de sécurité passe généralement **en premier** ?
3. Quel acteur approuve le risque résiduel ?
4. Que signifie **SL-A ≥ SL-T** ?
5. Quelle partie de la série traite l'analyse de risques avec zones et conduits ?
6. Quelle partie s'adresse au **fabricant** d'un automate ?
7. Pourquoi le SL-A peut-il **baisser** avec le temps ?
8. Citez les sept exigences fondamentales.

:::debutant Réponses

1. La **zone** regroupe des actifs qui partagent les mêmes exigences ; le **conduit** est le canal de communication contrôlé entre zones (ou dans une zone).
2. La **disponibilité**, puis l'intégrité.
3. Le **propriétaire d'actifs** (ZCR 7 de la partie 3-2).
4. Le niveau de sécurité réellement atteint doit être au moins égal au niveau cible.
5. La **3-2**.
6. La **4-1** (processus de développement) et la **4-2** (exigences techniques du composant).
7. Les contre-mesures se dégradent, de nouvelles vulnérabilités sont découvertes, les menaces évoluent, des correctifs ne sont pas appliqués.
8. FR 1 identification et authentification ; FR 2 contrôle d'utilisation ; FR 3 intégrité du système ; FR 4 confidentialité des données ; FR 5 flux de données restreints ; FR 6 réponse rapide aux événements ; FR 7 disponibilité des ressources.

:::

---

## Pour continuer

Passez au [fascicule 2 — Programme de sécurité et prestataires](6-Approfondi_2_Programme_de_securite_et_prestataires.md), ou, si l'analyse de risques vous intéresse d'abord, au [fascicule 3 — Zones et conduits](7-Approfondi_3_Analyser_les_risques_zones_et_conduits.md).

## Sources du fascicule

- IEC 62443-1-1:2009 (TS), *Terminologie, concepts et modèles* — chapitres 5 (concepts) et 6 (modèles).
- IEC 62443-3-3:2013 — chapitres 3 et 4 ; IEC 62443-3-2:2020 — chapitres 1 et 4.
- ISA — [présentation de la série ISA/IEC 62443](https://www.isa.org/standards-and-publications/isa-standards/isa-iec-62443-series-of-standards).
- Wikipédia — [IEC 62443](https://en.wikipedia.org/wiki/IEC_62443) (parties, états, rôles, certifications).
- IEC — [présentation des parties de la série](https://www.iec.ch/) et boutique IEC (éditions en vigueur).
- ANSSI — [La cybersécurité des systèmes industriels](https://messervices.cyber.gouv.fr/guides/la-cybersecurite-des-systemes-industriels).
