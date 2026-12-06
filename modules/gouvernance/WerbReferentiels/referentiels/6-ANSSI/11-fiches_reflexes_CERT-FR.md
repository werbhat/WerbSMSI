<!-- WerbReferentiels – Développé par @WerbHat -->
# Fiches réflexes CERT-FR — quelle fiche pour quel incident ?

Le **CERT-FR** (centre gouvernemental de veille, d'alerte et de réponse aux attaques informatiques, au sein de l'ANSSI) publie des **fiches réflexes** : des aides **pas à pas** pour réagir à un type précis d'incident. Elles sont dérivées des travaux du groupe de travail « fiches réflexes de remédiation » de l'**InterCERT France**. Cette page est un **guide d'orientation** : elle aide à choisir la bonne fiche et à comprendre comment elles s'enchaînent. Elle ne reprend pas leur contenu.

> **Droits de réutilisation.** Les fiches réflexes sont publiées sous licence **CC BY-NC-SA 4.0** (attribution, usage non commercial, partage dans les mêmes conditions). Pour cette raison, cette page se limite à un **index** et à des **explications d'ensemble** ; le contenu détaillé est à lire sur le site du CERT-FR (cert.ssi.gouv.fr) ou de l'InterCERT France.

:::debutant En termes simples

Quand un incident survient, on perd du temps à chercher quoi faire. Une fiche réflexe est une **liste de vérifications à suivre dans l'urgence**. Il y a **deux fiches par type d'incident** : d'abord **qualifier** (de quoi s'agit-il, quelle gravité ?), puis **endiguer** (comment l'empêcher de s'aggraver ?). On commence toujours par la première.

:::

## Sommaire

1. Les deux temps : qualifier, puis endiguer
2. Les sept types d'incident couverts
3. Comment choisir
4. Ce qu'il faut avoir préparé avant
5. Les liens avec WerbSMSI

## 1. Les deux temps : qualifier, puis endiguer

| Fiche | Question | Quand l'utiliser |
|---|---|---|
| **Qualification** | De quel incident s'agit-il ? Quel est le périmètre touché, l'impact sur l'activité, l'urgence ? | Dès qu'un incident de ce type est **détecté ou suspecté** |
| **Endiguement** | Comment limiter la propagation, préserver les biens essentiels et conserver les traces ? | Une fois l'incident **qualifié** |

La fiche de qualification se déroule **en temps court** : on fixe un temps contraint, on ne cherche pas l'exhaustivité, les réponses approximatives ou « je ne sais pas » sont acceptées. Une qualification plus approfondie suit, avec de l'aide spécialisée. La fiche d'endiguement organise les actions **par priorités** et **par thèmes** : contenir la propagation de l'attaque, préserver les biens essentiels de l'organisation, préserver les traces.

Les deux types de fiche se terminent par la **suite des actions** et des annexes (liens utiles, définitions, contacts, déclarations, préparation, contact avec le CERT-FR).

## 2. Les sept types d'incident couverts

Seize fiches sont dans la bibliothèque consultée (2024 et 2025) :

| Type d'incident | Qualification | Endiguement | Date et version |
|---|---|---|---|
| **Chiffrement ou effacement en cours** (rançongiciel, destruction de données) | CERTFR-2024-RFX-001 | CERTFR-2024-RFX-002 | v2, 11/08/2025 |
| **Compromission système** | CERTFR-2024-RFX-005 | CERTFR-2024-RFX-006 | v2, 11/08/2025 |
| **Déni de service réseau** | CERTFR-2024-RFX-009 | CERTFR-2024-RFX-010 | v2, 11/08/2025 |
| **Compromission d'un équipement de bordure réseau** (pare-feu, routeur, passerelle d'accès) | CERTFR-2025-RFX-001 | CERTFR-2025-RFX-002 | v1, 29/08/2025 |
| **Compromission d'un tenant Azure** (service en nuage) | CERTFR-2025-RFX-003 | CERTFR-2025-RFX-004 | v1, 11/08/2025 |
| **Compromission d'un tiers** (fournisseur, prestataire) | CERTFR-2025-RFX-005 | CERTFR-2025-RFX-006 | v1, 11/08/2025 |
| **Fuite de données** | CERTFR-2025-RFX-007 | CERTFR-2025-RFX-008 | v1, 11/08/2025 |

