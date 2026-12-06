<!-- WerbReferentiels – Développé par @WerbHat -->
# Gérer les risques avec l'ISO 27005 — de l'identification au traitement, à la déclaration d'applicabilité

**Fascicule 3 sur 6.** La gestion des risques est le moteur de l'ISO/IEC 27001 : c'est elle qui dit **quelles mesures** retenir. Ce fascicule suit l'**ISO/IEC 27005:2022** (quatrième édition, octobre 2022), qui explique comment réaliser l'appréciation et le traitement des risques exigés par les clauses 6.1.2, 6.1.3, 8.2 et 8.3 de la 27001.

:::debutant En termes simples

On ne protège pas tout de la même façon. On commence par **lister ce qui pourrait mal tourner** (les risques), on **note** chacun selon sa gravité et sa probabilité, on décide ce qu'on **accepte** et ce qu'on **traite**, et on choisit les mesures. À la fin, une **déclaration d'applicabilité** garde la trace de ces choix, et ceux qui **portent** le risque signent l'acceptation de ce qui reste.

:::

## Sommaire

1. Le processus d'ensemble
2. Établir le contexte et les critères
3. Identifier les risques : deux approches
4. Analyser les risques
5. Évaluer les risques
6. Traiter les risques
7. La déclaration d'applicabilité
8. Le plan de traitement et le risque résiduel
9. Faire vivre la gestion des risques
10. Un exemple complet
11. Pour vérifier que vous avez compris

---

## 1. Le processus d'ensemble

L'ISO 27005 présente un processus itératif :

| Étape | Clause 27005 | Clause 27001 |
|---|---|---|
| **Établir le contexte** | 6 | 4, 6.1.2 a) |
| **Apprécier les risques** : identifier, analyser, évaluer | 7 | 6.1.2, 8.2 |
| **Traiter les risques** | 8 | 6.1.3, 8.3 |
| **Mettre en œuvre le processus** | 9 | 8 |
| **S'appuyer sur les processus du SMSI** (communication, documentation, surveillance, revue, amélioration) | 10 | 7, 9, 10 |

Le processus est **itératif** : si l'appréciation ne fournit pas assez d'information pour décider du traitement, on la **refait** avec un contexte précisé (périmètre revu, expertise ajoutée). De même, si le traitement ne ramène pas le risque à un niveau acceptable, on cherche d'autres traitements ou on **réévalue**. La norme parle de **points de décision** sur le risque.

### Deux cycles

| Cycle | Rythme | Déclencheur |
|---|---|---|
| **Stratégique** | Plus long, ou lors de **changements majeurs** | Évolution des actifs métier, des sources de risque, des menaces, des objectifs |
| **Opérationnel** | Plus court | Évolution de scénarios précis : revue et mise à jour des risques et de leur traitement |

---

## 2. Établir le contexte et les critères

Avant d'évaluer quoi que ce soit, il faut **définir les règles du jeu**. La 27005 demande de :

- tenir compte des **aspects organisationnels** (clause 4.1 de la 27001) et des **exigences des parties intéressées** (4.2) ;
- décider **comment appliquer** l'appréciation des risques ;
- établir et tenir à jour les **critères de risque** ;
- **choisir une méthode** adaptée.

### Les critères de risque

| Critère | Rôle | Exemple |
|---|---|---|
| **Critères d'acceptation** | À partir de quel niveau un risque est-il **acceptable** ? Qui peut l'accepter ? | « Les risques de niveau 1 à 2 sont acceptés par le propriétaire ; 3 par le directeur ; 4 et 5 sont toujours traités. » |
| **Critères d'évaluation (de réalisation)** | Comment note-t-on la **gravité** (conséquences) et la **vraisemblance** ? | Échelle de 1 à 5 pour chaque |

Les critères d'acceptation peuvent tenir compte du **temps** : un risque peut dépasser temporairement le seuil si un plan de réduction à échéance acceptable existe.

