<!-- WerbReferentiels – Développé par @WerbHat -->
# Annexe A (1/2) : organisation et personnes

Pages détaillées de l'**Annexe A** de l'**ISO/IEC 27001:2022** : les **93 mesures** (références A.5.1 à A.8.34), reprises de l'**ISO/IEC 27002:2022**. Cette page traite les thèmes **organisationnel** (37 mesures) et **humain** (8 mesures). L'autre moitié, **physique** (14) et **technologique** (34), est dans [la page suivante](6-Approfondi_5_Annexe_A_physiques_et_technologiques.md).

> **Ce que l'on trouve ici.** Pour chaque mesure : son **intitulé**, ce qu'elle demande **en clair**, les **preuves** qu'un auditeur attend typiquement, les **correspondances avec la version 2013** (relevées dans le guide d'implémentation ISACA 2022, annexe 8.1) et des **recoupements** avec les autres référentiels de WerbSMSI. Les explications sont une **reformulation** de l'auteur, **pas le texte de la norme** : les normes ISO sont payantes et protégées. Pour décider d'une conformité, il faut l'ISO/IEC 27001:2022 et l'ISO/IEC 27002:2022.

:::debutant En termes simples

L'Annexe A n'est pas une liste à appliquer en bloc. C'est un **catalogue** : à partir de **vos risques** (voir [Gérer les risques](4-Approfondi_3_Gerer_les_risques_27005.md)), vous décidez quelles mesures vous retenez et lesquelles vous écartez **en le justifiant**. Cette décision s'écrit dans la **déclaration d'applicabilité** (DdA, ou *SoA*).

:::

## À savoir avant de lire

