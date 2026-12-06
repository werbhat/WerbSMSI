<!-- WerbReferentiels – Développé par @WerbHat -->
# Exigences du système (3-3)

**Fascicule 4 sur 5.** Il présente l'**IEC 62443-3-3:2013** (« Exigences de sécurité du système et niveaux de sécurité ») : une fois le **SL-T** d'une zone connu (fascicule 3), quelles **mesures techniques** doit offrir le système ? La norme répond par **7 exigences fondamentales (FR)**, **51 exigences système (SR)** et **49 renforcements (RE)** qui montent d'un niveau de sécurité à l'autre.

:::debutant L'essentiel en quelques phrases

Imaginez un menu à trois niveaux. Les **7 familles** (FR) sont les grands chapitres : *qui es-tu ? qu'as-tu le droit de faire ? le système est-il intact ?* etc. Dans chaque famille, les **SR** sont les plats de base. Les **RE** sont les options qui renforcent un plat quand le niveau visé monte. À **SL 1**, on prend les plats de base ; à **SL 4**, on ajoute presque toutes les options.

:::

## Sommaire

1. Principes de lecture de la partie 3-3
2. Les quatre règles transversales
3. FR 1 — Identification et authentification (IAC)
4. FR 2 — Contrôle d'utilisation (UC)
5. FR 3 — Intégrité du système (SI)
6. FR 4 — Confidentialité des données (DC)
7. FR 5 — Flux de données restreints (RDF)
8. FR 6 — Réponse rapide aux événements (TRE)
9. FR 7 — Disponibilité des ressources (RA)
10. Tableau de synthèse : du niveau cible aux exigences
11. Ce que la 3-3 ne dit pas : compensation et limites
12. Pour vérifier que vous avez compris

---

## 1. Principes de lecture de la partie 3-3

### 1.1 Une exigence = une capacité du système

Chaque SR est écrite sous la forme *« le système de contrôle doit fournir la capacité de… »*. La norme dit **ce que le système doit savoir faire**, pas **quel produit** l'assure. Cette capacité peut être assurée **par un composant externe**, à condition que le système fournisse une **interface** vers lui (par exemple un serveur d'authentification central).

### 1.2 Base et renforcements

Une SR comporte une **exigence de base** et, parfois, des **renforcements** notés **RE 1, RE 2…** qui élèvent le niveau d'exigence. Dans ce fascicule, on écrit **SR 1.1 (RE 2)** pour le deuxième renforcement de la SR 1.1.

### 1.3 Quel niveau de sécurité pour quelles exigences ?

Dans chaque section, la norme précise les exigences à avoir pour chaque **niveau de capacité (SL-C)** : par exemple, pour SR 1.1, **SL 1** demande la base, **SL 2** la base plus le RE 1, **SL 3** plus le RE 2, **SL 4** plus le RE 3. Les tableaux ci-dessous reprennent ces correspondances : la colonne **« À partir de »** donne le premier niveau qui exige l'exigence de base, et les renforcements indiquent leur niveau d'entrée.

> **Lire un tableau.** « SL 2 » signifie : *à partir de SL 2 et au-dessus*. « — » signifie qu'aucun renforcement n'existe.

### 1.4 Le niveau est un vecteur

Un système a un **SL-C pour chaque FR** (SL-C(IAC), SL-C(UC), SL-C(SI)…). La zone a de même un SL-T par FR. On compare, famille par famille, le SL-T voulu avec le SL-C offert.

![SL-T, SL-C et SL-A : cible, capacité et niveau atteint](../5-IEC_62443/sl_t_c_a.svg)

---

## 2. Les quatre règles transversales

Avant les exigences, la partie 3-3 pose quatre règles de portée générale *(3-3, chapitre 4)*.

### 2.1 Aperçu : ne pas confondre capacité et mise en œuvre

La 3-3 définit des **capacités**. Sa mise en œuvre dans une installation donnée (qui configure quoi, avec quels paramètres) relève de la conception et de l'exploitation.

### 2.2 Ne pas dégrader les fonctions essentielles

Une **fonction essentielle** est celle qui est nécessaire pour maintenir la santé, la sécurité, l'environnement et la disponibilité de l'équipement commandé. **Les mesures de sécurité ne doivent pas les dégrader** (sauf analyse de risque qui le justifie), et ne doivent jamais provoquer de perte de protection, de contrôle ou de vue. Contraintes explicites de la norme :

- les **contrôles d'accès** ne doivent pas empêcher le fonctionnement des fonctions essentielles : les comptes utilisés pour elles **ne sont pas verrouillés**, même temporairement (SR 1.3, 1.4, 1.11, 2.5) ;
- **vérifier et enregistrer** les actions des opérateurs (non-répudiation, SR 2.12) ne doit pas ajouter de retard significatif ;
- sur un système à haute disponibilité, la **panne de l'autorité de certification** ne doit pas interrompre les fonctions essentielles (SR 1.8) ;
- l'identification, l'authentification et l'autorisation ne doivent pas **empêcher le déclenchement d'une fonction instrumentée de sécurité** (SR 1.1, 1.2, 2.1) ;
- des enregistrements d'audit **mal horodatés** ne doivent pas nuire aux fonctions essentielles (SR 2.8, 2.11) ;
- les fonctions essentielles **doivent rester assurées** quand la protection de frontière passe en **fermeture sur défaillance** ou en **mode îlot** (SR 5.2) ;
- un **déni de service** sur le réseau de contrôle ou de sécurité ne doit pas empêcher la fonction de sécurité d'agir (SR 7.1).

:::debutant Retenez ceci

**Une mesure de sécurité qui arrête l'usine est une mauvaise mesure.** Toute mesure doit être testée sur un système représentatif et validée par l'exploitation avant d'être déployée.

:::

### 2.3 Contre-mesures compensatoires

