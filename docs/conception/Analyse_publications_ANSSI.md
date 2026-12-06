# Analyse des publications ANSSI — ce qui peut devenir un guide dans WerbReferentiels

*Document de conception interne. Établi le 2026-12-06 d'après la bibliothèque documentaire de l'auteur (`20-ETU-MANAGEMENT_CYBER/11-Recommandations`) et les publications en ligne de l'ANSSI (messervices.cyber.gouv.fr, cyber.gouv.fr). Aucun guide n'est encore écrit : ce document sert à décider.*

## 1. Constat sur l'existant (WerbReferentiels 1.10.0, dossier `6-ANSSI`)

| Page | Taille | État |
|---|---|---|
| `0-carte.md` | 2 Ko | Carte générale, cite EBIOS RM, hygiène, systèmes industriels, qualifications, LPM/NIS2, CERT-FR |
| `1-hygiene_informatique.md` | 6 Ko | Synthèse des 42 mesures (guide v2.0 de 2017), bien structurée |
| `2-systemes_industriels.md` | 3 Ko | **Périmée** : décrit la classification de 2014 |
| `sources.md` | 2 Ko | Liens, licence ouverte |

### Anomalie à corriger en priorité

La page `2-systemes_industriels.md` décrit **trois classes**, déterminées par la **gravité et la vraisemblance**. C'est la méthode de **2014**. L'ANSSI a publié en 2025 une **version 2.0** des deux guides :

| | Version 1 (2014) | **Version 2.0 (2025)** |
|---|---|---|
| Méthode de classification | 3 classes | **ANSSI-PA-107, 10/03/2025, 54 p. : 4 classes** |
| Critère | gravité × vraisemblance | **gravité maximale** des événements redoutés sur quatre échelles (humaine, environnementale, macroéconomique, économique) ; la vraisemblance vient ensuite, par les scénarios stratégiques d'EBIOS RM |
| Mesures | mesures principales + détaillées | **ANSSI-PA-108, 27/11/2025, 124 p. : 214 recommandations (R1 à R214) et 9 variantes**, repérées C1 à C4 (variantes R−, R+) |
| IEC 62443 | pas de lien | **annexe A : correspondance** des recommandations avec les exigences des parties 2-1, 2-4, 3-2, 3-3, 4-1 et 4-2 |
| Étude de cas | tunnel routier | réseau d'assainissement de l'eau |

Le lien classe ANSSI ↔ niveau de sécurité IEC 62443 **n'est pas défini** par l'ANSSI (le mot « SL-T » n'apparaît pas dans les deux guides). La phrase actuelle de la page (« n'est pas une conversion automatique ») reste donc juste, mais la page doit être réécrite. Les correspondances se font **au niveau des recommandations**, pas des classes.

> Au passage : l'annexe A du guide de l'ANSSI reprend les identifiants **ORG, CM, NET, COMP, DATA, USER, EVENT, AVAIL** de la **partie 2-1:2024**. Cela confirme le tableau des huit éléments de programme de sécurité du fascicule 2 du guide IEC 62443, jusque-là établi à partir de sources publiques secondaires.

## 2. Inventaire des publications ANSSI de la bibliothèque

