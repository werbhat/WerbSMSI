<!-- WerbReferentiels – Développé par @WerbHat -->
# Annexe A (2/2) : lieux et technologies

Suite des pages détaillées de l'**Annexe A** de l'**ISO/IEC 27001:2022** : les thèmes **physique** (14 mesures) et **technologique** (34 mesures). Le début (organisationnel et humain) est dans [la page précédente](5-Approfondi_4_Annexe_A_organisationnelles_et_personnes.md), avec le mode d'emploi et les nouveautés de 2022.

> Mêmes conventions : intitulé, **en clair**, **preuves typiques**, **équivalent 2013** (guide ISACA 2022, annexe 8.1) et **recoupements** avec les autres référentiels. Reformulations de l'auteur, pas le texte des normes.

:::plus Les mesures techniques et l'industrie

Beaucoup de mesures de ce thème ont un **équivalent direct** dans l'IEC 62443-3-3 (exigences SR) et dans les recommandations de l'ANSSI pour les systèmes industriels : authentification (A.8.5), journalisation (A.8.15), segmentation (A.8.22), sauvegarde (A.8.13), correctifs (A.8.8). Dans un atelier, appliquez-les en tenant compte des **fonctions essentielles** : une mesure de sécurité ne doit pas arrêter la production.

:::


## Sommaire

- Mesures physiques (A.7) : 14 mesures
- Mesures technologiques (A.8) : 34 mesures

## Mesures physiques (A.7)

Elles protègent les **lieux et les équipements** : périmètres, accès, câblage, supports, mise au rebut.

Mesures nouvelles de ce thème : A.7.4.

| Mesure | Intitulé | 2013 |
|---|---|---|
| **A.7.1** | Périmètres de sécurité physique | A.11.1.1 |
| **A.7.2** | Contrôles physiques des accès | A.11.1.2, A.11.1.6 |
| **A.7.3** | Sécurisation des bureaux, salles et installations | A.11.1.3 |
| **A.7.4** | Surveillance de la sécurité physique | nouveau |
| **A.7.5** | Protection contre les menaces physiques et environnementales | A.11.1.4 |
| **A.7.6** | Travail dans les zones sécurisées | A.11.1.5 |
| **A.7.7** | Bureau propre et écran vide | A.11.2.9 |
| **A.7.8** | Emplacement et protection du matériel | A.11.2.1 |
| **A.7.9** | Sécurité des actifs hors des locaux | A.11.2.6 |
| **A.7.10** | Supports de stockage | A.8.3.1, A.8.3.2, A.8.3.3, A.11.2.5 |
| **A.7.11** | Services supports | A.11.2.2 |
| **A.7.12** | Sécurité du câblage | A.11.2.3 |
| **A.7.13** | Maintenance du matériel | A.11.2.4 |
| **A.7.14** | Mise au rebut ou recyclage sécurisé du matériel | A.11.2.7 |

### Les 14 mesures, une par une

#### A.7.1 — Périmètres de sécurité physique

**En clair.** Des périmètres définissent les zones à protéger (informations sensibles, équipements critiques).

**Preuves typiques.** Plans des zones, barrières.

Reprend, en 2013 : A.11.1.1. Recoupements : ANSSI R60 ; hygiène mesure 26 ; ReCyF objectif 6.

#### A.7.2 — Contrôles physiques des accès

**En clair.** L'entrée dans les zones sécurisées est contrôlée (badges, accueil, registre de visiteurs).

**Preuves typiques.** Journaux d'accès, registre des visiteurs.

Reprend, en 2013 : A.11.1.2, A.11.1.6. Recoupements : ANSSI R60 à R63.

#### A.7.3 — Sécurisation des bureaux, salles et installations

**En clair.** Les bureaux, salles et installations sensibles sont conçus et sécurisés contre les accès non autorisés.

**Preuves typiques.** Visites de contrôle, plans.

