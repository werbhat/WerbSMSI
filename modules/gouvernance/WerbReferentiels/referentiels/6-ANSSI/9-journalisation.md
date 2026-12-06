<!-- WerbReferentiels – Développé par @WerbHat -->
# Journalisation — architecture d'un système de journalisation (ANSSI)

Synthèse du guide *Recommandations de sécurité pour l'architecture d'un système de journalisation* (ANSSI-PA-012, version 2.0, 28 janvier 2022, 50 pages), publié sous Licence ouverte v2. Il remplace une note technique de 2013. Il décrit **comment collecter, centraliser, protéger et exploiter les journaux** pour pouvoir **détecter** puis **comprendre** un incident. Le guide propose 31 recommandations (R1 à R31, plus quelques variantes), dont celles-ci résument l'essentiel.

:::debutant En termes simples

Un journal, c'est la **boîte noire** d'un système : qui s'est connecté, qui a changé quoi, quand. Sans journaux, on ne sait pas si l'on a été attaqué, ni par où. Mais des journaux qui restent sur la machine attaquée **disparaissent avec elle** : il faut les **envoyer ailleurs**, les **protéger**, les **garder** assez longtemps et **les lire**.

:::

## Sommaire

1. Les prérequis
2. Collecter et centraliser
3. Transférer les journaux
4. Stocker et protéger
5. Externalisation et postes nomades
6. Le socle minimal de journalisation
7. De la journalisation à la détection
8. Les liens avec l'industrie et avec WerbSMSI

## 1. Les prérequis

| Sujet | Idée | Recommandations |
|---|---|---|
| **Fonction de journalisation native** | Choisir des solutions qui savent journaliser ; **activer** la journalisation sur un nombre important d'équipements | R1, R2 |
| **Horodatage** | Horodater chaque événement, avec des paramètres **homogènes** (format, fuseau horaire) | R3, R4 |
| **Synchronisation des horloges** | Toutes les horloges sur des **sources de temps cohérentes**, sans quoi il est impossible de reconstituer l'enchaînement d'un incident | R5 |
| **Politique de journalisation** | Connaître la **granularité** de journalisation de chaque équipement ; journaliser les **empreintes** des fichiers potentiellement malveillants | R6, R7 |
| **Dimensionnement** | **Estimer l'espace disque** dédié aux journaux sur les équipements et la résistance à la charge | R8 |

## 2. Collecter et centraliser

- **Centraliser** les journaux (R9) ; à défaut, au moins les **exporter** vers un autre équipement (R9−).
- Construire un **service résilient** de collecte (R10) et **hiérarchiser** les serveurs du système de journalisation (R11).
- **Contrôler régulièrement la couverture** de la chaîne de collecte : une source qui cesse d'émettre doit se voir (R12).
- **Conserver les journaux dans leur format natif** avant leur transfert (R13).

## 3. Transférer les journaux

| Choix | Recommandation |
|---|---|
| **Temps réel** ou **temps différé** | Privilégier le **temps réel** (R14), le temps différé restant une alternative (R14−) ; décider après analyse de risque (R15) |
| **Fiabilité** et **sécurité** du transfert | Protocoles **fiables** et **sécurisés** (R16, R17) |
| **Bande passante** | Maîtriser le flux consommé par les transferts (R18) |
| **Serveurs de collecte** | **Durcir** et maintenir à jour (R19) ; **cloisonner** dans le système d'information d'administration (R20) ou dans une zone dédiée (R20−) |

## 4. Stocker et protéger

- **Dédier une partition disque** aux journaux (R21) et **superviser l'espace** (R22).
- **Classer** les journaux par thème (R23) ; privilégier une **base de données indexée** (R23+).
- **Rotation** (R24) et **durée de rétention** conforme à la réglementation (R25). La **CNIL** recommande en général une durée de conservation comprise entre **six mois et un an**, jusqu'à **trois ans** dans des cas particuliers ; la détection d'une attaque avérée ou suspectée justifie une conservation plus longue.
- **Restreindre les droits** d'accès en écriture, en suppression et en lecture au strict besoin (R26, R26+, R27).

