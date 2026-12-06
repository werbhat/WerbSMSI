<!-- WerbReferentiels – Développé par @WerbHat -->
# Programme de sécurité et prestataires

**Fascicule 2 sur 5.** Après avoir compris les idées ([fascicule 1](5-Approfondi_1_Comprendre_les_enjeux_et_la_serie.md)), on s'intéresse à la **gouvernance** : comment une organisation structure la sécurité de ses installations dans la durée (partie 2-1), gère les correctifs (2-3), encadre ceux qui interviennent chez elle (2-4) et choisit ses technologies (3-1).

:::debutant L'essentiel en quelques phrases

La famille 2 répond à une seule question : **« qui fait quoi, quand, avec quelle preuve ? »**. Elle ne dit pas quel pare-feu acheter, elle dit **quelle organisation mettre en place** pour que les pare-feu, les mots de passe et les sauvegardes soient réellement gérés, dans le temps, par les bonnes personnes.

:::

## Sommaire

1. IEC 62443-2-1 : le programme de sécurité du propriétaire d'actifs
2. IEC TR 62443-2-3 : la gestion des correctifs
3. IEC 62443-2-4 : les prestataires de services
4. IEC TR 62443-3-1 : le catalogue des technologies
5. Comment articuler ces parties avec l'ISO/IEC 27001 et WerbSMSI
6. Pour vérifier que vous avez compris

---

## 1. IEC 62443-2-1 : le programme de sécurité du propriétaire d'actifs

### 1.1 À quoi sert cette partie

