<!-- WerbReferentiels – Développé par @WerbHat -->
# Correspondance ANSSI ↔ IEC 62443 (guide de mesures détaillées)

La version 2.0 du guide de mesures détaillées de l'ANSSI (ANSSI-PA-108, 27 novembre 2025) **indique, pour chaque recommandation, les exigences IEC 62443 qu'elle couvre**. L'**annexe A** du guide réunit ces équivalences, partie par partie : 2-1, 2-4, 3-2, 3-3, 4-1 et 4-2. Cette page en reprend deux : celle de la partie **2-1:2024** (programme de sécurité du propriétaire d'actifs) et celle de la partie **3-3** (exigences du système).

> **À vérifier.** Les tableaux ont été relevés dans l'annexe A du guide par extraction de la mise en page à deux colonnes ; il est possible qu'une ligne soit mal rapprochée. **Seule l'annexe A du guide officiel fait foi.** Les recommandations sont repérées par leur numéro (R1…R214) : leur intitulé est dans la [liste de contrôle](6-checklist_par_classe.md).

:::debutant Comment lire ces tableaux

À gauche, **l'exigence de l'IEC 62443** (par exemple « SR 1.1 », l'identification des utilisateurs humains). À droite, **les recommandations de l'ANSSI** qui la couvrent. Quand on met en œuvre les recommandations, on construit les preuves de l'exigence IEC 62443 correspondante : c'est un moyen de **ne faire qu'un seul travail pour deux référentiels**.

:::

## Partie 2-1:2024 — éléments de programme de sécurité

Les identifiants de la 2-1:2024 sont préfixés par l'élément de programme : **ORG** (mesures organisationnelles), **CM** (gestion de configuration), **NET** (réseau et communications), **COMP** (sécurité des composants), **DATA** (protection des données), **USER** (contrôle d'accès des utilisateurs), **EVENT** (événements et incidents), **AVAIL** (intégrité et disponibilité).

| Exigence 2-1 | Recommandations ANSSI |
|---|---|
| **ORG 1.1** | R1 |
| **ORG 1.3** | R2, R16, R86 |
| **ORG 1.4** | R22 |
| **ORG 1.5** | R15, R18, R19, R20 |
| **ORG 2.1** | R7, R29 |
| **ORG 2.2** | R168, R170 |
| **ORG 2.3** | R33 |
| **ORG 3.1** | R37, R60, R184 |
| **CM 1.1** | R4, R26 |
| **CM 1.2** | R5, R6, R125, R127 |
| **CM 1.3** | R39 |
| **CM 1.4** | R39, R51 |
| **NET 1.1** | R102, R104, R106, R108, R112, R116, R123, R125, R127, R154 |
| **NET 1.7** | R188 |
| **NET 2.2** | R142, R147 |
| **NET 3.2** | R124, R129, R130, R138, R154 |
| **COMP 1.1** | R153, R156, R178, R182, R193 |
| **COMP 1.2** | R174, R175, R187, R189 |
| **COMP 2.2** | R161 |
| **COMP 3.3** | R55, R168, R172 |
| **COMP 3.4** | R77 |
| **COMP 3.5** | R170 |
| **DATA 1.1** | R13, R185 |
| **DATA 1.2** | R96, R134, R145, R185 |
| **DATA 1.4** | R39 |
| **USER 1.5** | R42, R160 |
| **USER 1.8** | R78, R83, R84 |
| **USER 1.9** | R99, R130 |
| **USER 1.11** | R93 |
| **USER 1.14** | R94 |
| **USER 2.1** | R89 |
| **USER 2.2** | R83, R193 |
| **EVENT 1.1** | R88, R94, R131, R139, R149 |
| **EVENT 1.3** | R183 |
| **EVENT 1.4** | R205, R207 |
| **EVENT 1.5** | R205 |
| **EVENT 1.6** | R61, R151, R204, R209 |
| **EVENT 1.9** | R55, R168 |
| **AVAIL 1.1** | R74 |
| **AVAIL 2.1** | R8, R73 |
| **AVAIL 2.3** | R10 |
| **AVAIL 2.5** | R73 |

## Partie 3-3:2013 — exigences du système