- La version 2013 comptait **114 mesures** en **14 domaines** (A.5 à A.18) ; la version 2022 en compte **93**, regroupées en **4 thèmes** (organisationnelles, personnes, physiques, technologiques).
- **11 mesures sont nouvelles** : A.5.7 (renseignements sur les menaces), A.5.23 (nuage), A.5.30 (préparation des TIC à la continuité), A.7.4 (surveillance physique), A.8.9 (gestion de la configuration), A.8.10 (suppression d'informations), A.8.11 (masquage), A.8.12 (prévention des fuites), A.8.16 (surveillance), A.8.23 (filtrage web), A.8.28 (codage sécurisé).
- Beaucoup de mesures 2022 **fusionnent** plusieurs mesures 2013 (colonne « 2013 »).
- La norme **ne demande pas** d'appliquer les 93 : elle demande de **comparer** vos mesures nécessaires à celles de l'Annexe A pour vérifier qu'aucune n'a été oubliée, puis de justifier les exclusions.


## Sommaire

- Mesures organisationnelles (A.5) : 37 mesures
- Mesures liées aux personnes (A.6) : 8 mesures

## Mesures organisationnelles (A.5)

Elles fixent les **règles du jeu** : politiques, rôles, gestion des actifs et des accès, fournisseurs, incidents, continuité, conformité. C'est le plus gros thème (37 mesures).

Mesures nouvelles de ce thème : A.5.7, A.5.23, A.5.30.

| Mesure | Intitulé | 2013 |
|---|---|---|
| **A.5.1** | Politiques de sécurité de l'information | A.5.1.1, A.5.1.2 |
| **A.5.2** | Fonctions et responsabilités liées à la sécurité de l'information | A.6.1.1 |
| **A.5.3** | Séparation des tâches | A.6.1.2 |
| **A.5.4** | Responsabilités de la direction | A.7.2.1 |
| **A.5.5** | Contacts avec les autorités | A.6.1.3 |
| **A.5.6** | Contacts avec des groupes d'intérêt spécifiques | A.6.1.4 |
| **A.5.7** | Renseignements sur les menaces | nouveau |
| **A.5.8** | Sécurité de l'information dans la gestion de projet | A.6.1.5, A.14.1.1 |
| **A.5.9** | Inventaire des informations et autres actifs associés | A.8.1.1, A.8.1.2 |
| **A.5.10** | Utilisation correcte des informations et autres actifs associés | A.8.1.3, A.8.2.3 |
| **A.5.11** | Restitution des actifs | A.8.1.4 |
| **A.5.12** | Classification des informations | A.8.2.1 |
| **A.5.13** | Marquage des informations | A.8.2.2 |
| **A.5.14** | Transfert des informations | A.13.2.1, A.13.2.2, A.13.2.3 |
| **A.5.15** | Contrôle d'accès | A.9.1.1, A.9.1.2 |
| **A.5.16** | Gestion des identités | A.9.2.1 |
| **A.5.17** | Informations d'authentification | A.9.2.4, A.9.3.1, A.9.4.3 |
| **A.5.18** | Droits d'accès | A.9.2.2, A.9.2.5, A.9.2.6 |
| **A.5.19** | Sécurité de l'information dans les relations avec les fournisseurs | A.15.1.1 |
| **A.5.20** | Prise en compte de la sécurité dans les accords avec les fournisseurs | A.15.1.2 |
| **A.5.21** | Gestion de la sécurité dans la chaîne d'approvisionnement TIC | A.15.1.3 |
| **A.5.22** | Surveillance, revue et gestion du changement des services fournisseurs | A.15.2.1, A.15.2.2 |
| **A.5.23** | Sécurité de l'information pour l'utilisation de services en nuage | nouveau |
| **A.5.24** | Planification et préparation de la gestion des incidents | A.16.1.1 |
| **A.5.25** | Appréciation des événements et décision | A.16.1.4 |
| **A.5.26** | Réponse aux incidents | A.16.1.5 |
| **A.5.27** | Enseignements tirés des incidents | A.16.1.6 |
| **A.5.28** | Collecte de preuves | A.16.1.7 |
| **A.5.29** | Sécurité de l'information pendant une perturbation | A.17.1.1, A.17.1.2, A.17.1.3 |
| **A.5.30** | Préparation des TIC pour la continuité d'activité | nouveau |
| **A.5.31** | Exigences légales, statutaires, réglementaires et contractuelles | A.18.1.1, A.18.1.5 |
| **A.5.32** | Droits de propriété intellectuelle | A.18.1.2 |
| **A.5.33** | Protection des enregistrements | A.18.1.3 |
| **A.5.34** | Protection de la vie privée et des données à caractère personnel | A.18.1.4 |
| **A.5.35** | Revue indépendante de la sécurité de l'information | A.18.2.1 |
| **A.5.36** | Conformité aux politiques, règles et normes de sécurité de l'information | A.18.2.2, A.18.2.3 |
| **A.5.37** | Procédures d'exploitation documentées | A.12.1.1 |

### Les 37 mesures, une par une

#### A.5.1 — Politiques de sécurité de l'information

**En clair.** Une politique générale approuvée par la direction, puis des politiques par thème (accès, sauvegarde, cryptographie, télétravail…), communiquées et revues.

**Preuves typiques.** Politique signée, liste des politiques thématiques, accusés de lecture, dates de revue.

Reprend, en 2013 : A.5.1.1, A.5.1.2. Recoupements : WerbGouvernance (politique, politiques thématiques) ; ReCyF objectif 2.

#### A.5.2 — Fonctions et responsabilités liées à la sécurité de l'information

**En clair.** Les rôles de sécurité sont définis, attribués et connus : responsable sécurité, propriétaires de risques et d'actifs, administrateurs.

**Preuves typiques.** Matrice des rôles (RACI), lettres de mission, organigramme.

Reprend, en 2013 : A.6.1.1. Recoupements : WerbGouvernance (rôles) ; ANSSI R1, R2.

#### A.5.3 — Séparation des tâches

**En clair.** Les tâches et responsabilités incompatibles sont réparties pour qu'une seule personne ne puisse pas, seule, commettre ou masquer une erreur ou une fraude.

**Preuves typiques.** Matrice de séparation des tâches, droits d'accès par rôle.

Reprend, en 2013 : A.6.1.2. Recoupements : IEC 62443 SR 2.1 (RE de double approbation).

#### A.5.4 — Responsabilités de la direction

**En clair.** La direction exige de tous l'application des politiques et des procédures, et montre l'exemple.

**Preuves typiques.** Communications de la direction, objectifs, comptes rendus de revue.

Reprend, en 2013 : A.7.2.1. Recoupements : Clause 5 ; ANSSI hygiène mesure 39.

#### A.5.5 — Contacts avec les autorités

**En clair.** On sait qui contacter et comment (CERT, régulateur, police, protection des données) en cas d'incident ou de question réglementaire.

**Preuves typiques.** Annuaire des contacts, procédure de déclaration.

Reprend, en 2013 : A.6.1.3. Recoupements : ANSSI fiches réflexes ; NIS2.

#### A.5.6 — Contacts avec des groupes d'intérêt spécifiques

**En clair.** Participation à des communautés, forums ou associations spécialisés pour rester informé des menaces et des bonnes pratiques.

**Preuves typiques.** Liste des abonnements et groupes, comptes rendus de veille.

Reprend, en 2013 : A.6.1.4. Recoupements : WerbVeille.

#### A.5.7 — Renseignements sur les menaces

**En clair.** Collecter et analyser des informations sur les menaces (sources de renseignement, bulletins) pour adapter les mesures.

**Preuves typiques.** Sources de veille, rapports d'analyse, actions déclenchées.

**Mesure nouvelle en 2022** (sans équivalent dans la version 2013). Recoupements : WerbVeille ; ReCyF objectif 12.

#### A.5.8 — Sécurité de l'information dans la gestion de projet

**En clair.** La sécurité est prise en compte dans chaque projet, dès le début : exigences, risques, validation avant mise en production.

**Preuves typiques.** Check-list sécurité de projet, analyses de risques de projet.

Reprend, en 2013 : A.6.1.5, A.14.1.1. Recoupements : ANSSI R27 à R32 (cycle de vie industriel).

#### A.5.9 — Inventaire des informations et autres actifs associés

**En clair.** Une liste à jour des informations et des actifs qui les traitent, chacun avec un propriétaire.

**Preuves typiques.** Inventaire des actifs avec propriétaires.

Reprend, en 2013 : A.8.1.1, A.8.1.2. Recoupements : WerbAssets, WerbMap ; ANSSI R4 à R6 ; IEC 62443 SR 7.8 ; ReCyF objectif 1.

#### A.5.10 — Utilisation correcte des informations et autres actifs associés

**En clair.** Des règles d'usage acceptable des informations et des actifs, connues des utilisateurs.

**Preuves typiques.** Charte d'utilisation signée.

Reprend, en 2013 : A.8.1.3, A.8.2.3. Recoupements : Charte utilisateur (WerbGouvernance).

#### A.5.11 — Restitution des actifs

**En clair.** Quand une personne part ou change de rôle, elle restitue les actifs de l'organisation.

**Preuves typiques.** Procédure de départ, bordereaux de restitution.

Reprend, en 2013 : A.8.1.4. Recoupements : ANSSI hygiène mesure 6.

#### A.5.12 — Classification des informations

**En clair.** Les informations sont classées selon leur sensibilité (confidentialité, intégrité, disponibilité) et leur importance pour l'organisation.

**Preuves typiques.** Politique de classification, exemples classés.

Reprend, en 2013 : A.8.2.1. Recoupements : ReCyF objectif 5.

#### A.5.13 — Marquage des informations

**En clair.** Les informations sont étiquetées selon leur classification, pour que chacun sache comment les traiter.

**Preuves typiques.** Procédure de marquage, documents marqués.

Reprend, en 2013 : A.8.2.2.

#### A.5.14 — Transfert des informations

**En clair.** Des règles, procédures ou accords encadrent chaque mode de transfert (messagerie, partage de fichiers, supports, échanges avec les tiers).

**Preuves typiques.** Règles de transfert, accords d'échange, chiffrement.

Reprend, en 2013 : A.13.2.1, A.13.2.2, A.13.2.3. Recoupements : ANSSI hygiène mesure 18.

#### A.5.15 — Contrôle d'accès

**En clair.** Des règles d'accès aux informations et aux ressources, fondées sur le besoin d'en connaître et le moindre privilège.

**Preuves typiques.** Politique de contrôle d'accès, matrices d'accès.

Reprend, en 2013 : A.9.1.1, A.9.1.2. Recoupements : WerbExploitation (matrices d'accès) ; ANSSI R83 à R92 ; IEC 62443 FR 2.

#### A.5.16 — Gestion des identités

**En clair.** Cycle de vie complet des identités : création, modification, désactivation, avec un identifiant unique par personne.

**Preuves typiques.** Procédure arrivée-départ, journal des identités.

Reprend, en 2013 : A.9.2.1. Recoupements : ANSSI hygiène mesure 6, 8 ; ReCyF objectif 10 ; IEC 62443 SR 1.3, 1.4.

#### A.5.17 — Informations d'authentification

**En clair.** Attribution et gestion des secrets d'authentification (mots de passe, clés, jetons) : initialisation, changement, protection.

**Preuves typiques.** Politique de mots de passe, procédure de réinitialisation.

Reprend, en 2013 : A.9.2.4, A.9.3.1, A.9.4.3. Recoupements : ANSSI hygiène mesures 10 à 13 ; IEC 62443 SR 1.5, 1.7.

#### A.5.18 — Droits d'accès

**En clair.** Les droits sont attribués, revus et retirés selon les règles ; revue périodique des droits.

**Preuves typiques.** Demandes d'accès approuvées, revues périodiques.

Reprend, en 2013 : A.9.2.2, A.9.2.5, A.9.2.6. Recoupements : ANSSI R85, R90 ; WerbExploitation (comptes).

#### A.5.19 — Sécurité de l'information dans les relations avec les fournisseurs

**En clair.** Des exigences de sécurité définies pour chaque type de fournisseur, selon les risques.

**Preuves typiques.** Politique fournisseurs, classification des fournisseurs.

Reprend, en 2013 : A.15.1.1. Recoupements : WerbPresta ; ReCyF objectif 3.

#### A.5.20 — Prise en compte de la sécurité dans les accords avec les fournisseurs

**En clair.** Les exigences de sécurité figurent dans les contrats (confidentialité, incidents, audit, sous-traitance).

**Preuves typiques.** Clauses contractuelles, cahier d'exigences.

Reprend, en 2013 : A.15.1.2. Recoupements : WerbPresta ; IEC 62443-2-4.

#### A.5.21 — Gestion de la sécurité dans la chaîne d'approvisionnement TIC

**En clair.** Les risques de la chaîne d'approvisionnement des produits et services numériques sont maîtrisés.

**Preuves typiques.** Exigences d'achat, évaluations de fournisseurs.

Reprend, en 2013 : A.15.1.3. Recoupements : CRA ; IEC 62443-4-1 ; ANSSI R41.

#### A.5.22 — Surveillance, revue et gestion du changement des services fournisseurs

**En clair.** Les services des fournisseurs sont suivis (niveaux de service, incidents) et leurs changements évalués.

**Preuves typiques.** Revues de fournisseurs, comptes rendus de réunions.

Reprend, en 2013 : A.15.2.1, A.15.2.2. Recoupements : WerbPresta.

#### A.5.23 — Sécurité de l'information pour l'utilisation de services en nuage

**En clair.** Des règles pour acquérir, utiliser, gérer et quitter des services en nuage, avec partage clair des responsabilités.

**Preuves typiques.** Politique du nuage, contrats, sécurité du fournisseur.

**Mesure nouvelle en 2022** (sans équivalent dans la version 2013). Recoupements : SecNumCloud ; ISO/IEC 27017.

#### A.5.24 — Planification et préparation de la gestion des incidents

**En clair.** Rôles, procédures et moyens définis à l'avance pour gérer les incidents.

**Preuves typiques.** Procédure de gestion des incidents, équipe désignée.

Reprend, en 2013 : A.16.1.1. Recoupements : WerbPCR ; ANSSI R79 à R82 ; hygiène mesure 40.

#### A.5.25 — Appréciation des événements et décision

**En clair.** Chaque événement signalé est évalué pour décider s'il s'agit d'un incident et le classer.

**Preuves typiques.** Grille de qualification, registre des événements.

Reprend, en 2013 : A.16.1.4. Recoupements : ANSSI fiches réflexes (qualification).

#### A.5.26 — Réponse aux incidents

**En clair.** Les incidents sont traités selon les procédures : contenir, éradiquer, rétablir.

**Preuves typiques.** Rapports d'incident, journal des actions.

Reprend, en 2013 : A.16.1.5. Recoupements : ANSSI fiches réflexes (endiguement).

#### A.5.27 — Enseignements tirés des incidents

**En clair.** Chaque incident sert à améliorer les mesures et les procédures.

**Preuves typiques.** Retours d'expérience, actions d'amélioration.

Reprend, en 2013 : A.16.1.6. Recoupements : Clause 10.

#### A.5.28 — Collecte de preuves

**En clair.** Les éléments utiles à l'analyse ou à un contentieux sont identifiés, collectés et conservés de façon exploitable.

**Preuves typiques.** Procédure de préservation des preuves, chaîne de conservation.

Reprend, en 2013 : A.16.1.7.

#### A.5.29 — Sécurité de l'information pendant une perturbation

**En clair.** La sécurité est maintenue à un niveau approprié en cas de crise ou d'interruption.

**Preuves typiques.** Plans de continuité intégrant la sécurité.

Reprend, en 2013 : A.17.1.1, A.17.1.2, A.17.1.3. Recoupements : WerbPCR ; ReCyF objectif 13.

#### A.5.30 — Préparation des TIC pour la continuité d'activité

**En clair.** Les systèmes d'information sont préparés (objectifs de reprise, redondance, tests) pour soutenir la continuité.

**Preuves typiques.** Objectifs de reprise, tests de reprise.

**Mesure nouvelle en 2022** (sans équivalent dans la version 2013). Recoupements : ANSSI sauvegarde ; IEC 62443 SR 7.4.

#### A.5.31 — Exigences légales, statutaires, réglementaires et contractuelles

**En clair.** Les textes applicables sont identifiés et suivis : droit, régulateurs, clients.

**Preuves typiques.** Registre de conformité, veille réglementaire.

Reprend, en 2013 : A.18.1.1, A.18.1.5. Recoupements : WerbNIS2, WerbRGPD, WerbReferentiels.

#### A.5.32 — Droits de propriété intellectuelle

**En clair.** Les droits de propriété intellectuelle (licences, logiciels) sont respectés.

**Preuves typiques.** Registre des licences.

Reprend, en 2013 : A.18.1.2. Recoupements : WerbExploitation (coûts, licences).

#### A.5.33 — Protection des enregistrements

**En clair.** Les enregistrements (journaux, contrats, preuves) sont protégés contre la perte, l'altération et l'accès non autorisé.

**Preuves typiques.** Politique de conservation et d'archivage.

Reprend, en 2013 : A.18.1.3. Recoupements : ANSSI journalisation.

#### A.5.34 — Protection de la vie privée et des données à caractère personnel

**En clair.** Les exigences de protection des données personnelles sont identifiées et respectées.

**Preuves typiques.** Registre des traitements, procédures.

Reprend, en 2013 : A.18.1.4. Recoupements : WerbRGPD.

#### A.5.35 — Revue indépendante de la sécurité de l'information

**En clair.** Une revue indépendante, à intervalles planifiés ou après un changement important, évalue l'approche de la sécurité.

**Preuves typiques.** Rapports d'audit indépendants.

Reprend, en 2013 : A.18.2.1. Recoupements : Clause 9.2 ; ReCyF objectif 17.

#### A.5.36 — Conformité aux politiques, règles et normes de sécurité de l'information

**En clair.** Les responsables vérifient régulièrement que leurs domaines respectent les politiques et les normes.

**Preuves typiques.** Revues de conformité, contrôles techniques.

Reprend, en 2013 : A.18.2.2, A.18.2.3. Recoupements : WerbGouvernance.

#### A.5.37 — Procédures d'exploitation documentées

**En clair.** Les procédures d'exploitation sont écrites, tenues à jour et accessibles à ceux qui en ont besoin.

**Preuves typiques.** Procédures validées.

Reprend, en 2013 : A.12.1.1. Recoupements : WerbGouvernance (procédures).

## Mesures liées aux personnes (A.6)

Elles traitent l'**humain** : recrutement, contrats, sensibilisation, discipline, départ, télétravail, signalement.

Mesures nouvelles de ce thème : aucune.

| Mesure | Intitulé | 2013 |
|---|---|---|
| **A.6.1** | Sélection des candidats | A.7.1.1 |
| **A.6.2** | Conditions d'embauche | A.7.1.2 |
| **A.6.3** | Sensibilisation, apprentissage et formation à la sécurité de l'information | A.7.2.2 |
| **A.6.4** | Processus disciplinaire | A.7.2.3 |
| **A.6.5** | Responsabilités après la fin ou le changement d'un emploi | A.7.3.1 |
| **A.6.6** | Accords de confidentialité ou de non-divulgation | A.13.2.4 |
| **A.6.7** | Travail à distance | A.6.2.2 |
| **A.6.8** | Signalement des événements de sécurité de l'information | A.16.1.2, A.16.1.3 |

### Les 8 mesures, une par une

#### A.6.1 — Sélection des candidats

**En clair.** Vérifications des antécédents avant l'embauche, proportionnées aux risques, dans le respect de la loi.

**Preuves typiques.** Procédure de recrutement, vérifications.

Reprend, en 2013 : A.7.1.1.

#### A.6.2 — Conditions d'embauche

**En clair.** Les contrats précisent les responsabilités de chacun en matière de sécurité de l'information.

**Preuves typiques.** Contrats, clauses de confidentialité.

Reprend, en 2013 : A.7.1.2.

#### A.6.3 — Sensibilisation, apprentissage et formation à la sécurité de l'information

**En clair.** Tout le personnel est sensibilisé, formé et tenu informé des évolutions, selon son rôle.

**Preuves typiques.** Plan de sensibilisation, présences, évaluations.

Reprend, en 2013 : A.7.2.2. Recoupements : WerbAcademie, WerbCyberArcade ; ANSSI hygiène mesures 1, 2.

#### A.6.4 — Processus disciplinaire

**En clair.** Un processus formalisé pour traiter les violations des règles de sécurité.

**Preuves typiques.** Règlement intérieur, processus disciplinaire.

Reprend, en 2013 : A.7.2.3.

#### A.6.5 — Responsabilités après la fin ou le changement d'un emploi

**En clair.** Les obligations qui continuent après le départ (confidentialité) sont rappelées ; les accès sont retirés.

**Preuves typiques.** Procédure de départ.

Reprend, en 2013 : A.7.3.1. Recoupements : ANSSI hygiène mesure 6.

#### A.6.6 — Accords de confidentialité ou de non-divulgation

**En clair.** Des accords signés avec le personnel et les tiers qui accèdent à des informations sensibles.

**Preuves typiques.** Accords signés, revus périodiquement.

Reprend, en 2013 : A.13.2.4.

#### A.6.7 — Travail à distance

**En clair.** Des mesures protègent les informations accessibles ou traitées en dehors des locaux.

**Preuves typiques.** Politique de télétravail, VPN, chiffrement.

Reprend, en 2013 : A.6.2.2. Recoupements : ANSSI hygiène mesures 30 à 33 ; ReCyF objectif 8.

#### A.6.8 — Signalement des événements de sécurité de l'information

**En clair.** Un canal simple permet à chacun de signaler rapidement tout événement ou faiblesse observé.

**Preuves typiques.** Procédure de signalement, registre.

Reprend, en 2013 : A.16.1.2, A.16.1.3. Recoupements : WerbPCR.


## Pour continuer

- [Les clauses 4 à 10](3-Approfondi_2_Les_clauses_4_a_10.md) : le système de management qui entoure les mesures.
- [Gérer les risques](4-Approfondi_3_Gerer_les_risques_27005.md) : comment choisir les mesures.
- [Mettre en œuvre, auditer, certifier](7-Approfondi_6_Mettre_en_oeuvre_auditer_certifier.md) : la déclaration d'applicabilité en pratique.

*Sources : ISO/IEC 27001:2022, Annexe A (intitulés et correspondances relevés dans le guide d'implémentation ISACA Germany Chapter, 2022, annexe 8.1) ; ISO/IEC 27002:2022. Explications, preuves typiques et recoupements : synthèse de l'auteur.*