> Prévoir, dès la conception de toute solution qui génère des journaux, un mécanisme de **suppression automatique** au-delà de la durée de rétention. Les journaux contiennent souvent des **données à caractère personnel** : le règlement général sur la protection des données s'applique à leur conservation.

## 5. Externalisation et postes nomades

- En cas d'externalisation du système d'information, **étudier** un ou plusieurs systèmes de journalisation distincts (R28) et **récupérer** les journaux des interconnexions (R29).
- En cas d'externalisation du stockage ou de la corrélation, **recourir à un prestataire de détection qualifié** (PDIS) (R30).
- **Collecter les journaux des postes nomades** (R31).

## 6. Le socle minimal de journalisation

Le guide fournit une liste de **catégories d'événements** à collecter en priorité, « ni exhaustive ni universelle ». Les catégories sont notamment :

| Domaine | Exemples d'événements |
|---|---|
| **Authentification** | ouvertures de sessions, réussites et échecs, utilisation de privilèges |
| **Gestion des comptes** | création, désactivation, verrouillage ; octroi de privilèges ; ajouts à des groupes ; assignation de rôles ; modification de secrets |
| **Stratégies de sécurité** | modification des paramètres de sécurité et des stratégies d'audit ; effacement de journaux |
| **Accès aux ressources sensibles** | accès ou tentatives d'accès en lecture, écriture, exécution, suppression (volumétrie potentiellement forte) |
| **Activité des processus et des systèmes** | démarrages, arrêts, dysfonctionnements, exécution de scripts (volumétrie potentiellement forte) |

Le guide insiste sur **l'approche progressive** : obtenir vite un **premier ensemble d'événements bien journalisés et exploitables**, même très insuffisant, puis le compléter. Tester chaque ajustement sur peu d'équipements avant de l'étendre, pour ne pas **noyer** le système sous un volume imprévu.

## 7. De la journalisation à la détection

Le guide propose une **progression en quatre étapes** :

1. **Mettre en œuvre** un système de journalisation.
2. **Déployer** un système de **détection** des incidents de sécurité.
3. **Améliorer en continu** : faire évoluer la politique de journalisation selon les **scénarios d'attaque** (exemples Windows et Linux), les alertes du centre de supervision (SOC) et les capacités de détection.
4. **Orienter** les politiques de journalisation et de détection en améliorant la **connaissance du système d'information**.

Il consacre un chapitre aux **aspects juridiques et réglementaires** (intérêt de la journalisation, protection des données personnelles, régimes de conservation propres à certains opérateurs).

## 8. Les liens avec l'industrie et avec WerbSMSI

| Référentiel | Équivalent |
|---|---|
| ANSSI systèmes industriels | R203 à R214 (supervision) et la **liste minimale des événements** à journaliser (annexe C du guide industriel) ; renvoi du guide au document ANSSI sur la **doctrine de détection pour les systèmes industriels** (ANSSI-PA-084) |
| IEC 62443-3-3 | SR 2.8 (événements auditables), SR 2.9 (capacité de stockage), SR 2.11 (horodatage), SR 3.9 (protection des journaux), SR 6.1 (accessibilité), SR 6.2 (surveillance continue) |
| ANSSI hygiène | Mesure 36 (activer et configurer les journaux des composants les plus importants) |
| ReCyF | Objectif 20 : supervision de la sécurité (entités essentielles) |
| WerbSMSI | **WerbExploitation** (journaux, supervision), **WerbPCR** (incidents) |

*Source : ANSSI, **Recommandations de sécurité pour l'architecture d'un système de journalisation**, ANSSI-PA-012, version 2.0, 28/01/2022 (Licence ouverte v2). Synthèse et reformulation de l'auteur ; se reporter au guide officiel pour les recommandations complètes et les illustrations d'architecture.*