Quand le système ne peut pas remplir seul une exigence, une **contre-mesure compensatoire** peut la remplacer : par exemple une identification centralisée, la vérification de la validité d'une signature, la corrélation d'événements ou le retrait contrôlé d'un équipement. Elle doit être **documentée** et respecter les lignes directrices de la partie 3-3 (4.3) ; on s'en sert surtout avec les **systèmes anciens**.

### 2.4 Moindre privilège

Les composants du système doivent permettre **d'appliquer le moindre privilège** : accorder à chacun uniquement les droits nécessaires à sa tâche, avec une granularité suffisante des permissions et leur association à des rôles.

---

## 3. FR 1 — Identification et authentification (IAC)

**Prouver qui l'on est avant d'accéder au système.** *Identifier et authentifier tous les utilisateurs (personnes, programmes, équipements) avant de leur donner accès.*

### 3.1 Vue d'ensemble : 13 exigences

| SR | Exigence | À partir de | Renforcements (niveau d'entrée) |
|---|---|---|---|
| **1.1** | Identification et authentification des utilisateurs humains | SL 1 | RE 1 (SL 2); RE 2 (SL 3); RE 3 (SL 4) |
| **1.2** | Identification et authentification des processus logiciels et des équipements | SL 2 | RE 1 (SL 3) |
| **1.3** | Gestion des comptes | SL 1 | RE 1 (SL 3) |
| **1.4** | Gestion des identifiants | SL 1 | — |
| **1.5** | Gestion des authentifiants | SL 1 | RE 1 (SL 3) |
| **1.6** | Gestion des accès sans fil | SL 1 | RE 1 (SL 2) |
| **1.7** | Robustesse de l'authentification par mot de passe | SL 1 | RE 1 (SL 3); RE 2 (SL 4) |
| **1.8** | Certificats d'infrastructure à clés publiques (PKI) | SL 2 | — |
| **1.9** | Robustesse de l'authentification par clé publique | SL 2 | RE 1 (SL 3) |
| **1.10** | Retour d'information de l'authentifiant | SL 1 | — |
| **1.11** | Tentatives de connexion infructueuses | SL 1 | — |
| **1.12** | Notification d'utilisation du système | SL 1 | — |
| **1.13** | Accès via des réseaux non sûrs | SL 1 | RE 1 (SL 2) |

### 3.2 Les exigences, une par une

#### SR 1.1 — Identification et authentification des utilisateurs humains

**Niveau d'entrée :** SL 1.

**En clair.** Toute personne qui accède au système par une interface doit être identifiée et authentifiée. C'est ce qui permet la séparation des tâches et le moindre privilège.

**Exemple.** Un opérateur ouvre une session nominative sur le poste de supervision, au lieu d'utiliser le compte « operateur » de l'équipe.

**Renforcements.**

- **RE 1** (à partir de SL 2) — Identification et authentification **uniques** (chaque personne a son identité propre)
- **RE 2** (à partir de SL 3) — **Multifacteur** pour l'accès via un réseau non sûr (accès distant, par exemple)
- **RE 3** (à partir de SL 4) — **Multifacteur** pour tous les accès, y compris locaux

#### SR 1.2 — Identification et authentification des processus logiciels et des équipements

**Niveau d'entrée :** SL 2.

**En clair.** Les programmes et les machines qui parlent au système doivent eux aussi être identifiés et authentifiés (échanges entre automates, postes, serveurs).

**Exemple.** Un serveur d'historien présente un certificat pour lire les données de l'automate, au lieu d'un accès anonyme.

**Renforcements.**

- **RE 1** (à partir de SL 3) — Identification et authentification **uniques** de chaque processus et équipement

#### SR 1.3 — Gestion des comptes

**Niveau d'entrée :** SL 1.

**En clair.** Des utilisateurs autorisés doivent pouvoir créer, activer, modifier, désactiver et supprimer les comptes. Les comptes ne vivent pas sans gestion.

**Exemple.** À son départ, un prestataire voit son compte désactivé le jour même, avec trace de l'opération.

**Renforcements.**

- **RE 1** (à partir de SL 3) — Gestion **unifiée** des comptes (un point central plutôt qu'un compte par équipement)

#### SR 1.4 — Gestion des identifiants

**Niveau d'entrée :** SL 1.

**En clair.** Les identifiants (noms de compte) doivent être attribués, modifiés, désactivés et retirés de façon maîtrisée, et ne pas être réutilisés au hasard.

**Exemple.** L'identifiant d'un ancien technicien n'est pas réattribué à un nouvel arrivant.

#### SR 1.5 — Gestion des authentifiants

**Niveau d'entrée :** SL 1.

**En clair.** Les secrets qui prouvent l'identité (mots de passe, clés, certificats, jetons) doivent être initialisés, changés, renouvelés et protégés pendant leur stockage et leur transmission. Les valeurs par défaut sont remplacées à l'installation.

**Exemple.** On change le mot de passe d'usine d'un nouveau commutateur avant de le brancher.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Protection matérielle** des authentifiants des processus et équipements (module sécurisé plutôt qu'un fichier)

#### SR 1.6 — Gestion des accès sans fil

**Niveau d'entrée :** SL 1.

**En clair.** Toute personne, tout programme ou tout équipement qui communique en sans fil doit être identifié et authentifié.

**Exemple.** La tablette de maintenance accède au WiFi industriel avec une authentification individuelle, pas une clé commune affichée dans l'atelier.

**Renforcements.**

- **RE 1** (à partir de SL 2) — Identification et authentification **uniques** pour chaque utilisateur sans fil

#### SR 1.7 — Robustesse de l'authentification par mot de passe

**Niveau d'entrée :** SL 1.

**En clair.** Quand on utilise des mots de passe, le système doit pouvoir imposer une force configurable : longueur minimale et variété de caractères.

**Exemple.** Le poste d'ingénierie refuse un mot de passe de six lettres identique pour tous.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Historique** (interdiction de réutiliser les derniers mots de passe) et **durée de vie** minimale et maximale pour les utilisateurs humains
- **RE 2** (à partir de SL 4) — Durée de vie des mots de passe pour **tous** les utilisateurs, y compris comptes techniques

#### SR 1.8 — Certificats d'infrastructure à clés publiques (PKI)

**Niveau d'entrée :** SL 2.

**En clair.** Quand on utilise une PKI, le système doit pouvoir en exploiter une selon les bonnes pratiques, ou obtenir ses certificats d'une PKI existante.

**Exemple.** Les certificats des équipements sont émis par l'autorité de l'entreprise et non auto-signés au hasard.

#### SR 1.9 — Robustesse de l'authentification par clé publique

**Niveau d'entrée :** SL 2.

**En clair.** Pour l'authentification par clé publique, le système doit vérifier les certificats (chemin de certification, révocation), contrôler la possession de la clé privée et protéger les clés.

**Exemple.** Un équipement vérifie qu'un certificat n'est pas révoqué avant d'accepter la connexion.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Protection matérielle** des clés privées

#### SR 1.10 — Retour d'information de l'authentifiant

**Niveau d'entrée :** SL 1.

**En clair.** Pendant l'authentification, l'écran ne doit pas révéler d'information exploitable (mot de passe masqué, pas de détail sur la raison de l'échec).

**Exemple.** Le mot de passe saisi s'affiche en points ; le message d'erreur ne précise pas si c'est l'identifiant qui est faux.

#### SR 1.11 — Tentatives de connexion infructueuses

**Niveau d'entrée :** SL 1.

**En clair.** Le système limite le nombre d'échecs consécutifs sur une période et bloque l'accès un temps ou jusqu'à déblocage par un administrateur.

**Exemple.** Après cinq échecs, le compte est verrouillé quinze minutes. Mais le compte d'un opérateur qui pilote une fonction essentielle ne doit **pas** se verrouiller (voir « fonctions essentielles »).

#### SR 1.12 — Notification d'utilisation du système

**Niveau d'entrée :** SL 1.

**En clair.** Avant l'authentification, le système peut afficher un message d'avertissement configurable (usage réservé, surveillance).

**Exemple.** Une bannière rappelle que l'accès est réservé aux personnes autorisées et que les actions sont enregistrées.

#### SR 1.13 — Accès via des réseaux non sûrs

**Niveau d'entrée :** SL 1.

**En clair.** Le système doit pouvoir **surveiller et contrôler** tous les moyens d'accès par des réseaux non sûrs (Internet, réseau d'entreprise, réseaux de prestataires).

**Exemple.** Les accès à distance passent par un point unique, journalisé.

**Renforcements.**

- **RE 1** (à partir de SL 2) — **Approbation explicite** des demandes d'accès : on refuse par défaut, sauf approbation par un rôle désigné

### 3.3 Conseils pour la famille FR 1

**En pratique, par où commencer ?** Supprimer les **comptes partagés** et les **mots de passe par défaut** (SR 1.3, 1.5, 1.7), puis passer à l'authentification **multifacteur** pour tous les accès distants (SR 1.1 RE 2 et SR 1.13). Prévoir un **compte de secours** pour les fonctions essentielles qui ne peuvent pas se verrouiller.

**Pièges.** Verrouiller le compte de l'opérateur au pire moment (SR 1.11) ; un annuaire central en panne qui empêche de se connecter à l'atelier ; une authentification par certificat sans gestion de la révocation (SR 1.8, 1.9).

---

## 4. FR 2 — Contrôle d'utilisation (UC)

**N'autoriser que ce qui est permis, et en garder la trace.** *Limiter ce que chacun peut faire une fois identifié, et enregistrer les actions pour pouvoir les retrouver.*

### 4.1 Vue d'ensemble : 12 exigences

| SR | Exigence | À partir de | Renforcements (niveau d'entrée) |
|---|---|---|---|
| **2.1** | Application des autorisations | SL 1 | RE 1 (SL 2); RE 2 (SL 2); RE 3 (SL 3); RE 4 (SL 4) |
| **2.2** | Contrôle d'usage du sans fil | SL 1 | RE 1 (SL 3) |
| **2.3** | Contrôle d'usage des appareils portables et mobiles | SL 1 | RE 1 (SL 3) |
| **2.4** | Code mobile | SL 1 | RE 1 (SL 3) |
| **2.5** | Verrouillage de session | SL 1 | — |
| **2.6** | Fermeture des sessions à distance | SL 2 | — |
| **2.7** | Contrôle des sessions simultanées | SL 3 | — |
| **2.8** | Événements auditables | SL 1 | RE 1 (SL 3) |
| **2.9** | Capacité de stockage des journaux | SL 1 | RE 1 (SL 3) |
| **2.10** | Réponse aux défaillances de traitement des journaux | SL 1 | — |
| **2.11** | Horodatage | SL 2 | RE 1 (SL 3); RE 2 (SL 4) |
| **2.12** | Non-répudiation | SL 3 | RE 1 (SL 4) |

### 4.2 Les exigences, une par une

#### SR 2.1 — Application des autorisations

**Niveau d'entrée :** SL 1.

**En clair.** Sur toutes les interfaces, le système doit faire respecter les autorisations accordées aux personnes, pour assurer séparation des tâches et moindre privilège.

**Exemple.** Un opérateur peut acquitter une alarme mais pas modifier un programme ; l'automaticien peut modifier un programme mais pas supprimer les journaux.

**Renforcements.**

- **RE 1** (à partir de SL 2) — Application des autorisations pour **tous** les utilisateurs (personnes, programmes, équipements)
- **RE 2** (à partir de SL 2) — **Association des permissions aux rôles**, définie et modifiable par un utilisateur ou un rôle autorisé
- **RE 3** (à partir de SL 3) — **Dérogation par un superviseur** (cas exceptionnel encadré)
- **RE 4** (à partir de SL 4) — **Double approbation** pour les actions sensibles

#### SR 2.2 — Contrôle d'usage du sans fil

**Niveau d'entrée :** SL 1.

**En clair.** L'usage du sans fil doit être autorisé, surveillé et soumis à des restrictions.

**Exemple.** Seuls les points d'accès déclarés fonctionnent ; le WiFi de l'atelier ne couvre pas la zone de sécurité.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Identifier et signaler** les équipements sans fil non autorisés dans l'environnement physique

#### SR 2.3 — Contrôle d'usage des appareils portables et mobiles

**Niveau d'entrée :** SL 1.

**En clair.** Le système doit pouvoir appliquer des restrictions : interdire les appareils portables, exiger une autorisation contextuelle, limiter les transferts de code et de données.

**Exemple.** Aucune clé USB personnelle n'est acceptée ; seuls des supports d'entreprise contrôlés le sont.

**Renforcements.**

- **RE 1** (à partir de SL 3) — Vérifier que l'appareil qui se connecte à une zone **respecte les exigences de sécurité** de cette zone

#### SR 2.4 — Code mobile

**Niveau d'entrée :** SL 1.

**En clair.** Le système restreint l'usage du code mobile (scripts, applets) selon le dommage qu'il peut causer : interdire l'exécution, exiger l'authentification de l'origine, limiter les transferts, surveiller l'usage.

**Exemple.** Le navigateur du poste de supervision n'exécute pas de scripts venus d'ailleurs que du serveur interne.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Contrôle d'intégrité** du code mobile avant son exécution

#### SR 2.5 — Verrouillage de session

**Niveau d'entrée :** SL 1.

**En clair.** Après une période d'inactivité configurable (ou sur demande), la session se verrouille et ne se rouvre qu'après nouvelle authentification.

**Exemple.** Le poste d'ingénierie se verrouille après dix minutes sans activité.

#### SR 2.6 — Fermeture des sessions à distance

**Niveau d'entrée :** SL 2.

**En clair.** Une session distante se termine automatiquement après une durée d'inactivité configurable, ou à la demande de la personne qui l'a ouverte.

**Exemple.** La session de télémaintenance se ferme d'elle-même après trente minutes d'inactivité.

#### SR 2.7 — Contrôle des sessions simultanées

**Niveau d'entrée :** SL 3.

**En clair.** Le système peut limiter le nombre de sessions simultanées par interface pour un même utilisateur.

**Exemple.** Un compte ne peut pas être connecté simultanément depuis deux postes distants.

#### SR 2.8 — Événements auditables

**Niveau d'entrée :** SL 1.

**En clair.** Le système produit des enregistrements de sécurité pour des catégories d'événements : contrôle d'accès, erreurs de requêtes, événements système, événements de contrôle, sauvegardes et restaurations, modifications de configuration, tentatives de reconnaissance, événements du journal lui-même. Chaque enregistrement porte horodatage, source, catégorie, type, identité et résultat.

**Exemple.** Chaque modification d'un programme d'automate est enregistrée avec l'auteur et l'heure.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Piste d'audit centralisée** à l'échelle du système, corrélée dans le temps, exportable dans un format standard

#### SR 2.9 — Capacité de stockage des journaux

**Niveau d'entrée :** SL 1.

**En clair.** Le système réserve une capacité suffisante pour les journaux, avec des mécanismes qui réduisent le risque de saturation.

**Exemple.** Les journaux d'un automate ne s'écrasent pas au bout de deux jours.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Alerte** quand l'espace réservé atteint un pourcentage configurable

#### SR 2.10 — Réponse aux défaillances de traitement des journaux

**Niveau d'entrée :** SL 1.

**En clair.** Si la journalisation tombe en panne, le système alerte le personnel et évite la perte de services essentiels.

**Exemple.** Un disque de journaux plein déclenche une alerte sans arrêter la production.

#### SR 2.11 — Horodatage

**Niveau d'entrée :** SL 2.

**En clair.** Le système fournit des horodatages pour les enregistrements.

**Exemple.** Tous les équipements de la ligne ont une heure cohérente, ce qui permet de reconstituer l'enchaînement d'un incident.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Synchronisation interne** de l'heure
- **RE 2** (à partir de SL 4) — **Protection de l'intégrité de la source de temps**

#### SR 2.12 — Non-répudiation

**Niveau d'entrée :** SL 3.

**En clair.** Le système peut déterminer si une personne donnée a effectué une action donnée : elle ne peut pas la nier.

**Exemple.** Le journal prouve qui a modifié le seuil d'alarme. Sans retarder les ordres de commande de façon significative.

**Renforcements.**

- **RE 1** (à partir de SL 4) — Non-répudiation pour **tous** les utilisateurs (personnes, programmes, équipements)

### 4.3 Conseils pour la famille FR 2

**En pratique, par où commencer ?** Définir des **rôles** (opérateur, régleur, automaticien, administrateur, prestataire) et leur associer des droits au juste besoin (SR 2.1). Activer la **journalisation** des événements de sécurité (SR 2.8) et **synchroniser l'heure** (SR 2.11) pour pouvoir reconstituer un incident.

**Pièges.** Des journaux sans horodatage fiable ; un enregistrement qui retarde les ordres de commande ; une restriction d'usage qui empêche d'initier une fonction de sécurité.

---

## 5. FR 3 — Intégrité du système (SI)

**S'assurer que le système n'est pas altéré.** *Empêcher toute modification non autorisée des logiciels, des données et des communications, ou la détecter.*

### 5.1 Vue d'ensemble : 9 exigences

| SR | Exigence | À partir de | Renforcements (niveau d'entrée) |
|---|---|---|---|
| **3.1** | Intégrité des communications | SL 1 | RE 1 (SL 3) |
| **3.2** | Protection contre les codes malveillants | SL 1 | RE 1 (SL 2); RE 2 (SL 3) |
| **3.3** | Vérification des fonctions de sécurité | SL 1 | RE 1 (SL 3); RE 2 (SL 4) |
| **3.4** | Intégrité des logiciels et des informations | SL 1 | RE 1 (SL 3) |
| **3.5** | Validation des entrées | SL 1 | — |
| **3.6** | Sortie déterministe | SL 1 | — |
| **3.7** | Traitement des erreurs | SL 2 | — |
| **3.8** | Intégrité des sessions | SL 2 | RE 1 (SL 3); RE 2 (SL 3); RE 3 (SL 4) |
| **3.9** | Protection des informations d'audit | SL 2 | RE 1 (SL 4) |

### 5.2 Les exigences, une par une

#### SR 3.1 — Intégrité des communications

**Niveau d'entrée :** SL 1.

**En clair.** Le système protège l'intégrité des informations qui transitent : on doit pouvoir constater qu'un message n'a pas été modifié.

**Exemple.** Les ordres envoyés à un automate sont protégés contre la modification en route.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Protection cryptographique** de l'intégrité

#### SR 3.2 — Protection contre les codes malveillants

**Niveau d'entrée :** SL 1.

**En clair.** Le système empêche, détecte, signale et limite les effets des codes malveillants et des logiciels non autorisés, et peut mettre à jour ses protections.

**Exemple.** Une liste blanche d'applications sur le poste de supervision interdit tout programme inconnu.

**Renforcements.**

- **RE 1** (à partir de SL 2) — Protection à **tous les points d'entrée et de sortie** (supports amovibles, pare-feu, accès distant…)
- **RE 2** (à partir de SL 3) — **Gestion et rapports centralisés** de la protection

#### SR 3.3 — Vérification des fonctions de sécurité

**Niveau d'entrée :** SL 1.

**En clair.** Le système permet de vérifier que ses fonctions de sécurité fonctionnent comme prévu, lors des essais en usine (FAT), des essais sur site (SAT) et de la maintenance planifiée.

**Exemple.** À la recette, on teste le blocage des connexions non autorisées et la génération des alertes.

**Renforcements.**

- **RE 1** (à partir de SL 3) — Mécanismes **automatisés** de vérification
- **RE 2** (à partir de SL 4) — Vérification **en fonctionnement normal**

#### SR 3.4 — Intégrité des logiciels et des informations

**Niveau d'entrée :** SL 1.

**En clair.** Le système détecte, enregistre, signale et empêche les modifications non autorisées des logiciels et des informations au repos.

**Exemple.** Un programme d'automate modifié hors procédure est détecté par comparaison d'empreinte.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Notification automatique** des violations d'intégrité à des destinataires configurables

#### SR 3.5 — Validation des entrées

**Niveau d'entrée :** SL 1.

**En clair.** Le système vérifie la syntaxe et le contenu des données qui servent d'entrées de commande ou qui agissent directement sur le contrôle.

**Exemple.** Une consigne de température hors des limites de sécurité est refusée.

#### SR 3.6 — Sortie déterministe

**Niveau d'entrée :** SL 1.

**En clair.** Si le fonctionnement normal ne peut plus être maintenu à cause d'une attaque, les sorties passent à un état prédéterminé et sûr.

**Exemple.** Après une perte de communication, la vanne se met en position de repli sûre.

#### SR 3.7 — Traitement des erreurs

**Niveau d'entrée :** SL 2.

**En clair.** Les erreurs sont identifiées et traitées de façon à permettre un remède efficace, sans livrer à un attaquant des informations exploitables.

**Exemple.** Un message d'erreur informe l'opérateur sans afficher la version précise du logiciel ni le chemin interne.

#### SR 3.8 — Intégrité des sessions

**Niveau d'entrée :** SL 2.

**En clair.** Le système protège l'intégrité des sessions et rejette tout identifiant de session invalide.

**Exemple.** Un identifiant de session volé ne fonctionne plus après la déconnexion.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Invalidation** des identifiants de session à la fin de la session
- **RE 2** (à partir de SL 3) — Génération d'un identifiant de session **unique** par session
- **RE 3** (à partir de SL 4) — Identifiants de session **aléatoires**

#### SR 3.9 — Protection des informations d'audit

**Niveau d'entrée :** SL 2.

**En clair.** Les journaux et les outils d'audit sont protégés contre l'accès, la modification et la suppression non autorisés.

**Exemple.** Un administrateur de l'exploitation ne peut pas effacer les journaux de ses propres actions.

**Renforcements.**

- **RE 1** (à partir de SL 4) — Enregistrements sur **support à écriture unique** imposé par le matériel

### 5.3 Conseils pour la famille FR 3

**En pratique, par où commencer ?** Traiter le **code malveillant** par des listes d'applications autorisées sur les postes (SR 3.2), **contrôler les points d'entrée** (supports amovibles, portables) et **vérifier l'intégrité** des programmes d'automates et des configurations (SR 3.4). Prévoir la **vérification des fonctions de sécurité** à chaque recette et maintenance (SR 3.3).

**Pièges.** Un antivirus classique installé sans l'accord du fournisseur et qui perturbe l'application ; des programmes d'automates sans empreinte de référence ; des sorties qui ne passent pas en état sûr (SR 3.6).

---

## 6. FR 4 — Confidentialité des données (DC)

**Protéger les informations contre la lecture non autorisée.** *Garantir que les informations ne sont lues que par ceux qui y ont droit, au repos et en transit.*

### 6.1 Vue d'ensemble : 3 exigences

| SR | Exigence | À partir de | Renforcements (niveau d'entrée) |
|---|---|---|---|
| **4.1** | Confidentialité des informations | SL 1 | RE 1 (SL 2); RE 2 (SL 4) |
| **4.2** | Persistance des informations | SL 2 | RE 1 (SL 3) |
| **4.3** | Utilisation de la cryptographie | SL 1 | — |

### 6.2 Les exigences, une par une

#### SR 4.1 — Confidentialité des informations

**Niveau d'entrée :** SL 1.

**En clair.** Le système protège la confidentialité des informations dont l'accès en lecture est contrôlé, au repos et en transit.

**Exemple.** Les mots de passe stockés sont protégés ; les échanges sensibles sont chiffrés.

**Renforcements.**

- **RE 1** (à partir de SL 2) — Protection **au repos et pour les sessions distantes** qui traversent un réseau non sûr
- **RE 2** (à partir de SL 4) — Protection de la confidentialité **aux frontières de zone**

#### SR 4.2 — Persistance des informations

**Niveau d'entrée :** SL 2.

**En clair.** Quand un composant est retiré du service ou mis hors service, le système peut **purger** toutes les informations dont la lecture est contrôlée.

**Exemple.** Avant restitution d'un automate au fournisseur, on efface sa configuration et ses secrets.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Purge des ressources mémoire partagées** (éviter qu'une information se transmette par la mémoire volatile)

#### SR 4.3 — Utilisation de la cryptographie

**Niveau d'entrée :** SL 1.

**En clair.** Lorsque la cryptographie est utilisée, elle doit suivre des algorithmes et des pratiques de gestion des clés reconnus.

**Exemple.** On utilise des mécanismes standard validés, pas un chiffrement « maison ».

### 6.3 Conseils pour la famille FR 4

**En pratique, par où commencer ?** En industrie, la confidentialité est **rarement la priorité** (voir fascicule 1), mais elle compte pour les **secrets** : mots de passe, clés, recettes de fabrication et propriété intellectuelle. Chiffrer d'abord les **accès distants** et les **sauvegardes**, et **purger** les équipements avant restitution ou mise au rebut (SR 4.2).

**Pièges.** Chiffrer sans prévoir la gestion des clés ; chiffrer des flux temps réel qui n'y résistent pas ; oublier de purger un équipement renvoyé au fabricant.

---

## 7. FR 5 — Flux de données restreints (RDF)

**Cloisonner les réseaux et filtrer les échanges.** *Segmenter le système en zones et ne laisser circuler que les flux nécessaires.*

### 7.1 Vue d'ensemble : 4 exigences

| SR | Exigence | À partir de | Renforcements (niveau d'entrée) |
|---|---|---|---|
| **5.1** | Segmentation du réseau | SL 1 | RE 1 (SL 2); RE 2 (SL 3); RE 3 (SL 4) |
| **5.2** | Protection des frontières de zone | SL 1 | RE 1 (SL 2); RE 2 (SL 3); RE 3 (SL 3) |
| **5.3** | Restriction des communications interpersonnelles d'usage général | SL 1 | RE 1 (SL 3) |
| **5.4** | Partitionnement des applications | SL 1 | — |

### 7.2 Les exigences, une par une

#### SR 5.1 — Segmentation du réseau

**Niveau d'entrée :** SL 1.

**En clair.** Le système permet de segmenter **logiquement** les réseaux de contrôle des réseaux hors contrôle, et les réseaux critiques des autres réseaux de contrôle.

**Exemple.** Le réseau des automates est séparé du réseau bureautique par des VLAN et un pare-feu.

**Renforcements.**

- **RE 1** (à partir de SL 2) — Segmentation **physique** (réseaux distincts)
- **RE 2** (à partir de SL 3) — **Indépendance** : le réseau de contrôle fonctionne sans services des réseaux hors contrôle
- **RE 3** (à partir de SL 4) — Isolation **logique et physique** des réseaux critiques

#### SR 5.2 — Protection des frontières de zone

**Niveau d'entrée :** SL 1.

**En clair.** Le système surveille et contrôle les communications aux frontières des zones pour faire respecter le cloisonnement défini par le modèle de zones et de conduits.

**Exemple.** Un pare-feu industriel n'autorise entre deux zones que les protocoles et ports déclarés.

**Renforcements.**

- **RE 1** (à partir de SL 2) — **Refus par défaut**, autorisation par exception
- **RE 2** (à partir de SL 3) — **Mode îlot** : possibilité de couper toute communication à travers la frontière
- **RE 3** (à partir de SL 3) — **Fermeture en cas de défaillance** : en cas de panne du dispositif, on bloque plutôt qu'on laisse passer

#### SR 5.3 — Restriction des communications interpersonnelles d'usage général

**Niveau d'entrée :** SL 1.

**En clair.** Le système peut empêcher la réception de messages interpersonnels d'usage général (courriel, messagerie instantanée) venant d'utilisateurs ou systèmes extérieurs au système de contrôle.

**Exemple.** Pas de messagerie ni de navigation sur le poste de supervision.

**Renforcements.**

- **RE 1** (à partir de SL 3) — **Interdire** à la fois l'émission et la réception de ces communications

#### SR 5.4 — Partitionnement des applications

**Niveau d'entrée :** SL 1.

**En clair.** Le système permet de séparer données, applications et services selon leur criticité pour faciliter la mise en œuvre d'un modèle de zones.

**Exemple.** Les fonctions de contrôle et de reporting tournent sur des machines distinctes.

### 7.3 Conseils pour la famille FR 5

**En pratique, par où commencer ?** C'est le **cœur de la défense en profondeur** : segmenter (SR 5.1), filtrer aux frontières avec une politique « tout refuser, autoriser par exception » (SR 5.2 RE 1) et interdire messagerie et navigation sur les postes industriels (SR 5.3). Les **conduits** de la 3-2 deviennent ici des règles de filtrage.

**Pièges.** Un pare-feu trop permissif parce qu'on n'a pas inventorié les flux ; des équipements à deux interfaces qui contournent la segmentation ; un mode « fermeture en cas de défaillance » qui coupe la production sans prévenir.

---

## 8. FR 6 — Réponse rapide aux événements (TRE)

**Voir, comprendre et réagir.** *Détecter les atteintes à la sécurité, les signaler et fournir les preuves nécessaires pour réagir.*

### 8.1 Vue d'ensemble : 2 exigences

| SR | Exigence | À partir de | Renforcements (niveau d'entrée) |
|---|---|---|---|
| **6.1** | Accessibilité du journal d'audit | SL 1 | RE 1 (SL 3) |
| **6.2** | Surveillance continue | SL 2 | — |

### 8.2 Les exigences, une par une

#### SR 6.1 — Accessibilité du journal d'audit

**Niveau d'entrée :** SL 1.

**En clair.** Des personnes ou des outils autorisés peuvent accéder aux journaux en **lecture seule**.

**Exemple.** Le service de supervision de la sécurité lit les journaux sans pouvoir les modifier.

**Renforcements.**

- **RE 1** (à partir de SL 3) — Accès **programmatique** aux enregistrements (interface applicative)

#### SR 6.2 — Surveillance continue

**Niveau d'entrée :** SL 2.

**En clair.** Le système surveille en continu la performance de tous ses mécanismes de sécurité pour détecter, caractériser et signaler rapidement les atteintes.

**Exemple.** Une sonde réseau passive repère une communication entre zones qui n'est pas prévue.

### 8.3 Conseils pour la famille FR 6

**En pratique, par où commencer ?** Donner à quelqu'un la **responsabilité de lire les journaux** (SR 6.1) et brancher une **surveillance** des mécanismes de sécurité (SR 6.2). Un journal que personne ne regarde ne sert qu'après coup.

**Pièges.** Des journaux locaux que personne ne centralise ; une surveillance sans procédure de réaction ; une sonde active qui perturbe un automate fragile.

---

## 9. FR 7 — Disponibilité des ressources (RA)

**Tenir bon et repartir vite.** *Garantir que le système reste disponible malgré une attaque ou une panne, et peut être rétabli.*

### 9.1 Vue d'ensemble : 8 exigences

| SR | Exigence | À partir de | Renforcements (niveau d'entrée) |
|---|---|---|---|
| **7.1** | Protection contre le déni de service | SL 1 | RE 1 (SL 2); RE 2 (SL 3) |
| **7.2** | Gestion des ressources | SL 1 | — |
| **7.3** | Sauvegarde du système de contrôle | SL 1 | RE 1 (SL 2); RE 2 (SL 3) |
| **7.4** | Reprise et reconstitution du système de contrôle | SL 1 | — |
| **7.5** | Alimentation de secours | SL 1 | — |
| **7.6** | Paramètres de configuration du réseau et de la sécurité | SL 1 | RE 1 (SL 3) |
| **7.7** | Fonctionnalités minimales | SL 1 | — |
| **7.8** | Inventaire des composants du système de contrôle | SL 2 | — |

### 9.2 Les exigences, une par une

#### SR 7.1 — Protection contre le déni de service

**Niveau d'entrée :** SL 1.

**En clair.** Le système peut fonctionner en **mode dégradé** pendant un déni de service.

**Exemple.** Une inondation de requêtes sur un équipement de supervision n'empêche pas l'automate de poursuivre le cycle de production.

**Renforcements.**

- **RE 1** (à partir de SL 2) — **Gérer les charges de communication** (limitation de débit)
- **RE 2** (à partir de SL 3) — **Limiter les effets** d'un déni de service sur les autres systèmes et réseaux

#### SR 7.2 — Gestion des ressources

**Niveau d'entrée :** SL 1.

**En clair.** Le système limite l'usage de ressources par ses fonctions de sécurité pour éviter l'épuisement.

**Exemple.** L'analyse des journaux ne monopolise pas le processeur de l'automate.

#### SR 7.3 — Sauvegarde du système de contrôle

**Niveau d'entrée :** SL 1.

**En clair.** On peut identifier les fichiers critiques et sauvegarder les informations utilisateur et système (y compris l'état), **sans perturber l'exploitation**.

**Exemple.** Les programmes d'automates sont sauvegardés après chaque modification, hors du réseau de production.

**Renforcements.**

- **RE 1** (à partir de SL 2) — **Vérification** de la fiabilité des sauvegardes
- **RE 2** (à partir de SL 3) — **Automatisation** des sauvegardes à fréquence configurable

#### SR 7.4 — Reprise et reconstitution du système de contrôle

**Niveau d'entrée :** SL 1.

**En clair.** Le système peut être restauré à un état sûr connu après une perturbation ou une défaillance.

**Exemple.** Après un incident, on reconstitue l'automate à partir d'une sauvegarde saine, dans un délai défini.

#### SR 7.5 — Alimentation de secours

**Niveau d'entrée :** SL 1.

**En clair.** Le passage vers et depuis une alimentation de secours ne doit pas affecter l'état de sécurité existant ni le mode dégradé documenté.

**Exemple.** À la bascule sur onduleur, les règles de filtrage restent en vigueur.

#### SR 7.6 — Paramètres de configuration du réseau et de la sécurité

**Niveau d'entrée :** SL 1.

**En clair.** Le système peut être configuré selon les recommandations du fournisseur et offre une interface pour consulter la configuration réseau et sécurité en place.

**Exemple.** On dispose du guide de durcissement du fabricant et d'un moyen de lire les réglages en vigueur.

**Renforcements.**

- **RE 1** (à partir de SL 3) — Rapport **lisible par machine** des paramètres de sécurité

#### SR 7.7 — Fonctionnalités minimales

**Niveau d'entrée :** SL 1.

**En clair.** Le système permet d'interdire ou de restreindre les fonctions, ports, protocoles et services inutiles.

**Exemple.** On désactive le serveur web intégré d'un automate qu'on n'utilise pas.

#### SR 7.8 — Inventaire des composants du système de contrôle

**Niveau d'entrée :** SL 2.

**En clair.** Le système peut fournir la liste actuelle des composants installés et leurs propriétés.

**Exemple.** Un export donne modèle, version du micrologiciel et adresse de chaque équipement.

### 9.3 Conseils pour la famille FR 7

**En pratique, par où commencer ?** **Sauvegarder** programmes et configurations (SR 7.3), **tester la restauration** (SR 7.3 RE 1 et SR 7.4), tenir un **inventaire** exact (SR 7.8), **durcir** : supprimer les services et ports inutiles (SR 7.7).

**Pièges.** Des sauvegardes jamais restaurées en test ; un inventaire périmé ; un durcissement qui désactive une fonction dont dépend l'exploitation.

---

## 10. Tableau de synthèse : du niveau cible aux exigences

Combien d'exigences de base et de renforcements faut-il pour chaque niveau ? Le calcul ci-dessous est établi à partir des correspondances des textes (exigences **de base** par niveau d'entrée ; renforcements inclus).

| Niveau visé | Exigences de base à fournir | Renforcements à fournir | Total |
|---|---|---|---|
| **SL 1** | 38 | 0 | 38 |
| **SL 2** | 49 | 11 | 60 |
| **SL 3** | 51 | 39 | 90 |
| **SL 4** | 51 | 49 | 100 |

*Comptage établi par l'auteur à partir des correspondances des textes de la norme ; à vérifier sur la norme officielle avant de vous en servir dans un document contractuel.*

Autrement dit : plus le niveau monte, plus il faut de renforcements. Passer de SL 1 à SL 2 ajoute surtout des exigences de **base** (authentification des équipements, contrôle sans fil, sessions distantes, horodatage) ; passer de SL 2 à SL 3 ajoute beaucoup de **renforcements** (matériel de sécurité, journalisation centralisée, intégrité cryptographique).

### Quelques exigences à savoir par cœur

| Si vous devez choisir 10 exigences pour un **premier niveau d'assurance** (SL 1 à 2) | SR |
|---|---|
| Identification et authentification des utilisateurs humains | **SR 1.1** |
| Gestion des authentifiants (finis les mots de passe d'usine) | **SR 1.5** |
| Application des autorisations (moindre privilège) | **SR 2.1** |
| Événements auditables (journaux) | **SR 2.8** |
| Protection contre les codes malveillants | **SR 3.2** |
| Segmentation du réseau | **SR 5.1** |
| Protection des frontières de zone | **SR 5.2** |
| Sauvegarde | **SR 7.3** |
| Reprise et reconstitution | **SR 7.4** |
| Fonctionnalités minimales | **SR 7.7** |

---

## 11. Ce que la 3-3 ne dit pas : compensation et limites

- **Elle ne choisit pas la technologie.** La 3-2 fixe le SL-T, la 3-3 fixe les capacités, le choix du produit reste à l'intégrateur.
- **Elle ne remplace pas la 4-2.** La 3-3 s'adresse au **système** (SR) ; la 4-2 aux **composants** (CR). Le système peut atteindre un SL-C supérieur à celui de certains composants grâce à des mesures compensatoires, mais **un composant faible reste un maillon faible**.
- **Elle n'est pas un guide d'exploitation.** Elle ne dit pas comment organiser la revue des comptes ou la gestion des alertes : c'est le rôle de la 2-1 et de la 2-4.
- **Elle est de 2013.** Sur des sujets récents (nuage, IoT, conteneurs), il faut s'appuyer sur les parties plus récentes et les profils (1-5).
- **Elle ne dit pas « combien ».** Les règles de calcul d'un SL-A global ne sont pas dans la 3-3 : c'est un jugement d'ingénierie documenté.

### Le dossier de preuve d'une exigence

| Question | Réponse attendue |
|---|---|
| L'exigence s'applique-t-elle à ma zone ? | Oui / non, avec justification (SL-T de la zone) |
| Est-elle assurée **nativement** par un composant ? | Référence au SL-C du composant (4-2) |
| Est-elle assurée par une **mesure compensatoire** ? | Description, zone ou conduit concernés, preuve de test |
| Est-elle **acceptée en écart** ? | Risque résiduel et approbation du propriétaire |
| Comment l'a-t-on **vérifiée** ? | Essais en usine, essais sur site, audits |

---

## 12. Pour vérifier que vous avez compris

1. Quelle est la différence entre une **SR** et un **RE** ?
2. Que demande la SR 1.1 (authentification des utilisateurs humains) à chacun des niveaux SL 1 à SL 4 ?
3. Pourquoi un compte utilisé pour une fonction essentielle ne doit-il pas être verrouillé ?
4. À quelle SR correspond la **segmentation** ? et le **filtrage aux frontières** ?
5. Citez trois exigences qui touchent la **sauvegarde et la reprise**.
6. Que signifie « fermeture sur défaillance » (*fail close*) ?
7. Un système ne peut pas fournir seul une exigence : que fait-on ?

:::debutant Réponses

1. La **SR** est l'exigence de base ; un **RE** est un renforcement qui l'élève pour un niveau supérieur.
2. **SL 1** : l'authentification de base ; **SL 2** : en plus, des identités **uniques** (RE 1) ; **SL 3** : en plus, le **multifacteur** pour l'accès par un réseau non sûr (RE 2) ; **SL 4** : en plus, le multifacteur pour **tous** les accès (RE 3).
3. Parce qu'un verrouillage, même temporaire, pourrait **empêcher l'action** qui protège les personnes ou le procédé (règle de la 3-3, chapitre 4).
4. **SR 5.1** (segmentation du réseau) et **SR 5.2** (protection des frontières de zone).
5. **SR 7.3** (sauvegarde), **SR 7.4** (reprise et reconstitution), **SR 7.5** (alimentation de secours).
6. En cas de panne du dispositif de protection de frontière, il **bloque** les communications plutôt que de les laisser passer.
7. On met en place une **contre-mesure compensatoire** documentée, et on fait approuver le risque résiduel.

:::

---

## Pour continuer

Le [fascicule 5](9-Approfondi_5_Produits_certification_et_cas_pratique.md) traite des produits (4-1, 4-2), de la certification et déroule le cas pratique complet.

## Sources du fascicule

- IEC 62443-3-3:2013, chapitres 4 à 11 et annexes A et B (texte consulté, reformulé ici ; les titres des exigences sont traduits).
- IEC 62443-4-2:2019, chapitre 4 (contraintes communes des composants).
- IEC 62443-3-2:2020, annexe A.
- [Synthèse sur les exigences FR 1 à FR 7](https://teeptrak.com/en/iec-62443-3-3-system-requirements-2026/) (comparaison) ; [niveaux de sécurité et cycle de vie](https://iec62443.au/security-levels.html).