| Publication | Référence, date | Pages | Licence | Sujet | Priorité |
|---|---|---|---|---|---|
| La cybersécurité des systèmes industriels — **mesures détaillées** v2 | ANSSI-PA-108, 27/11/2025 | 124 | Licence ouverte v2 | OT | **A** |
| La cybersécurité des systèmes industriels — **méthode de classification** v2 | ANSSI-PA-107, 10/03/2025 | 54 | Licence ouverte v2 | OT | **A** |
| Exigences pour les **prestataires d'intégration et de maintenance** de systèmes industriels | V1.0.1, mars 2016 | 21 | non indiquée | OT | B (en partie reprise par PA-108 R16 à R32 ; à confirmer) |
| **Guide d'hygiène informatique** (42 mesures) | v2.0, 2017 | 72 | Licence ouverte v1 | IT, bases | A (approfondir) |
| **Sauvegarde des systèmes d'information : les fondamentaux** | ANSSI-BP-100, 18/10/2023 | 12 | Licence ouverte v2 | IT, bases | A |
| **Architecture d'un système de journalisation** | ANSSI-PA-012, 28/01/2022 | 50 | Licence ouverte v2 | IT, bases | A |
| **Reconditionnement** des ordinateurs de bureau ou portables | ANSSI-PA-097, 30/06/2023 | 30 | Licence ouverte v2 | IT, fin de vie | B |
| **ReCyF en pratique** : *Architectures sécurisées* ; *Gestion des identités* | v1.0, septembre 2026 | 14 et 12 | non indiquée | IT, NIS2 | **A** |
| **Fiches réflexes CERT-FR** (16 fiches, 8 incidents × qualification et endiguement) | 2024 et 2025 | 16 à 28 chacune | non indiquée | IT, incident | A |
| Packs **ReflexesCyber** (jeu de simulation de crise, entreprises et collectivités) | — | — | non vérifiée | sensibilisation | C (WerbAcademie / WerbCyberArcade, pas un guide) |
| Note technique : sécuriser la **ToIP** | DAT-NT-14, 12/2013 | 29 | Licence ouverte | IT, téléphonie | C (ancienne) |
| NIST SP 800-40 r2 *Patch and vulnerability management* | NIST | 75 | domaine public US | IT/OT | hors ANSSI (réf. NIST) |

### Les 16 fiches réflexes CERT-FR

| Incident | Qualification | Endiguement |
|---|---|---|
| Chiffrement ou effacement en cours | CERTFR-2024-RFX-001 | CERTFR-2024-RFX-002 |
| Compromission système | CERTFR-2024-RFX-005 | CERTFR-2024-RFX-006 |
| Déni de service réseau | CERTFR-2024-RFX-009 | CERTFR-2024-RFX-010 |
| Compromission d'un équipement de bordure réseau | CERTFR-2025-RFX-001 | CERTFR-2025-RFX-002 |
| Compromission d'un tenant Azure | CERTFR-2025-RFX-003 | CERTFR-2025-RFX-004 |
| Compromission d'un tiers | CERTFR-2025-RFX-005 | CERTFR-2025-RFX-006 |
| Fuite de données | CERTFR-2025-RFX-007 | CERTFR-2025-RFX-008 |

## 3. Publications en ligne non présentes dans la bibliothèque

| Publication | Intérêt | Priorité |
|---|---|---|
| **ReCyF** — Référentiel Cyber France (mars 2026) : mesures recommandées pour atteindre les objectifs NIS2 ; selon une source de presse, 15 objectifs pour toutes les entités et 5 de plus pour les entités essentielles ; non obligatoire mais opposable lors d'un contrôle de l'ANSSI. *Une source seulement (presse) : à confirmer sur le site de l'ANSSI.* | Cadre de référence NIS2 : **absent de WerbReferentiels** (aucune occurrence de « ReCyF » dans les référentiels ni dans le module NIS2) | **A** |
| Autres fiches **ReCyF en pratique** (Administration, Supervision de sécurité, …) | Compléter les deux fiches de la bibliothèque | A |
| **58 mesures** pour se protéger des cinq risques les plus courants (MesServicesCyber) | Version simplifiée de ReCyF pour les petites structures | B |
| Guide **Cartographie du système d'information** en cinq étapes (2018) | Nourrit WerbMap, et recoupe R4 à R6 du guide industriel | B |
| Guide **Maîtriser la SSI pour les systèmes industriels** (ancien) | Remplacé par les guides de classification et de mesures ; à ne citer qu'en historique | C |
| Recommandations sur les **mots de passe**, l'**authentification multifacteur**, l'**administration sécurisée**, le **nomadisme**, le **Wi-Fi** | Bases de l'IT ; à rechercher et vérifier une à une avant tout guide | B |

