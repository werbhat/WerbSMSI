<!-- WerbReferentiels – Développé par @WerbHat -->
# Les clauses 4 à 10 de l'ISO 27001 — exigences, preuves et pièges, une clause après l'autre

**Fascicule 2 sur 6.** Les clauses 4 à 10 sont le **cœur certifiable** de l'ISO/IEC 27001:2022 : un auditeur vérifie chacune d'elles. Cette page explique ce que chaque clause **demande**, les **informations documentées** attendues, les **preuves** typiques, les **pièges** fréquents et le module de WerbSMSI qui aide. Les formulations sont celles de l'auteur ; le texte des exigences est dans la norme.

:::debutant En termes simples

Les clauses répondent chacune à une question : **4** *où sommes-nous et que protège-t-on ?* — **5** *la direction est-elle derrière ?* — **6** *quels risques, quels objectifs ?* — **7** *a-t-on les moyens, les compétences, les documents ?* — **8** *fait-on réellement ce qui est prévu ?* — **9** *mesure-t-on et vérifie-t-on ?* — **10** *corrige-t-on et s'améliore-t-on ?*

:::

## Sommaire

1. Comment lire les clauses
2. Clause 4 — Contexte de l'organisation
3. Clause 5 — Leadership
4. Clause 6 — Planification
5. Clause 7 — Support
6. Clause 8 — Fonctionnement
7. Clause 9 — Évaluation des performances
8. Clause 10 — Amélioration
9. Les informations documentées obligatoires
10. Pour vérifier que vous avez compris

---

## 1. Comment lire les clauses