> **Faites approuver ces critères par la direction** avant de noter un seul risque : sinon les résultats seront contestés.

### Choisir une méthode

La 27005 n'impose pas de méthode : elle s'appuie sur la norme ISO 31000 comme cadre général. Une organisation peut utiliser **EBIOS Risk Manager** (méthode française de l'ANSSI, outillée dans le module WerbEBIOS), un autre cadre, ou sa propre grille, **à condition que** l'appréciation soit **cohérente, valide et comparable** d'une fois sur l'autre (exigence de la clause 6.1.2 de la 27001).

---

## 3. Identifier les risques : deux approches

La 27005:2022 décrit **deux approches** pour identifier les risques ; elles diffèrent seulement par le **niveau auquel** on commence.

| | **Approche par les événements** | **Approche par les actifs** |
|---|---|---|
| Point de départ | Les **événements redoutés** et leurs **conséquences** : scénarios « stratégiques » à partir des sources de risque et des objectifs visés | Les **actifs**, leurs **menaces** et **vulnérabilités** : scénarios « opérationnels » détaillés |
| Comment on trouve les risques | Entretiens avec la direction, les propriétaires de processus : inquiétudes, exigences issues du contexte | Inventaire des actifs (primaires et de soutien) et de leurs dépendances ; combinaison actif-menace-vulnérabilité |
| Atouts | Rapide, centré sur ce qui est **critique** pour l'organisation, sans passer des mois à inventorier | Permet un traitement **fin**, au niveau de chaque actif |
| Limites | Moins de détail technique | Long ; risque de perdre de vue les enjeux métier |

Les deux peuvent décrire le **même scénario** : l'approche par les événements descend du général au détail, l'approche par les actifs remonte de l'actif au scénario. Beaucoup d'organisations **combinent** les deux : événements pour les enjeux stratégiques, actifs pour les systèmes critiques.

> Le guide ISACA recommande d'avoir, **si possible**, une gestion des risques **orientée processus** plutôt qu'actif : les risques sont alors formulés en termes métier, plus faciles à comprendre pour leurs propriétaires, et les impacts sont mieux estimés.

### Décrire un risque

Un bon risque s'écrit en une phrase :

> **Cause → événement → conséquence sur un objectif.** Exemple : *« Un rançongiciel introduit par un courriel (cause) chiffre les serveurs de fichiers (événement) et arrête la facturation pendant plusieurs jours (conséquence). »*

### Les propriétaires de risques

Chaque risque doit avoir un **propriétaire** : une personne qui a la **responsabilité** et **l'autorité** pour le gérer, qui **comprend** le sujet et peut **décider**. Cela peut être la direction, un comité de sécurité, un responsable de processus, un propriétaire d'actif. Le guide ISACA insiste : même si le risque vient d'un système informatique, **le propriétaire est côté métier**, qui supporte l'impact économique, tandis que le service informatique **exécute** les mesures.

---

## 4. Analyser les risques

L'analyse détermine le **niveau de risque**, à partir de deux évaluations.

### Les conséquences

On évalue ce qui arrive si la confidentialité, l'intégrité ou la disponibilité est perdue : pertes de temps ou de données, **gravité** perçue (souvent en argent), **coûts de rétablissement** selon qu'il est interne ou externe. Une estimation approximative suffit souvent pour décider.

### La vraisemblance

On évalue la probabilité que le scénario se produise, en tenant compte : de l'expérience et des statistiques sur la source de risque ; pour une source **délibérée**, de la **motivation** et des **capacités** de l'attaquant ; de la **facilité d'exploitation** des vulnérabilités ; des **mesures existantes** et de leur efficacité.

### Les méthodes de cotation

| Méthode | Principe | Quand l'utiliser |
|---|---|---|
| **Qualitative** | Échelles de mots (faible, moyen, élevé) | Le plus courant ; rapide, accessible |
| **Quantitative** | Valeurs chiffrées (coût en euros, fréquence) | Si des données fiables existent |
| **Semi-quantitative** | Échelles qualitatives auxquelles on attribue des valeurs | Compromis ; permet de calculer et de comparer |

> La norme avertit qu'on peut passer **beaucoup de temps** à affiner la vraisemblance et les conséquences : pour décider, **des estimations grossières** de départ suffisent, quitte à itérer sur les risques importants.

### Exemple de matrice 5 × 5

| Vraisemblance ↓ / Gravité → | 1 Mineure | 2 Modérée | 3 Majeure | 4 Critique | 5 Catastrophique |
|---|---|---|---|---|---|
| **5 Quasi certaine** | 5 | 10 | 15 | 20 | 25 |
| **4 Probable** | 4 | 8 | 12 | 16 | 20 |
| **3 Possible** | 3 | 6 | 9 | 12 | 15 |
| **2 Peu probable** | 2 | 4 | 6 | 8 | 10 |
| **1 Rare** | 1 | 2 | 3 | 4 | 5 |

Le niveau = vraisemblance × gravité. Une règle d'acceptation possible : **1 à 6** accepté ; **8 à 12** traité par le propriétaire ; **15 et plus** traité avec validation de la direction. *Exemple pédagogique : vos critères sont les vôtres.*

---

## 5. Évaluer les risques

On **compare** le niveau de chaque risque aux **critères d'acceptation**, puis on **priorise** les risques à traiter. Les risques proches du seuil, à fort impact potentiel ou en croissance passent en tête.

---

## 6. Traiter les risques

Pour chaque risque à traiter, on choisit **une ou plusieurs options** :

| Option | Principe | Exemple |
|---|---|---|
| **Éviter** | Renoncer à l'activité qui crée le risque | Ne pas collecter une donnée dont on n'a pas besoin ; fermer un site en zone inondable |
| **Modifier** | Réduire la vraisemblance et/ou la gravité par des mesures | Authentification multifacteur, segmentation, sauvegardes hors ligne |
| **Maintenir** (conserver) | Accepter en connaissance de cause | Risque faible dont le traitement coûterait plus que l'impact |
| **Partager** | Répartir le risque avec un tiers | Assurance, externalisation avec garanties |

Le choix s'appuie sur les résultats de l'appréciation, les **coûts attendus** et les **bénéfices attendus** de chaque option, seuls ou en combinaison avec d'autres mesures.

> **Partager n'est pas se désengager.** Pour partager, au moins une mesure doit modifier la vraisemblance ou la gravité ; l'organisation délègue la mise en œuvre à une autre partie, mais le risque reste dans son système de management.

### Déterminer les mesures nécessaires

On identifie **toutes les mesures nécessaires** pour mettre en œuvre les options choisies, quelle qu'en soit la source : Annexe A, ISO/IEC 27002, normes sectorielles, guides, expérience. Les mesures sont de types **préventif**, **détectif**, **correctif**.

### Comparer à l'Annexe A

Cette étape est **propre à l'ISO 27001** : une fois les mesures déterminées, on les **compare** à celles de l'Annexe A pour **vérifier qu'aucune mesure nécessaire n'a été oubliée**. L'Annexe A n'est donc pas le point de départ, c'est un **filet de sécurité**.

---

## 7. La déclaration d'applicabilité

La **déclaration d'applicabilité** (DdA, ou *SoA*) est le **document pivot** qui relie risques, mesures et Annexe A. Pour chaque mesure de l'Annexe A, elle indique :

| Colonne | Contenu |
|---|---|
| Référence et intitulé | A.5.15 Contrôle d'accès |
| **Applicable ?** | Oui / non |
| **Justification** | Pourquoi retenue (risque traité, exigence légale, contractuelle) ou pourquoi écartée (par exemple : « pas de développement logiciel dans le périmètre ») |
| **Mise en œuvre** | État : mise en œuvre, partiellement, planifiée |
| Référence | Procédure, politique, preuve |

> Écarter une mesure est **légitime** si c'est justifié ; ce qui est une faiblesse, c'est de **tout retenir sans lien avec les risques** ou d'**exclure sans raison**. Un auditeur lit la DdA en parallèle du plan de traitement.

La DdA **dépend du périmètre** : elle doit être revue quand le périmètre change.

---

## 8. Le plan de traitement et le risque résiduel

### Le plan de traitement

Pour chaque risque traité, le plan précise :

- la **justification** du choix de l'option et les bénéfices attendus ;
- les **responsables** de l'approbation et de la mise en œuvre ;
- les **actions** proposées et les **ressources** nécessaires ;
- les **indicateurs** de performance, les **contraintes**, le suivi ;
- les **échéances** et l'**état d'avancement**.

Les actions sont **classées par priorité**, en fonction du niveau de risque et de l'urgence ; on tient compte des types de mesures (préventives, détectives, correctives), des dépendances entre mesures, et du **délai** avant qu'une mesure soit pleinement efficace.

### L'approbation et l'acceptation par les propriétaires

1. Le plan de traitement est **approuvé par les propriétaires** des risques.
2. Les **risques résiduels** (ce qui reste après traitement) sont **évalués** de nouveau (vraisemblance et gravité résiduelles).
3. Les propriétaires **acceptent** formellement ces risques résiduels, d'après les critères d'acceptation.

Si un risque dépasse le seuil **mais** doit être conservé (opportunité d'affaires, coût disproportionné), le propriétaire peut le **retenir exceptionnellement** en le **justifiant explicitement** et en commentant l'écart aux critères. La décision peut exiger l'accord d'un niveau hiérarchique supérieur.

---

## 9. Faire vivre la gestion des risques

- **Réévaluer** à intervalles planifiés et **à chaque changement important** (nouveau système, nouveau fournisseur, nouvelle menace, incident, évolution du contexte). La norme conseille de **caler le calendrier** sur le cycle budgétaire : les recommandations arrivent à temps pour les demandes de financement, et la réévaluation suit la mise en œuvre.
- **Surveiller** les facteurs qui influencent les risques et les revoir (clause 10.5 de la 27005).
- **Communiquer** et consulter (parties intéressées, direction).
- **Conserver** les informations documentées : sur les processus (méthode, critères) et sur les résultats (risques, plans).
- **Alimenter la revue de direction** et l'amélioration continue.

### Le registre des risques

Le registre rassemble les risques, leurs propriétaires, leur niveau avant et après traitement, leurs mesures et leur statut. Il n'est **pas** exigé en tant que tel par la 27001, mais il est de fait l'outil pour **prouver la cohérence** des résultats. Il contient des informations **sensibles** : prévoyez des droits d'accès adaptés.

| Champ | Exemple |
|---|---|
| Identifiant | R-012 |
| Description | Rançongiciel via courriel chiffrant les serveurs de fichiers |
| Propriétaire | Directeur des opérations |
| Gravité / Vraisemblance / Niveau initial | 4 / 4 / 16 |
| Option | Modifier |
| Mesures | A.8.7 (anti-malware), A.8.13 (sauvegarde hors ligne), A.6.3 (sensibilisation) |
| Niveau résiduel | 2 × 4 = 8 |
| Décision | Risque résiduel accepté par le directeur, revue dans six mois |

---

## 10. Un exemple complet

Cas fictif : l'**usine de Lyon**, qui fabrique des pièces mécaniques ; le périmètre du SMSI couvre le système d'information de gestion et le système de production.

**1. Contexte.** Exigences de deux grands clients (contractuelles) ; attentes du régulateur ; activité 24 h/24.
**2. Critères.** Matrice 5 × 5 ; risques ≥ 15 : validation de la direction.
**3. Identification (événements).** *« Arrêt prolongé de la ligne par une attaque sur les automates »* ; *« fuite de plans de fabrication »* ; *« compromission d'un compte de télémaintenance »*.
**4. Analyse.** Arrêt de ligne : gravité 5, vraisemblance 3 → **15** ; fuite de plans : gravité 4, vraisemblance 3 → **12** ; télémaintenance : gravité 4, vraisemblance 4 → **16**.
**5. Évaluation.** Les trois dépassent 12 ; la télémaintenance est prioritaire.
**6. Traitement.**

| Risque | Option | Mesures retenues |
|---|---|---|
| Télémaintenance compromise | Modifier | A.5.15, A.5.17, A.8.5 (authentification multifacteur), A.8.22 (cloisonnement), A.6.7 (travail à distance), A.5.20 (clauses fournisseur) |
| Arrêt de ligne | Modifier | A.8.22, A.8.13 (sauvegardes des programmes), A.5.30 (reprise), A.8.8 (correctifs et mesures compensatoires) |
| Fuite de plans | Modifier et partager | A.5.12 (classification), A.8.12 (prévention des fuites), A.5.14, clauses de confidentialité (A.6.6) |

**7. Déclaration d'applicabilité.** Chaque mesure est retenue avec la **référence au risque**. Quelques mesures sont écartées avec justification (par exemple, A.8.25 à A.8.29 écartées parce qu'il n'y a pas de développement logiciel dans le périmètre).
**8. Plan et acceptation.** Les actions sont datées et attribuées ; le directeur des opérations **accepte** le risque résiduel de télémaintenance (niveau 8) avec revue à six mois.

*Cas pédagogique et fictif.*

> Pour les systèmes industriels, l'analyse s'appuie sur la méthode de l'IEC 62443-3-2 (zones, conduits, niveau de sécurité cible) : voir le [guide IEC 62443](../5-IEC_62443/7-Approfondi_3_Analyser_les_risques_zones_et_conduits.md) et la [classification ANSSI](../6-ANSSI/2-systemes_industriels.md).

---

## 11. Pour vérifier que vous avez compris

1. Quelles sont les deux approches d'identification des risques de la 27005:2022 ?
2. Quelle différence entre critères d'acceptation et critères d'évaluation ?
3. Qui doit accepter le risque résiduel ?
4. Quelles sont les quatre options de traitement ?
5. Pourquoi compare-t-on les mesures à l'Annexe A **après** les avoir déterminées ?
6. Que doit contenir la déclaration d'applicabilité pour chaque mesure ?
7. Une organisation peut-elle utiliser EBIOS Risk Manager ?
8. Quand réévaluer les risques ?

:::debutant Réponses

1. L'approche **par les événements** et l'approche **par les actifs**.
2. Les critères d'**acceptation** disent à partir de quel niveau un risque est acceptable et par qui ; les critères d'**évaluation** servent à **noter** gravité et vraisemblance.
3. Les **propriétaires** de risques.
4. Éviter, modifier, maintenir (conserver), partager.
5. Pour utiliser l'Annexe A comme **filet de sécurité** : vérifier qu'aucune mesure nécessaire n'a été oubliée.
6. Si elle est applicable, la **justification** de l'inclusion ou de l'exclusion, et l'**état de mise en œuvre**.
7. **Oui**, tant que l'appréciation est cohérente, valide et comparable.
8. À intervalles planifiés, et à chaque **changement important** (système, fournisseur, menace, incident, contexte).

:::

---

## Pour continuer

Les mesures retenues se décrivent dans l'[Annexe A](5-Approfondi_4_Annexe_A_organisationnelles_et_personnes.md) ; la conduite du projet est dans [Mettre en œuvre, auditer, certifier](7-Approfondi_6_Mettre_en_oeuvre_auditer_certifier.md).

*Sources : ISO/IEC 27005:2022, clauses 5 à 10 (texte consulté dans la bibliothèque de l'auteur, reformulé) ; ISO/IEC 27001:2022, clauses 6.1 et 8 ; guide d'implémentation ISACA Germany Chapter, 2022, chapitre 3.6. L'exemple de matrice, le registre et le cas de l'usine de Lyon sont des exemples de l'auteur.*