*Aucun nouveau guide d'hygiène informatique n'a été trouvé : la v2.0 de 2017 reste la référence, ReCyF la prolongeant pour NIS2 (une source seulement à ce sujet).*

## 4. Ce qui peut être mis en guide

### 4.1 Systèmes industriels (OT)

| Guide proposé | Source | Contenu | Lien avec l'existant |
|---|---|---|---|
| **O1 — Refonte de « Systèmes industriels : la classification ANSSI »** | PA-107 | Quatre classes ; pourquoi deux critères (disponibilité et intégrité) ; les quatre échelles de gravité ; formule « classe = gravité maximale » ; **trois activités** (cadre, zones, événements redoutés) rattachées à l'atelier 1 d'EBIOS RM ; **surclassement** (sites répartis, zones non cloisonnables) ; **dépendances fonctionnelles** (même classe : risque acceptable ; sinon interconnexion sécurisée) ; étude de cas | WerbEBIOS (atelier 1), WerbMap (zones), fascicule 3 du guide IEC 62443 (SUC, zones) |
| **O2 — Les 25 faiblesses courantes d'une installation industrielle** | PA-108, chapitre 2 | Correctifs, veille, comptes et mots de passe, interfaces, cartographie, configurations (intégrité, sauvegarde, modifications en ligne, valeurs par défaut), protocoles, accès physique, cloisonnement, télémaintenance, nomadisme, supervision, continuité, fournisseurs… Chaque faiblesse avec son risque | Excellent point d'entrée pour un **novice** ; recoupe le fascicule 1 du guide IEC 62443 |
| **O3 — Les mesures organisationnelles par classe** | PA-108, chapitre 3 (R1 à ~R60) | Connaissance du système (rôles, cartographie, analyse de risque, sauvegardes, documentation), maîtrise des intervenants, cycle de vie, sécurité physique, incident | WerbGouvernance, WerbPresta, WerbPCR |
| **O4 — Les mesures techniques par classe** | PA-108, chapitre 4 | Authentification, architecture (cloisonnement, interconnexion avec le SI de gestion, accès distants, sans-fil, protocoles), durcissement, gestion des vulnérabilités, supports amovibles, postes d'ingénierie, développement sécurisé, supervision ; **liste minimale des événements à journaliser** | WerbExploitation, WerbIEC62443 |
| **O5 — Correspondance ANSSI ↔ IEC 62443** | PA-108, annexe A | Table des recommandations reliées aux exigences 2-1, 2-4, 3-2, 3-3, 4-1, 4-2 | Entrée possible dans la table des exigences de la charte (`werb_charte.py exigences`) |
| **O6 — Mesures par classe en checklist** | PA-108 | Une checklist par classe (C1 : 84 ; C2 : 67 ; C3 : 58 ; C4 : 14 — entrées incluant les variantes) | Réutilisable comme **socle de mesures** dans WerbGouvernance |

Répartition des 223 entrées (214 recommandations et 9 variantes) par classe d'entrée : **C1 : 84, C2 : 67, C3 : 58, C4 : 14** (comptage fait sur la liste des recommandations du guide).

### 4.2 Bases de l'informatique (IT)