Elle décrit ce qu'un **propriétaire d'actifs** (l'exploitant) doit mettre en place pour gérer la cybersécurité de ses systèmes industriels pendant leur exploitation : organisation, politiques, procédures, mesures de protection, surveillance, amélioration continue. En 2010, elle parlait de **CSMS** (*Cyber Security Management System*). En 2024, elle a été **réécrite** autour d'éléments de programme de sécurité.

> **Deux éditions à ne pas confondre.**
> - **IEC 62443-2-1:2010** : modèle « CSMS » en cycle **planifier – réaliser – vérifier – agir**, inspiré de l'ISO/IEC 27001 de l'époque. C'est l'édition détaillée plus bas (1.2 à 1.4) car elle est dans la bibliothèque de l'auteur.
> - **IEC 62443-2-1:2024 (édition 2.0)** : en vigueur ; structurée en **huit éléments de programme de sécurité (SPE)**, un **modèle de maturité**, aucune duplication avec un système de management de la sécurité de l'information (SMSI). Décrite en 1.5 à partir des sources publiques.

### 1.2 L'édition 2010 : le CSMS en trois catégories

*(2-1:2010, chapitre 4)*

La norme organise le CSMS en **trois catégories** qui forment une boucle :

| Catégorie | Question | Contenu |
|---|---|---|
| **1. Analyse des risques** | *Pourquoi et quoi protéger ?* | Justification métier, identification et évaluation des risques |
| **2. Traiter les risques avec le CSMS** | *Comment s'organiser et se protéger ?* | Politique, organisation, sensibilisation, mesures sélectionnées, mise en œuvre |
| **3. Surveiller et améliorer le CSMS** | *Cela marche-t-il ?* | Conformité, revue, amélioration |

Chaque **élément** est décrit selon le même gabarit : objectif, description, justification, puis un tableau d'exigences.

### 1.3 Les éléments, un par un

**Catégorie 1 — Analyse des risques**

| Élément | Objectif en clair | Ce qu'on attend |
|---|---|---|
| **Justification métier** | Savoir pourquoi la sécurité est un sujet de **direction** | Un document qui relie les enjeux industriels (production, sécurité des personnes, environnement, image) à la cybersécurité |
| **Identification, classification et évaluation des risques** | Comprendre ses risques réels | Méthodologie de risques choisie, évaluation de haut niveau puis détaillée, schémas réseau simples, intégration des risques physiques et de sûreté |

**Catégorie 2 — Traiter les risques**

*Groupe « Politique, organisation et sensibilisation »*

| Élément | Objectif en clair |
|---|---|
| **Périmètre du CSMS** | Écrire noir sur blanc ce qui est couvert : tous les aspects de l'IACS et les points de contact avec partenaires, clients et fournisseurs |
| **Organisation de la sécurité** | Désigner qui conduit, supervise et évalue la sécurité des IACS (direction, rôles, comité) |
| **Formation et sensibilisation** | Rendre le personnel compétent et vigilant |
| **Plan de continuité d'activité** | Prévoir comment fonctionner et redémarrer après un incident |
| **Politiques et procédures** | Formaliser les règles de sécurité et la façon de les appliquer |

*Groupe « Contre-mesures de sécurité sélectionnées »*

| Élément | Objectif en clair |
|---|---|
| **Sécurité du personnel** | Vérifier et encadrer les personnes qui accèdent aux IACS |
| **Sécurité physique et environnementale** | Contrôler l'accès aux locaux, armoires, équipements |
| **Segmentation du réseau** | Regrouper et séparer les équipements en **zones** de niveau de sécurité commun |
| **Contrôle d'accès : administration des comptes** | Gérer création, modification, retrait des comptes |
| **Contrôle d'accès : authentification** | Prouver l'identité de chaque utilisateur |
| **Contrôle d'accès : autorisation** | Donner à chacun les seuls droits nécessaires |

*Groupe « Mise en œuvre »*

| Élément | Objectif en clair |
|---|---|
| **Gestion et mise en œuvre du traitement des risques** | Décider des mesures et les appliquer |
| **Développement et maintenance des systèmes** | Sécuriser les évolutions : changements, acquisitions, correctifs |
| **Gestion des informations et des documents** | Classifier, protéger, conserver la documentation |
| **Planification et réponse aux incidents** | Savoir détecter et réagir : notification, documentation, investigation, reprise, retour d'expérience |

**Catégorie 3 — Surveiller et améliorer**

| Élément | Objectif en clair |
|---|---|
| **Conformité** | Vérifier que le CSMS est **réellement appliqué** : programme d'audit, audits périodiques, indicateurs, traçabilité |
| **Revue, amélioration et maintien** | Désigner une organisation qui évalue le CSMS, déclenche des revues, corrige et améliore |

La norme explique la raison d'être de la conformité en une phrase qui vaut tout un chapitre : **quelle que soit la qualité d'un CSMS, s'il n'est pas utilisé, il n'apporte aucune valeur.**

### 1.4 Les bonnes pratiques de mise en place (édition 2010)

La partie 2-1 décrit aussi la **mise en place** d'un CSMS en suivant l'ISO/IEC 27001 : établir (périmètre, politique, approche des risques), mettre en œuvre (plan de traitement), surveiller et revoir, maintenir et améliorer. Ses annexes proposent des **correspondances** avec l'ISO/IEC 27001 et l'ISO/IEC 17799, pour qui doit articuler les deux démarches.

:::plus Comment démarrer sans se perdre

Un exploitant qui n'a **aucun** programme peut avancer dans cet ordre :

1. **Obtenir le mandat de la direction** (justification métier). Sans lui, rien ne tient.
2. **Fixer le périmètre** : quelles lignes, quels sites, quels systèmes.
3. **Nommer** un responsable de la sécurité des systèmes industriels et un comité commun IT / OT / production / sûreté.
4. **Faire l'inventaire** et un premier **schéma réseau** simple.
5. **Réaliser une analyse de risques** (la méthode complète est en partie 3-2, voir fascicule 3).
6. **Écrire quelques politiques** courtes : accès distants, supports amovibles, comptes, sauvegardes, correctifs.
7. **Segmenter** les zones prioritaires.
8. **Auditer** sur une base régulière et améliorer.

L'outil de gouvernance de WerbSMSI (WerbGouvernance) et le module WerbIEC62443 accompagnent ces étapes (voir section 5).

:::

### 1.5 L'édition 2024 : huit éléments de programme de sécurité

*Sources : IEC (aperçu de la norme), ANSI, ISA, articles de synthèse (liste en fin de fascicule 5). Le texte intégral doit être consulté pour le détail.*

L'édition 2.0, publiée en août 2024 sous le titre « Exigences du programme de sécurité pour les propriétaires d'actifs IACS », change trois choses :

1. les exigences sont **restructurées en éléments de programme de sécurité (SPE)** ;
2. celles qui **faisaient doublon avec un SMSI** (ISO/IEC 27001) sont retirées : on suppose que l'organisation a, ou peut avoir, un SMSI ;
3. un **modèle de maturité** permet d'évaluer chaque exigence.

Les exigences sont écrites **indépendamment de la mise en œuvre** : l'exploitant choisit les approches qui lui conviennent. Elles couvrent aussi les **systèmes anciens** (« legacy ») : quand un contrôle technique natif — correctif, sauvegarde — n'est pas disponible, des **mesures compensatoires** sont attendues.

Les huit éléments, avec leur préfixe d'identifiants :

| SPE | Nom | Préfixe | Sujets typiques |
|---|---|---|---|
| **1** | Mesures de sécurité organisationnelles | ORG | Politique et SMSI, rôles, sensibilisation, chaîne d'approvisionnement, évaluations, détection d'anomalies, développement et support sécurisés, revues du programme, accès physique |
| **2** | Gestion de configuration | CM | Inventaire de référence, documentation de l'infrastructure, paramètres de configuration, gestion des changements |
| **3** | Sécurité du réseau et des communications | NET | Segmentation, filtrage, accès distants |
| **4** | Sécurité des composants | COMP | Durcissement, systèmes anciens |
| **5** | Protection des données | DATA | Protection, classification, effacement |
| **6** | Contrôle d'accès des utilisateurs | USER | Comptes, authentification, autorisation |
| **7** | Gestion des événements et des incidents | EVENT | Journalisation, détection, réponse |
| **8** | Intégrité et disponibilité du système | AVAIL | Correctifs, sauvegardes, continuité |

Pour le premier élément, les identifiants repérés dans la table des matières sont : ORG 1.1 SMSI, 1.2 vérifications d'antécédents, 1.3 rôles et responsabilités de sécurité, 1.4 sensibilisation, 1.5 formation aux responsabilités de sécurité, 1.6 sécurité de la chaîne d'approvisionnement ; ORG 2.1 réduction des risques, 2.2 processus de découverte d'anomalies de sécurité, 2.3 développement et support sécurisés, 2.4 revues du programme de sécurité ; ORG 3.1 contrôle d'accès physique.

> **Pour un projet de conformité**, il est prudent de considérer l'édition 2024 comme référence de l'exploitant, tout en gardant l'édition 2010 comme **grille de lecture pédagogique** : ses éléments (politique, organisation, mesures, incident, conformité) se retrouvent, plus finement découpés, dans les SPE.

:::expert Le modèle de maturité

La 2-1:2024 s'appuie sur des **niveaux de maturité** (ML 1 à 4) pour évaluer chaque exigence, comme la 2-4 le fait pour les prestataires et la 4-1 pour les fabricants : *initial*, *géré*, *défini et pratiqué*, *amélioré*. Les définitions de la 2-4 (section 3.4 ci-dessous) donnent l'esprit. Le point clé : un processus ML 1 existe **de façon informelle**, un processus ML 3 a été **pratiqué** au moins une fois conformément à son mode opératoire écrit, un processus ML 4 est piloté par des **indicateurs** et amélioré. Les profils attendus (quel ML pour quelle exigence) viennent de la norme et des schémas d'évaluation.

:::

---

## 2. IEC TR 62443-2-3 : la gestion des correctifs

### 2.1 Pourquoi un rapport technique sur les correctifs

C'est le sujet qui fâche le plus en OT. En informatique de bureau, on installe les mises à jour tous les mois. En usine, un correctif mal testé peut **arrêter une ligne** ; un correctif non appliqué laisse une faille connue ouverte pendant des années. Le rapport technique 2-3 (2015) propose un cadre pour **sortir de ce dilemme**. Ce n'est **pas** une norme certifiable : c'est un guide.

*(2-3, chapitre 4)* Il rappelle les **problèmes** rencontrés dans l'industrie : correctifs dont la compatibilité avec le système n'est pas connue, absence d'inventaire des versions installées, indisponibilité de fenêtres d'arrêt, obsolescence de systèmes qui ne reçoivent plus de correctifs, et **conséquences** d'une mauvaise gestion (pannes dues à un correctif, ou compromission via une faille non corrigée).

### 2.2 Les états d'un correctif

La 2-3 décrit le **parcours** d'un correctif comme une suite d'états, partagés entre le **fournisseur de produits** et le **propriétaire d'actifs** :

| État | Qui le gère | Signification |
|---|---|---|
| **Disponible** | Fournisseur | Publié par un tiers ou le fournisseur, **non testé** |
| **En test** | Fournisseur | En cours de test chez le fournisseur du système |
| **Non approuvé** | Fournisseur | A échoué aux tests : **à ne pas utiliser** |
| **Non applicable** | Fournisseur | Testé, mais sans objet pour ce système |
| **Approuvé** | Fournisseur | A réussi les tests du fournisseur |
| **Publié** | Fournisseur | Mis à disposition du propriétaire |
| **En test interne** | Propriétaire | Testé par l'exploitant sur un environnement représentatif |
| **Non autorisé** | Propriétaire | A échoué aux tests internes ou n'est pas applicable |
| **Autorisé** | Propriétaire | Validé et conforme aux règles internes |
| **Effectif** | Propriétaire | Mis à disposition pour déploiement |
| **Installé** | Propriétaire | En production |

> **Idée à retenir.** Un correctif a deux « portes » : celle du fournisseur (« ce correctif est compatible avec mon produit ») et celle de l'exploitant (« il fonctionne chez moi »). On n'installe qu'après les deux.

### 2.3 Ce que doit faire le propriétaire d'actifs

La partie 2-3 liste neuf attentes *(2-3, chapitre 5)*, reformulées ici :

1. tenir à jour l'**inventaire des équipements pouvant être mis à jour** ;
2. connaître la **version installée** de chacun ;
3. identifier régulièrement les **dernières mises à jour disponibles** ;
4. identifier les versions **publiées** par le fournisseur comme compatibles et conformes à ses propres règles ;
5. **tester** le correctif dans des conditions fidèles à la production ; un correctif qui réussit devient **autorisé** ;
6. **planifier** l'installation à la prochaine occasion compatible avec les contraintes du système (redondance, sûreté, arrêts) ;
7. **mettre à jour les enregistrements** au moins **chaque trimestre** : versions installées, autorisées, effectives et publiées ;
8. fixer une **période d'installation** (à chaque disponibilité, ou au moins annuellement) ;
9. **installer les correctifs ou mettre en œuvre des mesures compensatoires** pour les vulnérabilités existantes.

:::debutant Mesure compensatoire, ça veut dire quoi ?

Quand on **ne peut pas** corriger (système trop ancien, correctif non qualifié, arrêt impossible), on réduit le risque autrement : isoler la machine dans une zone dédiée, filtrer ses flux, interdire les supports amovibles, surveiller son trafic, durcir sa configuration. La mesure compensatoire n'efface pas la faille ; elle **empêche qu'elle soit exploitée**. Elle doit être **documentée** et **revue**.

:::

### 2.4 Ce que doit faire le fournisseur de produits

Le fournisseur doit : **documenter** sa politique de correctifs ; **qualifier** chaque correctif (y compris ceux des systèmes d'exploitation et des logiciels tiers qu'il utilise) en termes d'applicabilité et de compatibilité ; **publier** la liste des correctifs concernés et leur statut ; **communiquer** le cycle de vie et le support de ses produits.

### 2.5 L'échange d'informations

La 2-3 définit un **format d'échange** de l'information sur les correctifs entre fournisseurs et propriétaires (un fichier XML, dit VPC, pour la compatibilité entre produit et correctif). L'enjeu : au lieu de lire des bulletins en prose, l'exploitant peut **importer** automatiquement le statut des correctifs dans ses outils.

### 2.6 Un processus pas à pas

| Étape | Qui | Résultat |
|---|---|---|
| 1. Inventorier | Exploitant | Liste des équipements et versions |
| 2. Surveiller les sources | Exploitant / fournisseur | Liste des correctifs disponibles |
| 3. Qualifier | Fournisseur | Statut approuvé / non applicable / non approuvé |
| 4. Évaluer l'applicabilité et le risque | Exploitant | Priorités (vulnérabilité critique, zone exposée) |
| 5. Tester | Exploitant | Correctif autorisé ou rejeté |
| 6. Planifier | Exploitant + exploitation | Fenêtre d'arrêt choisie |
| 7. Installer, vérifier | Exploitant / prestataire | Versions à jour ; retour arrière préparé |
| 8. Enregistrer | Exploitant | Inventaire et historique mis à jour |
| 9. Compenser si impossible | Exploitant | Mesure compensatoire documentée et revue |

Le module WerbExploitation de WerbSMSI propose des registres de mises à jour, d'actions de mise à jour et de références hors support, qui suivent cette logique.

---

## 3. IEC 62443-2-4 : les prestataires de services

### 3.1 Le problème que la partie résout

Beaucoup d'incidents industriels passent par un **tiers** : un prestataire qui se connecte à distance, une clé USB apportée par un technicien, un poste d'ingénierie prêté. Le propriétaire a besoin de **demander** et de **vérifier** un niveau de sécurité à ceux qui conçoivent, installent ou maintiennent son système. La partie 2-4 (édition 2015 + amendement 2017 étudiée ici ; édition 2.0 en 2023) décrit **les capacités de sécurité** qu'un prestataire doit avoir.

Le « prestataire de services » est l'**intégrateur** qui conçoit et met en service, ou le **mainteneur** qui exploite et fait évoluer. Il peut être un tiers ou une équipe interne.

### 3.2 Une partie fondée sur des capacités

Les exigences sont écrites comme « le prestataire doit avoir la capacité de… ». Elles se composent de :

- des **exigences de base** (**BR**, *Base Requirement*) ;
- des **renforcements** (**RE**, *Requirement Enhancement*), qui spécialisent ou durcissent une BR. **Ils ne mesurent pas la maturité.**

Elles sont rangées en **douze domaines fonctionnels** nommés **SP.01** à **SP.12**.

### 3.3 Les douze domaines

| Domaine | Nom | Ce que le prestataire doit pouvoir faire | Exigences de base (édition 2017) |
|---|---|---|---|
| **SP.01** | Personnel affecté | Former ses équipes aux exigences de sécurité et aux règles du client, vérifier les antécédents, désigner un contact et un responsable sécurité, maîtriser les changements de personnel | 7 |
| **SP.02** | Assurance | Vérifier que la politique de sécurité de la solution est appliquée ; approuver et maîtriser ses outils de sécurité ; tester les configurations | 3 |
| **SP.03** | Architecture | Évaluer les risques, concevoir un réseau cloisonné, gérer vulnérabilités et synchronisation de l'heure, durcir les équipements (fonctionnalités minimales), verrouiller les sessions, contrôler les accès, protéger les communications et les données sensibles | 10 |
| **SP.04** | Sans fil | Gérer l'usage du sans-fil dans la solution : conception, contrôle d'accès, protection des communications | 3 |
| **SP.05** | Systèmes instrumentés de sécurité (SIS) | Intégrer correctement les SIS : séparation, communications limitées, configuration | 9 |
| **SP.06** | Gestion de configuration | Tenir un inventaire, maîtriser la connectivité, vérifier les configurations | 3 |
| **SP.07** | Accès à distance | Sécuriser les accès distants : outils, approbation, chiffrement | 4 |
| **SP.08** | Gestion des événements | Journaliser, signaler, répondre ; robustesse des journaux | 4 |
| **SP.09** | Gestion des comptes | Comptes nominatifs, moindre privilège, mots de passe robustes, gestion des comptes partagés | 9 |
| **SP.10** | Protection contre les logiciels malveillants | Installer et maintenir la protection, détecter, nettoyer les supports | 5 |
| **SP.11** | Gestion des correctifs | Recevoir, qualifier, approuver, installer les correctifs conformément au propriétaire | 6 |
| **SP.12** | Sauvegarde et restauration | Sauvegarder, vérifier, restaurer ; plan de reprise | 9 |

*Les nombres sont indicatifs (comptage dans l'édition 2015+AMD1:2017) ; l'édition 2.0 (2023) modifie la rédaction et précise qu'un prestataire doit avoir un **processus exécutable par le propriétaire** et pas seulement des capacités.*

### 3.4 Les niveaux de maturité (ML 1 à 4)

La 2-4 est la partie qui a **introduit** les niveaux de maturité dans la série *(2-4:2017, 4.2)*. Ils s'appliquent **à chaque exigence** : le prestataire déclare, pour chacune, le niveau de maturité de sa mise en œuvre. Ils s'inspirent du modèle CMMI pour les services.

| Niveau | Nom | Ce que ça signifie |
|---|---|---|
| **ML 1** | Initial | Le service est rendu de façon **ponctuelle et peu documentée**. Les exigences sont dans le contrat avec le propriétaire. La cohérence d'un projet à l'autre n'est pas démontrable. |
| **ML 2** | Géré (*Managed*) | Le prestataire **sait gérer** la réalisation du service selon des **politiques écrites**, et peut montrer que son personnel est compétent et formé. Le service est reproductible, même sous pression. |
| **ML 3** | Défini et pratiqué (*Practiced*) | Un service ML 2 que le prestataire a **déjà exécuté** pour un client au moins une fois. La pratique est reproductible dans toute l'organisation et peut être adaptée projet par projet. |
| **ML 4** | Amélioré (*Improving*) | Le prestataire utilise des **indicateurs de processus** pour piloter et améliorer, au-delà du simple respect de la procédure. |

> **Lecture pratique.** ML 2 = *« c'est écrit et mes équipes sont formées »* ; ML 3 = *« on l'a déjà fait, preuve à l'appui »* ; ML 4 = *« on mesure et on améliore »*. Un propriétaire exigera souvent **ML 3 minimum** pour les exigences critiques (accès distants, comptes, correctifs).

### 3.5 Comment l'utiliser concrètement

**Dans un appel d'offres** : joindre aux exigences contractuelles la liste des domaines SP.01 à SP.12 et demander au prestataire de remplir, pour chaque exigence, trois colonnes : *conforme / non conforme / non applicable* ; *niveau de maturité* ; *preuve* (procédure, formation, enregistrement).

**Dans un audit de prestataire** : choisir quelques exigences à risque (SP.07 accès distants, SP.09 comptes, SP.10 logiciels malveillants, SP.11 correctifs) et demander à **voir** : la procédure, le dernier enregistrement, la dernière formation.

**Dans le contrat** : citer la partie et son édition ; prévoir les **droits d'audit**, la **notification des incidents**, la **gestion des changements de personnel** et la **restitution des accès** à la fin de la mission.

Le module **WerbPresta** de WerbSMSI s'appuie sur cette logique : cahier d'exigences, fiche prestataire, consignes liées au système d'information accessible, évaluation.

### 3.6 Des questions typiques à poser (exemples)

| Domaine | Question | Preuve attendue |
|---|---|---|
| SP.01 | Vos techniciens connaissent-ils nos règles d'accès et de supports amovibles ? | Attestation de formation, liste d'émargement |
| SP.01 | Comment êtes-vous informé du départ d'un intervenant ? | Procédure de retrait d'accès, historique |
| SP.07 | Comment l'accès à distance est-il approuvé, enregistré, coupé ? | Schéma, procédure, journaux, politique d'approbation |
| SP.09 | Utilisez-vous des comptes partagés ? Sinon, comment tracez-vous ? | Liste des comptes, règles de mot de passe |
| SP.10 | Comment vérifiez-vous un portable avant de le brancher ? | Procédure de contrôle, journal d'analyse |
| SP.11 | Comment qualifiez-vous un correctif avant installation ? | Procédure, rapport de test |
| SP.12 | Quand avez-vous testé une restauration pour la dernière fois ? | Compte rendu de test |

---

## 4. IEC TR 62443-3-1 : le catalogue des technologies

### 4.1 Rôle de la partie

Ce rapport technique (2009) fait un **tour d'horizon des technologies de sécurité** applicables aux systèmes industriels. Pour chaque technologie, il donne un gabarit identique : aperçu, vulnérabilités traitées, déploiement typique, limites et faiblesses connues, évolutions, **recommandations** et sources. Il est ancien (certaines technologies ont évolué), mais reste utile pour **comprendre les familles de contre-mesures**.

### 4.2 Les familles de technologies décrites

| Famille | Technologies |
|---|---|
| **Authentification et autorisation** | Outils d'autorisation par rôles, mots de passe, défi-réponse, authentification par jeton physique, par carte à puce, biométrique, par localisation, gestion et distribution des mots de passe, authentification entre équipements |
| **Filtrage, blocage et contrôle d'accès** | Pare-feu réseau, pare-feu hôte, réseaux virtuels |
| **Chiffrement et validation des données** | Chiffrement symétrique, chiffrement à clé publique et distribution des clés, réseaux privés virtuels |
| **Gestion, audit, mesure, surveillance et détection** | Outils d'analyse des journaux, détection de codes malveillants, détection d'intrusion, scanners de vulnérabilités, outils d'analyse et d'investigation, gestion de la configuration des hôtes, gestion automatisée des logiciels |
| **Systèmes d'exploitation** | Serveurs et postes, systèmes temps réel et embarqués, technologies web |
| **Sécurité physique** | Protection physique, sécurité du personnel |

### 4.3 Comment s'en servir

La partie 3-1 **n'impose rien** : elle aide à choisir. Par exemple, avant de décider d'une authentification par jeton physique plutôt que par mot de passe, on lira ses limites (perte, coût, gestion). Dans un projet moderne, on la consulte **avec la 3-3** (qui dit *quelle capacité* il faut) pour choisir *quelle technologie* la fournit.

---

## 5. Comment articuler ces parties avec l'ISO/IEC 27001 et WerbSMSI

| Besoin | Réponse IEC 62443 | Réponse ISO/IEC 27001 | Où dans WerbSMSI |
|---|---|---|---|
| Organisation et gouvernance | 2-1 (programme de sécurité) | Chapitres 4 à 10 (contexte, leadership, planification, support, fonctionnement, évaluation, amélioration) | WerbGouvernance |
| Analyse de risques | 3-2 (zones, conduits, SL-T) | Chapitre 6.1, norme ISO/IEC 27005 | WerbEBIOS, WerbIEC62443 |
| Mesures techniques | 3-3 (SR / RE) | Annexe A | WerbIEC62443, WerbExploitation |
| Correctifs | 2-3 | Contrôle sur la gestion des vulnérabilités techniques | WerbExploitation |
| Prestataires | 2-4 | Relations avec les fournisseurs | WerbPresta |
| Achats de produits | 4-1, 4-2 | Chaîne d'approvisionnement | WerbPresta, WerbIEC62443 |
| Incidents | 2-1 (réponse aux incidents) | Gestion des incidents | WerbPCR, WerbExploitation |

> **Règle pratique.** Si votre organisation a déjà un SMSI ISO/IEC 27001, **n'en créez pas un second** pour l'OT. Étendez son périmètre à l'OT et utilisez l'IEC 62443 pour ce que l'ISO ne dit pas : zones et conduits, niveaux de sécurité, exigences des composants, prestataires industriels, correctifs OT.

---

## 6. Pour vérifier que vous avez compris

1. Quelle est la différence entre la partie 2-1 de 2010 et celle de 2024 ?
2. Que signifie « mesure compensatoire » et dans quels cas l'utilise-t-on ?
3. Un correctif est « approuvé » : peut-on l'installer ?
4. Que signifient ML 2, ML 3, ML 4 pour un prestataire ?
5. Donnez trois domaines SP de la partie 2-4 qui concernent les accès.
6. À quelle fréquence minimale la 2-3 recommande-t-elle de mettre à jour les enregistrements de correctifs ?
7. Pourquoi la partie 3-1 ne doit-elle pas être lue comme une liste de produits à acheter ?

:::debutant Réponses

1. 2010 : modèle CSMS en trois catégories (analyse des risques, traitement, surveillance et amélioration). 2024 : huit éléments de programme de sécurité, modèle de maturité, pas de doublon avec un SMSI.
2. Mesure qui **réduit le risque autrement** quand la mesure native est impossible (système ancien, correctif non qualifié, arrêt impossible) : isolement, filtrage, supervision, durcissement. Elle est documentée et revue.
3. **Pas encore** : « approuvé » est l'état côté fournisseur. L'exploitant doit le tester (état « en test interne ») puis l'**autoriser** avant déploiement.
4. ML 2 : géré (politiques écrites, personnel formé). ML 3 : pratiqué au moins une fois. ML 4 : amélioré grâce à des indicateurs.
5. SP.07 (accès distants), SP.09 (gestion des comptes), SP.03 (architecture : contrôle d'accès et sessions), SP.04 (sans fil).
6. **Chaque trimestre** au minimum.
7. Parce qu'elle décrit des **familles de technologies** et leurs limites, pas des produits ; le choix se fait ensuite avec les exigences de la 3-3 et les capacités des composants (4-2).

:::

---

## Pour continuer

Le [fascicule 3](7-Approfondi_3_Analyser_les_risques_zones_et_conduits.md) détaille la partie 3-2 : comment passer de « j'ai une usine » à « voici mes zones, mes conduits et mon niveau de sécurité cible ».

## Sources du fascicule

- IEC 62443-2-1:2010, chapitres 0 et 4 (CSMS, éléments, exigences).
- IEC 62443-2-1:2024 : [aperçu de la norme IEC](https://webstore.iec.ch/en/iec_catalog/product/preview/?id=L3B1Yi9wZGYvcHJldmlldy9pbmZvX2llYzYyNDQzLTItMXtlZDIuMH1iLnBkZg%3D%3D), [ISA, page de la série](https://www.isa.org/standards-and-publications/isa-standards/isa-iec-62443-series-of-standards), [Industrial Cyber, annonce de publication](https://industrialcyber.co/isa-iec-62443/iec-publishes-iec-62443-2-12024-setting-security-standards-for-industrial-automation-and-control-systems/).
- IEC TR 62443-2-3:2015, chapitres 4, 5 et 7.
- IEC 62443-2-4:2015+AMD1:2017, chapitre 4 et annexe A ; édition 2.0 : [synthèse publique](https://www.aebok.net/cybersecurity/iec-62443-2-4-service-provider-requirements).
- IEC TR 62443-3-1:2009, chapitres 5 à 10.
- [Wikipédia — IEC 62443](https://en.wikipedia.org/wiki/IEC_62443) pour l'état des parties.