| Exigence 3-3 | Recommandations ANSSI |
|---|---|
| **SR 1.1** | R41, R78, R93, R99, R130, R160 |
| **SR 1.1 RE 1** | R84, R83 |
| **SR 1.2** | R41, R160 |
| **SR 1.3** | R41, R83, R84, R87 |
| **SR 1.4** | R41, R83, R84 |
| **SR 1.5** | R41, R87, R93, R97, R130 |
| **SR 1.6** | R146, R147 |
| **SR 1.6 RE 1** | R41, R83 |
| **SR 1.7** | R93 |
| **SR 1.11** | R94 |
| **SR 1.13** | R146 |
| **SR 2.1** | R89, R174 |
| **SR 2.1 RE 1** | R160 |
| **SR 2.2 RE 1** | R142, R146, R147 |
| **SR 2.3** | R186 |
| **SR 2.8** | R23, R88, R205 |
| **SR 2.8 RE 1** | R151, R206, R208, R210, R212, R61 |
| **SR 2.9** | R205 |
| **SR 2.12** | R23 |
| **SR 3.1** | R124, R129, R130, R134, R145, R185 |
| **SR 3.2** | R161 |
| **SR 3.4** | R51, R165, R197 |
| **SR 3.5** | R196 |
| **SR 3.6** | R39, R166, R194, R196, R198 |
| **SR 4.1** | R96, R134, R145, R185 |
| **SR 5.1** | R103, R104, R108, R115, R123, R125, R127 |
| **SR 5.1 RE 1** | R120, R121, R119, R122 |
| **SR 5.1 RE 3** | R106, R112 |
| **SR 5.2** | R102, R104, R108, R116, R123, R125, R127, R154, R161 |
| **SR 5.3** | R186 |
| **SR 6.1 RE 1** | R204, R209 |
| **SR 6.2** | R131, R139, R149, R183, R208, R210, R211 |
| **SR 7.1** | R117 |
| **SR 7.3** | R9 |
| **SR 7.3 RE 1** | R10 |
| **SR 7.3 RE 2** | R73 |
| **SR 7.4** | R73 |
| **SR 7.6** | R39 |
| **SR 7.7** | R153, R156, R157, R158, R178, R192, R193 |
| **SR 7.8** | R4, R5, R6, R26 |

## Les autres parties

L'annexe A du guide relie aussi des recommandations à :

- la partie **2-4** (prestataires de services) : domaines SP.01 à SP.12, avec leurs exigences de base et renforcements ;
- la partie **3-2** (analyse de risques) : exigences ZCR ;
- la partie **4-1** (développement sécurisé) : exigences SM, SR, SD, SI, SVV, DM, SUM, SG ;
- la partie **4-2** (exigences des composants) : exigences CR, EDR, HDR et NDR.

Les correspondances de ces parties se lisent dans l'annexe A du guide officiel. Elles sont utiles surtout aux **acheteurs** (4-1, 4-2) et aux **donneurs d'ordre** (2-4) : une recommandation de classe 3 sur les automates « certifiés » (R163) fait écho à un produit évalué selon la 4-2.

## Ce qu'il faut en retenir

- Mettre en œuvre le guide de l'ANSSI **prépare aussi** les preuves de l'IEC 62443, sans la couvrir entièrement : l'IEC 62443 est plus détaillée sur les **niveaux de sécurité** par exigence fondamentale, l'ANSSI plus concrète sur les **mesures à appliquer par classe**.
- Il n'existe **pas de table de conversion** entre la classe ANSSI (1 à 4) et le niveau de sécurité IEC 62443 (SL 1 à 4) : le niveau cible se justifie zone par zone.
- Dans WerbSMSI, le module **WerbIEC62443** suit les exigences de la 3-3 ; ce tableau aide à y relier les preuves déjà produites pour l'ANSSI.

*Source : ANSSI, **La cybersécurité des systèmes industriels — Mesures détaillées**, ANSSI-PA-108, version 2.0, 27/11/2025 (Licence ouverte v2). Les intitulés des recommandations sont ceux du guide ; les explications sont une synthèse de l'auteur. Se reporter au guide officiel pour le texte complet, les exemples et les variantes.*