- Les clauses 0 à 3 (introduction, domaine d'application, références normatives, termes et définitions) précèdent les exigences. Les exigences commencent à la **clause 4**.
- Les **sous-clauses** portent des numéros (par exemple 6.1.2). Dans un audit, la réponse à « quelle clause ? » est la première chose que l'auditeur donne dans un constat.
- « **L'organisation doit…** » signifie une exigence. « Il convient de… » n'apparaît pas dans la 27001 : tout est exigence.
- Pour chaque clause, la norme demande souvent une **information documentée** ; d'autres exigences se prouvent par **des enregistrements** (comptes rendus, rapports) ou **des observations** (entretiens).

---

## 2. Clause 4 — Contexte de l'organisation

### Ce qu'elle demande

| Sous-clause | Exigence |
|---|---|
| **4.1** Comprendre l'organisation et son contexte | Déterminer les enjeux **externes et internes** pertinents pour la finalité du SMSI et qui influencent sa capacité à atteindre ses résultats |
| **4.2** Comprendre les besoins et attentes des parties intéressées | Déterminer **les parties intéressées** pertinentes et **leurs exigences** (dont les exigences légales, réglementaires et contractuelles) qui seront traitées par le SMSI |
| **4.3** Déterminer le domaine d'application du SMSI | Définir le **périmètre** (limites et applicabilité), en tenant compte des enjeux (4.1), des exigences (4.2) et des **interfaces et dépendances** avec les activités externalisées |
| **4.4** Système de management de la sécurité de l'information | Établir, mettre en œuvre, tenir à jour et **améliorer** le SMSI, y compris ses processus et leurs interactions |

### Le périmètre : la décision qui commande tout

Le guide d'implémentation ISACA insiste : **définir le périmètre est la première étape décisive**. Il conditionne la structure de l'analyse de risques, l'organisation, la planification et l'effort à fournir. Son niveau de détail doit être suffisant pour servir d'**outil de pilotage** et de référence pour les décisions ultérieures. Le périmètre décrit **ce qui est inclus et exclu** : processus, unités, sites, applications.

### Informations documentées et preuves

| Document | Contenu |
|---|---|
| **Périmètre du SMSI** (obligatoire) | Description écrite des limites et de l'applicabilité |
| Liste des parties intéressées et de leurs exigences | Dont les exigences légales, réglementaires et contractuelles |
| Analyse du contexte | Enjeux externes et internes (réglementation, concurrence, technologies, organisation) |
| Accords d'interface | Quand des services internes (ressources humaines, achats) soutiennent le SMSI |

### Pièges fréquents

- Un périmètre « tout le groupe » **trop large** pour être tenu, ou « le service informatique » **trop étroit** pour être crédible.
- Des exclusions **non justifiées** ou des **dépendances oubliées** (prestataires, sites partagés, nuage).
- Une liste de parties intéressées **générique** sans exigences réellement identifiées.

*Dans WerbSMSI : WerbGouvernance (périmètre, politique, rôles), WerbMap et WerbAssets pour décrire les systèmes et les sites.*

---

## 3. Clause 5 — Leadership

| Sous-clause | Exigence |
|---|---|
| **5.1** Leadership et engagement | La direction **démontre son leadership** : politique et objectifs compatibles avec la stratégie, intégration du SMSI dans les processus, **ressources** disponibles, communication de l'importance du SMSI, résultats visés, soutien aux personnes, **amélioration continue** |
| **5.2** Politique | Établir une politique de sécurité de l'information adaptée à la finalité, fournissant un cadre aux objectifs, **engagée** à satisfaire les exigences applicables et à améliorer le SMSI ; **documentée**, **communiquée**, **accessible** aux parties intéressées |
| **5.3** Rôles, responsabilités et autorités | **Attribuer et communiquer** les responsabilités : conformité à la norme, rapport de performance à la direction |

### Ce que l'auditeur cherche

- La direction **est présente** : elle décide, elle fournit des moyens, elle suit les résultats. Le guide ISACA parle du « *tone from the top* » : l'exemple doit venir d'en haut.
- **Qui est la « direction » ?** Pour les groupes, ce n'est pas forcément le niveau le plus élevé du groupe : c'est le niveau qui **dirige l'organisation couverte par le SMSI** et décide des ressources. À clarifier avec l'organisme de certification en cas de certification.
- Les rôles **minimaux** : un responsable de la sécurité de l'information (RSSI), des **propriétaires de risques**, des **propriétaires d'actifs**, des administrateurs de sécurité, des auditeurs internes.

### Conflits d'intérêts à éviter

Le guide ISACA recommande d'éviter notamment : le **responsable de la sécurité** et le **directeur informatique** dans la même personne ; le **délégué à la protection des données** et le directeur informatique ; l'**auditeur interne** du SMSI et l'**administrateur** informatique. Une matrice **RACI** (qui réalise, qui répond, qui est consulté, qui est informé) et une matrice de **séparation des tâches** aident à le démontrer. La combinaison des rôles de délégué à la protection des données et de responsable sécurité est possible sous conditions, avec des conflits potentiels à analyser.

### Informations documentées

- **Politique de sécurité de l'information** (obligatoire) ; des politiques **thématiques** (accès, cryptographie, sauvegarde…) sont des documents usuels, liés à la mesure A.5.1.
- Descriptions de rôles, lettres de mission, organigrammes, matrice RACI.

### Pièges

- Une politique **recopiée d'un modèle**, qui ne reflète rien de l'organisation.
- Une politique **signée mais jamais communiquée**.
- Un RSSI **sans autorité** ni accès direct à la direction.

*Dans WerbSMSI : WerbGouvernance (politique de sécurité, politiques thématiques, rôles), avec approbation tracée.*

---

## 4. Clause 6 — Planification

La clause 6 est la plus structurante : elle relie risques, mesures et objectifs.

| Sous-clause | Exigence |
|---|---|
| **6.1.1** Généralités | Déterminer les **risques et opportunités** à traiter pour que le SMSI atteigne ses résultats, prévenir ou réduire les effets indésirables, assurer l'amélioration ; planifier les actions et leur intégration |
| **6.1.2** Appréciation des risques | Définir et appliquer un **processus d'appréciation des risques** : critères d'acceptation et d'évaluation, résultats comparables et valides ; **identifier** les risques et leurs **propriétaires** ; **analyser** (conséquences, vraisemblance, niveau de risque) ; **évaluer** (comparer aux critères, prioriser) ; conserver l'information documentée |
| **6.1.3** Traitement des risques | Définir un **processus de traitement** : choisir les options ; déterminer **toutes les mesures nécessaires** ; les **comparer à l'Annexe A** pour vérifier qu'aucune n'est omise ; produire la **déclaration d'applicabilité** ; formuler un **plan de traitement** ; faire **approuver** le plan et **accepter** les risques résiduels par les propriétaires |
| **6.2** Objectifs de sécurité et planification | Établir des **objectifs mesurables**, cohérents avec la politique, tenant compte des exigences et des résultats de l'appréciation ; planifier **qui, quoi, avec quels moyens, quand, comment évaluer** |
| **6.3** Planification des modifications | Les **modifications** du SMSI sont **planifiées** (nouveauté de l'édition 2022) |

### L'enchaînement à retenir

```
Contexte (4) → Critères de risque → Identifier → Analyser → Évaluer
                                                         ↓
            Plan de traitement ← Déclaration d'applicabilité ← Mesures nécessaires ← Options de traitement
                    ↓
        Approbation du plan + acceptation du risque résiduel par les propriétaires
```

Le détail de la méthode est dans le fascicule [Gérer les risques](4-Approfondi_3_Gerer_les_risques_27005.md).

### Informations documentées

| Document | Obligatoire ? |
|---|---|
| Processus d'appréciation des risques (6.1.2) | **Oui** |
| Résultats de l'appréciation (8.2) | **Oui** |
| Processus de traitement des risques (6.1.3) | **Oui** |
| **Déclaration d'applicabilité** (6.1.3 d) | **Oui** |
| **Plan de traitement des risques** et acceptation du risque résiduel (6.1.3 f) | **Oui** |
| **Objectifs de sécurité** (6.2) | **Oui** |
| Registre des risques | Usuel (non exigé en tant que tel, mais logique) |

> Le guide ISACA précise que la norme **n'exige pas un registre central des risques**, mais qu'elle exige que l'appréciation donne des résultats **cohérents, valides et comparables** ; un registre en est la conséquence naturelle. Il contient des informations sensibles : ses **droits d'accès** doivent être maîtrisés.

### Pièges

- Des risques évalués **sans propriétaire** : personne ne décide.
- Une **déclaration d'applicabilité** copiée de l'Annexe A, avec toutes les mesures « retenues » sans lien avec les risques.
- Des **objectifs** non mesurables (« améliorer la sécurité »).
- Des risques résiduels **jamais acceptés formellement**.

*Dans WerbSMSI : WerbEBIOS (appréciation des risques), WerbGouvernance (déclaration d'applicabilité, plan d'actions).*

---

## 5. Clause 7 — Support

| Sous-clause | Exigence |
|---|---|
| **7.1** Ressources | Déterminer et fournir les ressources nécessaires |
| **7.2** Compétences | Déterminer les compétences nécessaires, s'assurer qu'elles existent (formation, expérience), **conserver les preuves** |
| **7.3** Sensibilisation | Le personnel connaît la politique, sa contribution à l'efficacité du SMSI et les conséquences d'un non-respect |
| **7.4** Communication | Déterminer la communication **interne et externe** : sur quoi, quand, avec qui, comment |
| **7.5** Informations documentées | Créer, mettre à jour, **maîtriser** (identification, format, revue, approbation, diffusion, conservation) |

### La communication (7.4)

Le guide ISACA propose d'élaborer un **plan de communication** en cinq étapes : définir les objectifs, analyser les publics et choisir les supports, identifier les messages principaux, attribuer les rôles et tâches, puis établir le plan détaillé. Il en donne un exemple :

| Raison | Émetteur | Destinataire | Fréquence |
|---|---|---|---|
| Revue de direction | Responsable sécurité | Direction | Annuelle |
| Rapport d'indicateurs | Responsable sécurité | Direction | Trimestrielle |
| Sensibilisation | Responsable sécurité | Tout le personnel du périmètre | Annuelle |
| Incident de sécurité | Responsable sécurité | Direction, et si besoin clients, partenaires, autorités | Au cas par cas |
| Incident touchant des données personnelles | Responsable sécurité | Délégué à la protection des données | Au cas par cas |

### La sensibilisation (7.3)

Le guide ISACA propose un **modèle en phases** pour mener une campagne de sensibilisation, plutôt qu'une action ponctuelle. L'important est de **mesurer** : participation, tests, simulations, nombre d'incidents signalés.

### Informations documentées

- **Preuve de compétence** (obligatoire).
- **Informations documentées** estimées nécessaires à l'efficacité du SMSI (obligatoire) : la norme laisse l'organisation décider de leur étendue.
- Plan de communication, plan de formation, enregistrements de présence et d'évaluation.

### Pièges

- Des compétences **supposées** sans preuve (pas de fiche de formation).
- Une sensibilisation **annuelle unique**, identique pour tous.
- Une gestion documentaire **chaotique** (versions multiples, pas d'approbation).

*Dans WerbSMSI : WerbAcademie et WerbCyberArcade (sensibilisation), WerbGouvernance (documents maîtrisés, approbation, empreinte).*

---

## 6. Clause 8 — Fonctionnement

| Sous-clause | Exigence |
|---|---|
| **8.1** Planification et maîtrise opérationnelles | Planifier, mettre en œuvre et maîtriser les **processus** nécessaires, avec des critères ; maîtriser les modifications ; maîtriser les **processus externalisés** |
| **8.2** Appréciation des risques de sécurité de l'information | Réaliser l'appréciation à **intervalles planifiés** ou quand des modifications importantes sont proposées ou surviennent ; conserver les résultats |
| **8.3** Traitement des risques de sécurité de l'information | **Mettre en œuvre le plan de traitement** ; conserver les résultats |

### Ce que cela veut dire

La clause 8 est celle du **« on fait vraiment »**. Les risques sont réévalués régulièrement et après chaque changement important. Le plan de traitement est exécuté, ses résultats sont **conservés**. Les **fournisseurs** et services **externalisés** entrent dans le périmètre de maîtrise (voir A.5.19 à A.5.22).

> Le guide ISACA recommande d'intégrer l'analyse de risques à la **gestion des changements** : tout changement notable de processus, d'application ou de système déclenche une évaluation, et les risques au-dessus d'un seuil sont signalés et **acceptés formellement** par leur propriétaire.

### Preuves typiques

- Calendrier des appréciations de risques ; rapports de chaque appréciation.
- Plan de traitement avec avancement, preuves de mise en œuvre des mesures.
- Contrats et revues des fournisseurs ; registre des changements avec analyse de risques.

### Pièges

- Une appréciation faite **une fois**, jamais refaite.
- Un plan de traitement **sans responsable ni échéance**.
- Des risques **hors de portée** du traitement ordinaire (vulnérabilité, non-conformité durable) qui ne sont pas remontés au processus de gestion des risques.

*Dans WerbSMSI : WerbExploitation (changements, correctifs, sauvegardes), WerbGouvernance (plan d'actions).*

---

## 7. Clause 9 — Évaluation des performances

| Sous-clause | Exigence |
|---|---|
| **9.1** Surveillance, mesure, analyse et évaluation | Déterminer **quoi** mesurer, **comment**, **quand**, **qui**, et quand analyser et évaluer ; conserver les résultats |
| **9.2** Audit interne | Auditer le SMSI à **intervalles planifiés** : programme d'audit, critères, périmètre, **auditeurs objectifs et impartiaux**, rapports à la direction ; conserver programme et résultats |
| **9.3** Revue de direction | La direction revoit le SMSI à intervalles planifiés : état des actions précédentes, changements de contexte, **retours sur la performance** (non-conformités, résultats de mesure, audits, atteinte des objectifs), retours des parties intéressées, résultats de l'appréciation des risques, **opportunités d'amélioration** ; **décisions** et actions |

### Les indicateurs (9.1)

Le guide ISACA distingue trois familles d'indicateurs qui se complètent :

| Indicateur | Question | Exemple |
|---|---|---|
| **KPI** (performance) | Les processus de sécurité fonctionnent-ils ? | Taux d'incidents traités dans le délai |
| **KRI** (risque) | Le niveau de risque évolue-t-il ? | Nombre de vulnérabilités critiques non corrigées |
| **KCI** (contrôle) | Les mesures fonctionnent-elles ? | Pourcentage de postes avec le dernier correctif |

La norme ISO/IEC 27004 fournit une démarche de définition d'indicateurs. Un indicateur utile est **mesurable, pertinent, actionnable** et a un **responsable**.

### Le programme d'audit interne (9.2)

L'audit interne se prépare avec un **programme d'audit** (fréquences, méthodes, responsabilités, exigences de planification et de rapport), puis des **activités d'audit** ; le guide ISACA illustre la structure d'un programme et ses exigences. Les lignes directrices de l'ISO 19011 (audit des systèmes de management) et de l'ISO/IEC 27007 (audit des SMSI) servent de référence. Les auditeurs internes doivent être **compétents, objectifs et impartiaux** : ils ne contrôlent pas leur propre travail. Un auditeur interne ne doit pas être l'administrateur du système qu'il audite.

### La revue de direction (9.3)

C'est le moment où la direction **décide** : ressources, priorités, changements de stratégie. Elle produit des **décisions** consignées. Une revue qui se limite à « prendre acte » est une faiblesse.

### Informations documentées

- **Résultats de surveillance et de mesure** (obligatoire).
- **Programme d'audit et résultats** (obligatoire).
- **Résultats des revues de direction** (obligatoire).

### Pièges

- Des indicateurs **nombreux et inutiles**, ou qu'**aucun** décideur ne regarde.
- Un audit interne **fait par l'équipe auditée**.
- Une revue de direction **annuelle formelle**, sans décisions.

*Dans WerbSMSI : WerbGouvernance (revues de direction, plan d'actions, journal), WerbIEC62443 et WerbRecette pour vérifier la mise en œuvre.*

---

## 8. Clause 10 — Amélioration

| Sous-clause | Exigence |
|---|---|
| **10.1** Amélioration continue | Améliorer en continu la **pertinence, l'adéquation et l'efficacité** du SMSI |
| **10.2** Non-conformité et action corrective | En cas de non-conformité : **réagir** (la maîtriser et la corriger), **évaluer la nécessité d'agir sur la cause**, mettre en œuvre les actions, **vérifier leur efficacité**, modifier le SMSI si nécessaire ; conserver les informations documentées |

### Ce que cela veut dire

Une non-conformité n'est pas une faute à cacher : c'est **le moteur du système**. Chaque écart (issu d'un audit, d'un incident, d'une mesure) doit être **traité jusqu'à la cause** et l'action doit être **vérifiée**. Le guide ISACA recommande de relier ce processus à la gestion des incidents et des changements.

### Informations documentées

- **Nature des non-conformités et actions entreprises** (obligatoire).
- **Résultats de toute action corrective** (obligatoire).

### Pièges

- Des actions qui **corrigent le symptôme** sans traiter la cause.
- Des actions **jamais clôturées** ou dont l'efficacité n'est pas vérifiée.
- Une amélioration continue **annoncée** mais sans suivi des gains.

*Dans WerbSMSI : WerbGouvernance (plan d'actions, journal des modifications avec valeur avant et après).*

---

## 9. Les informations documentées obligatoires

La norme exige de conserver des informations documentées sur les points suivants (liste de l'auteur, à confronter à la norme) :

| Clause | Information documentée |
|---|---|
| 4.3 | Périmètre du SMSI |
| 5.2 | Politique de sécurité de l'information |
| 6.1.2 | Processus d'appréciation des risques |
| 6.1.3 | Processus de traitement des risques ; déclaration d'applicabilité |
| 6.2 | Objectifs de sécurité |
| 7.2 | Preuves de compétence |
| 7.5 | Autres informations documentées estimées nécessaires |
| 8.1 | Informations nécessaires pour avoir confiance que les processus sont réalisés comme prévu |
| 8.2 | Résultats de l'appréciation des risques |
| 8.3 | Résultats du traitement des risques |
| 9.1 | Résultats de la surveillance et de la mesure |
| 9.2 | Programme d'audit interne et résultats |
| 9.3 | Résultats des revues de direction |
| 10.2 | Non-conformités, actions entreprises et résultats |

> Le plan de traitement des risques et l'acceptation des risques résiduels par les propriétaires (6.1.3 f) sont, de fait, des documents à conserver.

---

## 10. Pour vérifier que vous avez compris

1. Quelle clause traite du périmètre ? Pourquoi est-il décisif ?
2. Qui doit approuver le plan de traitement des risques et accepter le risque résiduel ?
3. Citez cinq informations documentées obligatoires.
4. Pourquoi un auditeur interne ne doit-il pas être l'administrateur du système audité ?
5. Quelle différence entre un KPI, un KRI et un KCI ?
6. Qu'est-ce qui est nouveau dans la clause 6 de l'édition 2022 ?
7. Que doit contenir la revue de direction ?
8. Que faut-il faire d'une non-conformité ?

:::debutant Réponses

1. La **clause 4.3** ; il conditionne l'analyse de risques, l'organisation et l'effort.
2. Les **propriétaires des risques**.
3. Par exemple : périmètre, politique, processus d'appréciation des risques, déclaration d'applicabilité, objectifs de sécurité, preuves de compétence, résultats d'audit.
4. Parce qu'il contrôlerait **son propre travail** : l'audit doit être objectif et impartial.
5. KPI : performance des processus ; KRI : évolution du risque ; KCI : efficacité des mesures.
6. La **planification des modifications** (6.3).
7. L'état des actions précédentes, les changements de contexte, la performance (non-conformités, mesures, audits, objectifs), les retours des parties intéressées, les risques, les opportunités d'amélioration, et surtout des **décisions**.
8. La **maîtriser et la corriger**, traiter la **cause**, **vérifier l'efficacité**, conserver les enregistrements.

:::

---

## Pour continuer

[Gérer les risques avec l'ISO/IEC 27005](4-Approfondi_3_Gerer_les_risques_27005.md), puis les mesures de l'[Annexe A](5-Approfondi_4_Annexe_A_organisationnelles_et_personnes.md).

*Sources : ISO/IEC 27001:2022 (connaissance de l'auteur, aucun passage reproduit) ; guide d'implémentation ISO/IEC 27001:2022, ISACA Germany Chapter, 2022 (chapitres 3.1 à 3.14) ; ISO/IEC 27005:2022 ; ISO/IEC 27004, ISO 19011, ISO/IEC 27007 cités par le guide ISACA.*