La numérotation de la série n'est pas continue dans la bibliothèque consultée : la liste à jour des fiches est sur le site du CERT-FR.

## 3. Comment choisir

| Vous constatez… | Fiche à ouvrir d'abord |
|---|---|
| Des fichiers qui se chiffrent, une demande de rançon, des données qui s'effacent | Chiffrement ou effacement en cours — qualification |
| Un compte administrateur utilisé de façon inhabituelle, un serveur piloté par un inconnu, un maliciel actif | Compromission système — qualification |
| Un service inaccessible à cause d'un afflux de trafic | Déni de service réseau — qualification |
| Un pare-feu, un routeur ou une passerelle VPN qui se comporte de façon anormale ou qui vient d'être signalé comme vulnérable et exploité | Compromission d'un équipement de bordure — qualification |
| Une activité suspecte dans un abonnement ou un locataire (*tenant*) en nuage | Compromission d'un tenant Azure — qualification |
| Un fournisseur ou prestataire annonce qu'il est victime d'une attaque et vous avez des accès chez lui ou lui chez vous | Compromission d'un tiers — qualification |
| Des données qui ont fuité ou qui sont proposées à la vente | Fuite de données — qualification |

:::plus Un incident industriel ?

Les fiches visent le système d'information d'une organisation ; elles ne détaillent pas les contraintes de l'atelier (fonctions de sécurité, arrêt d'un procédé). Pour un **système industriel**, on suit la procédure de réaction prévue en préparation (recommandations R73 à R82 du [guide industriel de l'ANSSI](5-mesures_techniques.md) : plan de reprise, modes dégradés, gestion de crise) et on **n'applique jamais une mesure d'endiguement** qui pourrait compromettre une fonction de sécurité sans l'avis de l'exploitant.

:::

## 4. Ce qu'il faut avoir préparé avant

Les fiches supposent que vous avez, **avant** l'incident :

- **les personnes** disposant des accès nécessaires à l'administration et à la surveillance du système d'information, des équipements de sécurité, de la connaissance des priorités métier et d'un **annuaire de contacts d'urgence** ; si le système est infogéré, la capacité de **mobiliser l'infogérant** dans l'urgence ;
- une **main courante** : un document chronologique qui consigne chaque action et événement (date et heure, personne, description) ; il sert à reconstituer l'historique, piloter la coordination et évaluer l'efficacité des actions ;
- le **contact du CERT-FR** et la liste des **déclarations** à effectuer selon votre situation (les fiches comportent une annexe sur ces points).

Ce sont précisément les sujets de la procédure de gestion des incidents (mesure 40 du guide d'hygiène) et de l'objectif 12 du ReCyF.

## 5. Les liens avec WerbSMSI

| Besoin | Où |
|---|---|
| Procédure de gestion des incidents, plans de reprise, exercices de crise | **WerbPCR** |
| Registre et suivi des incidents, comptes et journaux utiles à l'investigation | **WerbExploitation** |
| Déclaration NIS 2 | **WerbNIS2** ; page [ReCyF](../1-NIS2/2-ReCyF_referentiel_cyber_France.md) (objectifs 12 à 15) |
| Entraînement | **WerbCyberArcade**, **WerbAcademie** ; l'ANSSI propose aussi des packs de simulation de crise « ReflexesCyber » (entreprises et collectivités) |
| Sauvegardes, indispensables en cas de chiffrement | [Sauvegarde : les fondamentaux](8-sauvegarde_fondamentaux.md) |
| Journaux, indispensables pour qualifier | [Journalisation](9-journalisation.md) |

*Source : CERT-FR (ANSSI/SDO), **Fiches réflexes** CERTFR-2024-RFX-001, -002, -005, -006, -009, -010 et CERTFR-2025-RFX-001 à -008, dérivées des travaux du GT Fiches réflexes de l'InterCERT France (CC BY-NC-SA 4.0). Index et commentaires d'ensemble de l'auteur ; aucun passage des fiches n'est reproduit.*