Reprend, en 2013 : A.11.1.3.

#### A.7.4 — Surveillance de la sécurité physique

**En clair.** Les locaux sont surveillés (détection d'intrusion, vidéoprotection) selon les risques.

**Preuves typiques.** Alarmes, enregistrements, procédures d'alerte.

**Mesure nouvelle en 2022** (sans équivalent dans la version 2013). Recoupements : ANSSI R64, R65.

#### A.7.5 — Protection contre les menaces physiques et environnementales

**En clair.** Protection contre incendie, inondation, foudre, surtension, explosion.

**Preuves typiques.** Systèmes de détection et d'extinction, rapports de maintenance.

Reprend, en 2013 : A.11.1.4.

#### A.7.6 — Travail dans les zones sécurisées

**En clair.** Des règles de comportement dans les zones sécurisées (accompagnement, interdiction d'appareils photo, etc.).

**Preuves typiques.** Consignes affichées.

Reprend, en 2013 : A.11.1.5.

#### A.7.7 — Bureau propre et écran vide

**En clair.** Pas d'informations sensibles laissées sans surveillance ; verrouillage des écrans.

**Preuves typiques.** Règle affichée, contrôles inopinés.

Reprend, en 2013 : A.11.2.9. Recoupements : IEC 62443 SR 2.5 (verrouillage de session).

#### A.7.8 — Emplacement et protection du matériel

**En clair.** Le matériel est installé pour limiter les risques physiques et les accès non autorisés.

**Preuves typiques.** Plans d'installation.

Reprend, en 2013 : A.11.2.1. Recoupements : ANSSI R66, R68.

#### A.7.9 — Sécurité des actifs hors des locaux

**En clair.** Les actifs emportés (portables, supports) sont protégés contre la perte, le vol et l'espionnage.

**Preuves typiques.** Politique des actifs nomades.

Reprend, en 2013 : A.11.2.6. Recoupements : ANSSI hygiène mesure 30.

#### A.7.10 — Supports de stockage

**En clair.** Gestion des supports sur tout leur cycle de vie : acquisition, usage, transport, effacement, destruction.

**Preuves typiques.** Procédure de gestion des supports, bordereaux de destruction.

Reprend, en 2013 : A.8.3.1, A.8.3.2, A.8.3.3, A.11.2.5. Recoupements : ANSSI R174 à R180 ; hygiène mesure 15 ; reconditionnement.

#### A.7.11 — Services supports

**En clair.** Les équipements sont protégés contre les coupures d'électricité et autres défaillances des services supports.

**Preuves typiques.** Onduleurs, groupes, tests.

Reprend, en 2013 : A.11.2.2. Recoupements : IEC 62443 SR 7.5.

#### A.7.12 — Sécurité du câblage

**En clair.** Les câbles d'énergie et de données sont protégés contre l'interception, l'interférence et les dommages.

**Preuves typiques.** Plans de câblage, goulottes protégées.

Reprend, en 2013 : A.11.2.3. Recoupements : ANSSI R70, R71.

#### A.7.13 — Maintenance du matériel

**En clair.** Le matériel est entretenu correctement pour garantir sa disponibilité et son intégrité.

**Preuves typiques.** Contrats et rapports de maintenance.

Reprend, en 2013 : A.11.2.4.

#### A.7.14 — Mise au rebut ou recyclage sécurisé du matériel

**En clair.** Les données sont effacées de façon sûre avant mise au rebut ou réemploi.

**Preuves typiques.** Certificats d'effacement.

Reprend, en 2013 : A.11.2.7. Recoupements : ANSSI reconditionnement ; IEC 62443 SR 4.2.

## Mesures technologiques (A.8)

Elles concernent les **systèmes et les réseaux** : terminaux, droits privilégiés, authentification, malwares, vulnérabilités, sauvegarde, journalisation, réseau, cryptographie, développement, changements.

Mesures nouvelles de ce thème : A.8.9, A.8.10, A.8.11, A.8.12, A.8.16, A.8.23, A.8.28.

| Mesure | Intitulé | 2013 |
|---|---|---|
| **A.8.1** | Terminaux finaux des utilisateurs | A.6.2.1, A.11.2.8 |
| **A.8.2** | Droits d'accès privilégiés | A.9.2.3 |
| **A.8.3** | Restriction d'accès aux informations | A.9.4.1 |
| **A.8.4** | Accès au code source | A.9.4.5 |
| **A.8.5** | Authentification sécurisée | A.9.4.2 |
| **A.8.6** | Dimensionnement | A.12.1.3 |
| **A.8.7** | Protection contre les logiciels malveillants | A.12.2.1 |
| **A.8.8** | Gestion des vulnérabilités techniques | A.12.6.1, A.18.2.3 |
| **A.8.9** | Gestion de la configuration | nouveau |
| **A.8.10** | Suppression d'informations | nouveau |
| **A.8.11** | Masquage des données | nouveau |
| **A.8.12** | Prévention de la fuite de données | nouveau |
| **A.8.13** | Sauvegarde des informations | A.12.3.1 |
| **A.8.14** | Redondance des moyens de traitement de l'information | A.17.2.1 |
| **A.8.15** | Journalisation | A.12.4.1, A.12.4.2, A.12.4.3 |
| **A.8.16** | Activités de surveillance | nouveau |
| **A.8.17** | Synchronisation des horloges | A.12.4.4 |
| **A.8.18** | Utilisation de programmes utilitaires à privilèges | A.9.4.4 |
| **A.8.19** | Installation de logiciels sur les systèmes en exploitation | A.12.5.1, A.12.6.2 |
| **A.8.20** | Sécurité des réseaux | A.13.1.1 |
| **A.8.21** | Sécurité des services réseau | A.13.1.2 |
| **A.8.22** | Cloisonnement des réseaux | A.13.1.3 |
| **A.8.23** | Filtrage web | nouveau |
| **A.8.24** | Utilisation de la cryptographie | A.10.1.1, A.10.1.2 |
| **A.8.25** | Cycle de vie de développement sécurisé | A.14.2.1 |
| **A.8.26** | Exigences de sécurité des applications | A.14.1.2, A.14.1.3 |
| **A.8.27** | Principes d'ingénierie et d'architecture de systèmes sécurisés | A.14.2.5 |
| **A.8.28** | Codage sécurisé | nouveau |
| **A.8.29** | Tests de sécurité dans le développement et l'acceptation | A.14.2.8, A.14.2.9 |
| **A.8.30** | Développement externalisé | A.14.2.7 |
| **A.8.31** | Séparation des environnements de développement, de test et de production | A.12.1.4, A.14.2.6 |
| **A.8.32** | Gestion des changements | A.12.1.2, A.14.2.2, A.14.2.3, A.14.2.4 |
| **A.8.33** | Informations de test | A.14.3.1 |
| **A.8.34** | Protection des systèmes d'information pendant les tests d'audit | A.12.7.1 |

### Les 34 mesures, une par une

#### A.8.1 — Terminaux finaux des utilisateurs

**En clair.** Les postes, portables et mobiles sont configurés et protégés (chiffrement, verrouillage, mises à jour).

**Preuves typiques.** Standards de configuration, gestion de parc.

Reprend, en 2013 : A.6.2.1, A.11.2.8. Recoupements : ANSSI hygiène mesures 14, 16, 30 à 33 ; WerbAssets.

#### A.8.2 — Droits d'accès privilégiés

**En clair.** Les droits d'administration sont limités, attribués par autorisation et revus.

**Preuves typiques.** Liste des comptes à privilèges, revues.

Reprend, en 2013 : A.9.2.3. Recoupements : ANSSI hygiène mesure 5 ; R89 ; WerbExploitation (comptes à privilège).

#### A.8.3 — Restriction d'accès aux informations

**En clair.** L'accès aux informations et aux fonctions est limité selon la politique de contrôle d'accès.

**Preuves typiques.** Droits par ressource, revues.

Reprend, en 2013 : A.9.4.1. Recoupements : IEC 62443 SR 2.1.

#### A.8.4 — Accès au code source

**En clair.** L'accès au code source, aux outils et aux bibliothèques est strictement contrôlé.

**Preuves typiques.** Gestion des droits sur les dépôts.

Reprend, en 2013 : A.9.4.5. Recoupements : ANSSI R192.

#### A.8.5 — Authentification sécurisée

**En clair.** Des mécanismes d'authentification proportionnés au risque (multifacteur pour les accès sensibles).

**Preuves typiques.** Configuration de l'authentification forte.

Reprend, en 2013 : A.9.4.2. Recoupements : ANSSI hygiène mesure 13 ; R99 ; IEC 62443 SR 1.1 ; ReCyF objectifs 8, 10.

#### A.8.6 — Dimensionnement

**En clair.** Les ressources (capacité, performance) sont surveillées et ajustées aux besoins actuels et futurs.

**Preuves typiques.** Rapports de capacité.

Reprend, en 2013 : A.12.1.3. Recoupements : IEC 62443 SR 7.2.

#### A.8.7 — Protection contre les logiciels malveillants

**En clair.** Protection technique (anti-malware, liste d'applications autorisées) et sensibilisation des utilisateurs.

**Preuves typiques.** Solution déployée, rapports.

Reprend, en 2013 : A.12.2.1. Recoupements : ANSSI R161 ; IEC 62443 SR 3.2 ; ReCyF objectif 9.

#### A.8.8 — Gestion des vulnérabilités techniques

**En clair.** Les vulnérabilités sont recherchées, évaluées et corrigées dans des délais définis.

**Preuves typiques.** Processus de gestion des vulnérabilités, rapports de correctifs.

Reprend, en 2013 : A.12.6.1, A.18.2.3. Recoupements : WerbExploitation (mises à jour) ; ANSSI R168 à R173 ; IEC TR 62443-2-3.

#### A.8.9 — Gestion de la configuration

**En clair.** Les configurations (matériel, logiciels, services, réseaux) sont définies, documentées, mises en œuvre, surveillées et revues.

**Preuves typiques.** Référentiels de configuration, relevés.

**Mesure nouvelle en 2022** (sans équivalent dans la version 2013). Recoupements : IEC 62443 SR 7.6 ; ANSSI R159 ; ReCyF objectif 18.

#### A.8.10 — Suppression d'informations

**En clair.** Les informations devenues inutiles sont supprimées de façon à ne pas rester récupérables.

**Preuves typiques.** Procédure de suppression, preuves d'effacement.

**Mesure nouvelle en 2022** (sans équivalent dans la version 2013). Recoupements : IEC 62443 SR 4.2.

#### A.8.11 — Masquage des données

**En clair.** Les données sensibles sont masquées (pseudonymisation, anonymisation) lorsque l'usage ne nécessite pas leur valeur réelle.

**Preuves typiques.** Règles de masquage.

**Mesure nouvelle en 2022** (sans équivalent dans la version 2013). Recoupements : WerbRGPD.

#### A.8.12 — Prévention de la fuite de données

**En clair.** Des mesures détectent et empêchent la sortie non autorisée d'informations sensibles.

**Preuves typiques.** Solutions et règles de prévention des fuites.

**Mesure nouvelle en 2022** (sans équivalent dans la version 2013).

#### A.8.13 — Sauvegarde des informations

**En clair.** Des copies de sauvegarde sont réalisées, protégées et testées selon une politique.

**Preuves typiques.** Politique de sauvegarde, tests de restauration.

Reprend, en 2013 : A.12.3.1. Recoupements : ANSSI sauvegarde ; R8 à R11 ; IEC 62443 SR 7.3 ; WerbExploitation.

#### A.8.14 — Redondance des moyens de traitement de l'information

**En clair.** Une redondance suffisante répond aux exigences de disponibilité.

**Preuves typiques.** Architecture redondante, essais de bascule.

Reprend, en 2013 : A.17.2.1. Recoupements : IEC 62443 SR 7.1.

#### A.8.15 — Journalisation

**En clair.** Les événements sont enregistrés, protégés et analysés.

**Preuves typiques.** Politique de journalisation, journaux conservés.

Reprend, en 2013 : A.12.4.1, A.12.4.2, A.12.4.3. Recoupements : ANSSI journalisation ; hygiène mesure 36 ; IEC 62443 SR 2.8 ; ReCyF objectif 20.

#### A.8.16 — Activités de surveillance

**En clair.** Les réseaux, systèmes et applications sont surveillés pour détecter des comportements anormaux.

**Preuves typiques.** Outils de supervision, alertes traitées.

**Mesure nouvelle en 2022** (sans équivalent dans la version 2013). Recoupements : ANSSI doctrine de détection ; IEC 62443 SR 6.2.

#### A.8.17 — Synchronisation des horloges

**En clair.** Les horloges de tous les systèmes sont synchronisées sur des sources de temps de référence.

**Preuves typiques.** Configuration de l'heure.

Reprend, en 2013 : A.12.4.4. Recoupements : IEC 62443 SR 2.11.

#### A.8.18 — Utilisation de programmes utilitaires à privilèges

**En clair.** L'usage des utilitaires capables de contourner les mesures de sécurité est restreint et contrôlé.

**Preuves typiques.** Liste des utilitaires autorisés.

Reprend, en 2013 : A.9.4.4.

#### A.8.19 — Installation de logiciels sur les systèmes en exploitation

**En clair.** L'installation de logiciels en production est maîtrisée par des règles et procédures.

**Preuves typiques.** Procédure de mise en production.

Reprend, en 2013 : A.12.5.1, A.12.6.2. Recoupements : ANSSI R161 ; IEC 62443 SR 7.7.

#### A.8.20 — Sécurité des réseaux

**En clair.** Les réseaux sont gérés et contrôlés pour protéger les informations.

**Preuves typiques.** Schémas, configurations.

Reprend, en 2013 : A.13.1.1. Recoupements : ANSSI R101 à R128 ; IEC 62443 FR 5.

#### A.8.21 — Sécurité des services réseau

**En clair.** Les mécanismes de sécurité et les niveaux de service des services réseau sont identifiés et inclus dans les accords.

**Preuves typiques.** Contrats de services réseau.

Reprend, en 2013 : A.13.1.2.

#### A.8.22 — Cloisonnement des réseaux

**En clair.** Les groupes de services, d'utilisateurs et de systèmes sont séparés dans des réseaux distincts.

**Preuves typiques.** Zones et règles de filtrage.

Reprend, en 2013 : A.13.1.3. Recoupements : ANSSI hygiène mesure 19 ; IEC 62443 SR 5.1 ; WerbMap.

#### A.8.23 — Filtrage web

**En clair.** L'accès à des sites externes est géré pour réduire l'exposition au contenu malveillant.

**Preuves typiques.** Configuration du filtrage.

**Mesure nouvelle en 2022** (sans équivalent dans la version 2013). Recoupements : ANSSI hygiène mesure 22.

#### A.8.24 — Utilisation de la cryptographie

**En clair.** Des règles d'usage de la cryptographie, y compris la gestion des clés, sont définies et appliquées.

**Preuves typiques.** Politique de cryptographie, gestion des clés.

Reprend, en 2013 : A.10.1.1, A.10.1.2. Recoupements : IEC 62443 SR 4.3.

#### A.8.25 — Cycle de vie de développement sécurisé

**En clair.** Des règles de développement sécurisé couvrent toutes les phases du cycle de vie.

**Preuves typiques.** Procédure de développement sécurisé.

Reprend, en 2013 : A.14.2.1. Recoupements : IEC 62443-4-1.

#### A.8.26 — Exigences de sécurité des applications

**En clair.** Les exigences de sécurité sont identifiées et approuvées dès l'acquisition ou le développement d'une application.

**Preuves typiques.** Spécifications de sécurité.

Reprend, en 2013 : A.14.1.2, A.14.1.3. Recoupements : IEC 62443-4-1 (SR).

#### A.8.27 — Principes d'ingénierie et d'architecture de systèmes sécurisés

**En clair.** Des principes d'ingénierie sécurisée sont établis, documentés et appliqués.

**Preuves typiques.** Principes d'architecture.

Reprend, en 2013 : A.14.2.5. Recoupements : IEC 62443-4-1 (SD).

#### A.8.28 — Codage sécurisé

**En clair.** Des principes de codage sécurisé sont appliqués au développement logiciel.

**Preuves typiques.** Normes de codage, revues de code.

**Mesure nouvelle en 2022** (sans équivalent dans la version 2013). Recoupements : ANSSI R194, R200.

#### A.8.29 — Tests de sécurité dans le développement et l'acceptation

**En clair.** Des tests de sécurité sont intégrés au cycle de développement et à la réception.

**Preuves typiques.** Plans et rapports de tests.

Reprend, en 2013 : A.14.2.8, A.14.2.9. Recoupements : IEC 62443-4-1 (SVV).

#### A.8.30 — Développement externalisé

**En clair.** Le développement externalisé est dirigé, surveillé et revu.

**Preuves typiques.** Contrats, revues de livrables.

Reprend, en 2013 : A.14.2.7. Recoupements : ANSSI R33, R34.

#### A.8.31 — Séparation des environnements de développement, de test et de production

**En clair.** Les environnements sont séparés et sécurisés.

**Preuves typiques.** Architecture des environnements.

Reprend, en 2013 : A.12.1.4, A.14.2.6. Recoupements : ANSSI R195.

#### A.8.32 — Gestion des changements

**En clair.** Les changements aux moyens de traitement et aux systèmes sont soumis à une procédure.

**Preuves typiques.** Procédure de gestion des changements, demandes de changement.

Reprend, en 2013 : A.12.1.2, A.14.2.2, A.14.2.3, A.14.2.4. Recoupements : WerbExploitation (changements) ; ANSSI R50 à R53.

#### A.8.33 — Informations de test

**En clair.** Les données de test sont choisies, protégées et gérées avec soin.

**Preuves typiques.** Règles sur les données de test.

Reprend, en 2013 : A.14.3.1.

#### A.8.34 — Protection des systèmes d'information pendant les tests d'audit

**En clair.** Les tests et activités d'audit sont planifiés et convenus pour limiter l'impact sur la production.

**Preuves typiques.** Plan d'audit, accord des responsables.

Reprend, en 2013 : A.12.7.1.


## Pour continuer

- [Les clauses 4 à 10](3-Approfondi_2_Les_clauses_4_a_10.md) : le système de management qui entoure les mesures.
- [Gérer les risques](4-Approfondi_3_Gerer_les_risques_27005.md) : comment choisir les mesures.
- [Mettre en œuvre, auditer, certifier](7-Approfondi_6_Mettre_en_oeuvre_auditer_certifier.md) : la déclaration d'applicabilité en pratique.

*Sources : ISO/IEC 27001:2022, Annexe A (intitulés et correspondances relevés dans le guide d'implémentation ISACA Germany Chapter, 2022, annexe 8.1) ; ISO/IEC 27002:2022. Explications, preuves typiques et recoupements : synthèse de l'auteur.*