| Guide proposé | Source | Contenu | Lien avec l'existant |
|---|---|---|---|
| **I1 — Hygiène informatique : approfondissement mesure par mesure** | Hygiène v2.0 | Fiche par mesure : pourquoi, comment, niveau standard et renforcé, preuve à conserver ; liens vers les exigences IEC 62443 et les modules | Étend la page de 6 Ko, qui ne donne que les intitulés |
| **I2 — Sauvegarde : les fondamentaux** | ANSSI-BP-100 | Règle 3-2-1, sauvegarde hors ligne, test de restauration, protection contre le chiffrement par rançongiciel | Recoupe R8 à R11 (OT), SR 7.3 et 7.4 (IEC 62443), WerbExploitation (sauvegardes) |
| **I3 — Journaliser : architecture d'un système de journalisation** | ANSSI-PA-012 | Quoi journaliser, où, comment centraliser, protéger, conserver, exploiter | Recoupe la liste minimale d'événements (PA-108), SR 2.8 et 6.1 |
| **I4 — Fin de vie : reconditionner ou retirer un poste** | ANSSI-PA-097 | Effacer, réinstaller, vérifier | Recoupe SR 4.2 (persistance des informations), WerbAssets |
| **I5 — ReCyF et NIS2 : mettre en œuvre en pratique** | ReCyF et fiches « en pratique » | Objectifs, mesures, entités importantes et essentielles, fiches *Gestion des identités* et *Architectures sécurisées* | Module WerbNIS2, référentiel NIS2 de WerbReferentiels, tableau de correspondances |
| **I6 — Réagir à un incident : les fiches réflexes CERT-FR** | 16 fiches | Pour chaque type d'incident : qualifier, puis endiguer. Un guide de **tri** (quelle fiche pour quel incident) et une checklist par étape | WerbPCR (continuité, incidents), WerbExploitation |
| **I7 — Les mots de passe, l'authentification forte et l'administration sécurisée** | À rechercher en ligne | — | Recoupe I1 mesures 8 à 13 et 27 à 29 |

## 5. Points d'attention

1. **Droits de réutilisation.** Les guides sous **Licence ouverte** (hygiène, sauvegarde, journalisation, reconditionnement, classification et mesures détaillées) peuvent être repris avec mention de la paternité. Pour les **fiches réflexes CERT-FR**, les **fiches ReCyF** et le **référentiel prestataires de 2016**, la licence n'est pas indiquée dans les PDF de la bibliothèque : à vérifier sur le site de l'ANSSI avant de reprendre autre chose que des **reformulations courtes avec renvoi à la source**.
2. **Reformuler, ne pas recopier**, même sous licence ouverte : les guides de WerbReferentiels sont des synthèses pédagogiques, avec renvoi au document officiel.
3. **Datation.** Chaque page doit porter la référence ANSSI (numéro, date) comme dans l'inventaire ci-dessus ; les guides ANSSI évoluent (le guide industriel est passé de la v1 à la v2 en 2025).
4. **Volume.** Les mesures détaillées de l'ANSSI forment un ensemble de 124 pages et 214 recommandations (et 9 variantes) : on ne les recopie pas toutes. On décrit la **structure**, les **thèmes**, les **plus importantes recommandations de classe 1** et on renvoie au guide pour le détail ; une checklist de classe (O6) peut en revanche être proposée sous forme d'identifiants et d'intitulés courts (licence ouverte).
5. **Pas de montée de version à chaque page** : regrouper la refonte OT et les guides IT en **une seule version** de WerbReferentiels.

## 6. Ordre de réalisation proposé (une seule publication)

1. **Corriger** `2-systemes_industriels.md` (O1) — erreur de fond dans un guide déjà publié.
2. **O2** (faiblesses courantes) et **O3 / O4** (mesures par thème) : la partie OT.
3. **I5** (ReCyF et NIS2) après vérification en ligne : c'est le cadre de référence NIS2 absent aujourd'hui.
4. **I1** (hygiène, fiche par mesure), **I2** (sauvegarde), **I3** (journalisation).
5. **I6** (fiches réflexes) et **I4** (fin de vie).
6. Mettre à jour la carte ANSSI, `sources.md` et le tableau de correspondances (colonne « ANSSI (hygiène) » à compléter par les recommandations industrielles et ReCyF).
7. Faire entrer les correspondances de l'annexe A dans la table des exigences de la charte si la décision est prise (`werb_charte.py exigences`).
