<!-- WerbReferentiels – Développé par @WerbHat -->
# Zones et conduits (3-2)

**Fascicule 3 sur 5.** Il détaille l'**IEC 62443-3-2:2020** (« Évaluation des risques de sécurité pour la conception d'un système »), la partie qui transforme une usine en un **plan de zones, de conduits et de niveaux de sécurité cibles**. C'est la méthode la plus utile de la série : tout le reste (exigences, achats, audits) en découle.

:::debutant L'essentiel en quelques phrases

On ne protège pas « toute l'usine » d'un bloc. On commence par **dessiner la carte** : ce qui est dans le périmètre, ce qui serait le plus grave si c'était attaqué, comment on regroupe les équipements en **zones**, comment ces zones se parlent (**conduits**). Ensuite, pour chaque zone, on décide **quel niveau de protection** viser (le **SL-T**). La norme découpe ce travail en **7 grandes étapes**, notées ZCR 1 à ZCR 7.

:::

## Sommaire

1. Vue d'ensemble de la méthode
2. ZCR 1 — Identifier le système étudié (SUC)
3. ZCR 2 — Évaluation initiale du risque
4. ZCR 3 — Découper en zones et conduits
5. ZCR 4 — Comparer le risque initial au risque tolérable
6. ZCR 5 — Évaluation détaillée du risque (13 sous-étapes)
7. ZCR 6 — Documenter les exigences de cybersécurité
8. ZCR 7 — Approbation par le propriétaire d'actifs
9. Le cas fil rouge : la ligne de conditionnement
10. Les erreurs fréquentes
11. Les livrables et leur suivi dans WerbIEC62443
12. Pour vérifier que vous avez compris

---

## 1. Vue d'ensemble de la méthode

### 1.1 Les quatre idées

1. **Un périmètre précis** : le système étudié, appelé **SUC** (*System Under Consideration*).
2. **Un risque initial « au pire »** : on suppose le système compromis et on regarde la pire conséquence plausible.
3. **Un découpage** en zones et conduits selon le risque et les caractéristiques communes.
4. **Une analyse détaillée** pour les zones dont le risque dépasse ce que l'organisation tolère, qui aboutit à un **niveau de sécurité cible (SL-T)** et à des **exigences de cybersécurité** que le propriétaire approuve.

### 1.2 Le déroulé

| Étape | Nom | Résultat |
|---|---|---|
| **ZCR 1** | Identifier le SUC | Périmètre, points d'accès |
| **ZCR 2** | Évaluation initiale du risque | Risque « au pire » du système |
| **ZCR 3** | Découper en zones et conduits | Plan des zones et conduits |
| **ZCR 4** | Comparer au risque tolérable | Décision : analyse détaillée ou non, par zone |
| **ZCR 5** | Évaluation détaillée | Menaces, vulnérabilités, risques, SL-T, contre-mesures |
| **ZCR 6** | Documenter | Spécification des exigences de cybersécurité (CRS) |
| **ZCR 7** | Approbation | Risque résiduel accepté par le propriétaire |

Les lettres **ZCR** signifient *Zone and Conduit Requirement* : exigences relatives aux zones et conduits. Les sous-étapes sont numérotées ZCR 3.1, 5.4, 6.2, etc.

### 1.3 Qui fait quoi

- Le **propriétaire d'actifs** (l'exploitant) pilote, fournit la matrice de risques approuvée, valide et **accepte le risque résiduel**.
- L'**intégrateur** ou un consultant mène souvent les ateliers et rédige.
- L'**équipe projet** réunit automatisme, exploitation, maintenance, sûreté, informatique, parfois le fabricant. La norme suppose des **ateliers** avec des personnes qui connaissent le procédé.

:::plus Une méthode, pas un formulaire

La 3-2 ne prescrit pas **comment** conduire l'analyse (ISO 31000, NIST SP 800-39 ou ISO/IEC 27005 conviennent), mais elle impose **ce qu'elle doit produire**. L'analyse initiale et l'analyse détaillée doivent être **dérivées du même cadre** et utiliser une **échelle de risque cohérente**, pour que les résultats se comparent. Elle peut aussi s'appuyer sur les analyses existantes : analyses de dangers (HAZOP, LOPA) et analyses de sûreté fonctionnelle (IEC 61511).

:::

---

## 2. ZCR 1 — Identifier le système étudié (SUC)

*(3-2, 4.2)*

### 2.1 L'exigence

L'organisation doit **identifier clairement le SUC**, avec la **frontière de sécurité** et **tous les points d'accès** à ce système (ZCR 1.1).

### 2.2 Pourquoi c'est la base de tout

Tout ce qui suit s'appuie sur ce périmètre. Un périmètre flou donne des zones incomplètes et des accès oubliés. Le SUC inclut **tous les actifs nécessaires pour fournir une solution d'automatisation complète**. Une organisation peut posséder plusieurs systèmes de contrôle : chacun peut être un SUC.

### 2.3 Que mettre dans le SUC

La norme cite comme sous-systèmes possibles : systèmes de contrôle de base (BPCS), systèmes de contrôle distribué (DCS), **systèmes instrumentés de sécurité (SIS)**, systèmes de supervision et d'acquisition (SCADA), paquets fournis par les constructeurs de machines, ainsi que les technologies émergentes (IoT industriel, cloud).

### 2.4 Comment procéder

1. Rassembler les **documents existants** : inventaire, schémas d'architecture, schémas réseau, flux de données.
2. Placer la **frontière** : où s'arrête le système ?
3. Lister les **points d'accès** de toute nature : liaisons vers le réseau d'entreprise, accès distants des prestataires, passerelles de données vers l'historien, ports de maintenance, connexions cellulaires, supports amovibles, WiFi, liaisons vers d'autres systèmes.
4. Faire **relire** le périmètre par l'exploitant et par un automaticien.

### 2.5 Livrable : la fiche SUC

| Rubrique | Contenu |
|---|---|
| Nom | Identifiant du système |
| Fonction | Ce qu'il fait, quel procédé ou équipement il commande |
| Frontière | Ce qui est inclus ; ce qui est exclu et pourquoi |
| Actifs | Inventaire (automates, postes, réseau, logiciels, supports) |
| Points d'accès | Logiques et physiques |
| Interfaces | Autres systèmes connectés, fournisseurs |
| Propriétaire | Responsable du système |

:::debutant Piège classique

Oublier **les accès de maintenance** ou **les liaisons cellulaires** installées par un constructeur de machine pour sa télémaintenance. Ce sont, très souvent, les portes réellement utilisées par un attaquant. La norme précise d'ailleurs que les accès doivent figurer dans la description.

:::

---

## 3. ZCR 2 — Évaluation initiale du risque

*(3-2, 4.3)*

### 3.1 L'exigence

L'organisation doit évaluer le risque du SUC (ou confirmer qu'une évaluation précédente reste valable) pour identifier le **pire risque non atténué** qui résulterait de l'interférence, de la rupture ou de la mise hors service des opérations critiques (ZCR 2.1).

### 3.2 Ce que cela veut dire

On se pose **une seule question** : *si ce système était compromis, quelle serait la pire conséquence plausible ?* On **ne tient pas compte** des mesures existantes. C'est volontairement grossier : le but est de **hiérarchiser** (quels systèmes méritent une analyse détaillée) et de **guider le découpage en zones**.

### 3.3 Dimensions de conséquence à considérer

La norme cite : santé, sécurité des personnes, environnement, interruption d'activité, perte de production, qualité du produit, finances, juridique et réglementaire, réputation. Pour les procédés dangereux, il faut **s'appuyer sur l'analyse de dangers (PHA)** et sur les évaluations de sûreté fonctionnelle (IEC 61511) pour identifier les pires impacts. On tient aussi compte du **renseignement sur les menaces** (agences gouvernementales, centres d'échange sectoriels).

### 3.4 Les outils

L'évaluation initiale s'appuie souvent sur une **matrice de risques** (probabilité × gravité) que l'organisation utilise déjà. L'annexe B de la 3-2 en montre plusieurs exemples : 3 × 3, 3 × 5, 5 × 5, 3 × 4. Le point important : **il faut utiliser la matrice approuvée par le propriétaire d'actifs**, pas en inventer une.

Exemple d'échelle de **probabilité** à cinq niveaux (annexe B, adaptée) :

| Niveau | Mot-clé | Description | Fréquence indicative |
|---|---|---|---|
| 1 | Certain | Presque certain | plus de 10⁻¹ par an |
| 2 | Probable | Susceptible de se produire | de 10⁻¹ à 10⁻³ par an |
| 3 | Possible | Assez possible, pas inhabituel | de 10⁻³ à 10⁻⁴ par an |
| 4 | Improbable | Concevable mais très peu probable | de 10⁻⁴ à 10⁻⁵ par an |
| 5 | Exceptionnel | Si improbable qu'on le suppose impossible | moins de 10⁻⁵ par an |

Exemple de **catégories de gravité** (A forte, B moyenne, C faible), qui croisent plusieurs colonnes : arrêt d'exploitation sur un site ou plusieurs, arrêt de services, effets financiers, conséquences juridiques, confiance du public, atteinte aux personnes (sur site ou hors site), atteinte à l'environnement. Par exemple, la catégorie A comprend un décès, un arrêt de plus de sept jours sur un site, une infraction pénale, ou une pollution étendue ; la catégorie C comprend des premiers soins, un arrêt de moins d'une journée, aucune conséquence juridique.

### 3.5 Livrable

Un **tableau d'évaluation initiale** par sous-système : conséquence au pire, catégorie de gravité, décision (« à analyser en détail »).

---

## 4. ZCR 3 — Découper en zones et conduits

*(3-2, 4.4)*

### 4.1 L'exigence de base (ZCR 3.1)

L'organisation doit **regrouper les actifs de l'IACS et actifs associés en zones ou conduits**, en fonction du risque. Le regroupement s'appuie sur les résultats de l'évaluation initiale ou sur d'autres critères : criticité des actifs, fonction opérationnelle, emplacement physique ou logique, accès nécessaires (moindre privilège), organisation responsable.

### 4.2 Pourquoi regrouper

L'objectif est d'**identifier les actifs qui partagent les mêmes exigences de sécurité** et d'identifier les **mesures communes** pour réduire le risque. L'affectation d'un actif à une zone peut être **ajustée** après l'analyse détaillée.

### 4.3 Un point de départ efficace

La norme suggère de **partir des zones opérationnelles** de l'installation (stockage des matières, fabrication, finition…), puis de les **diviser par couches fonctionnelles** : systèmes d'exécution de la production (MES), supervision (IHM), contrôle de base (automates, RTU, DCS), systèmes de sécurité. Le **modèle de Purdue** (IEC 62264-1) ou les **architectures de référence** des fabricants sont de bons points d'appui.

### 4.4 Les règles de séparation (ZCR 3.2 à 3.6)

La norme donne cinq exigences ou recommandations d'**affectation**. Elles décrivent ce qu'on **doit** ou **devrait** séparer.

| Règle | Statut | À séparer | Pourquoi |
|---|---|---|---|
| **ZCR 3.2** | **Exigence** | Les actifs **IACS** des actifs **bureautiques et d'entreprise** | Fonctions, responsables, risques et emplacements sont fondamentalement différents ; l'IACS peut avoir des effets sur la santé, la sécurité et l'environnement |
| **ZCR 3.3** | **Exigence** | Les actifs de **sécurité fonctionnelle** des actifs non liés à la sécurité | Ils ont des exigences de sécurité différentes, généralement plus élevées ; si on ne peut pas les séparer, **toute la zone est identifiée comme zone de sécurité** |
| **ZCR 3.4** | Recommandation | Les **appareils temporaires** (portables de maintenance, supports USB, équipements portables) | Ils sont exposés à des menaces plus variées et peuvent se connecter ailleurs ; sauf équipement qui ne quitte jamais la zone |
| **ZCR 3.5** | Recommandation | Les appareils **sans fil** des appareils filaires | Un signal radio n'est pas arrêté par une clôture ou une armoire ; le point d'accès sans fil se modélise comme le **conduit** entre zone sans fil et zone filaire |
| **ZCR 3.6** | Recommandation | Les appareils qui se connectent via des **réseaux externes** | L'accès distant (salariés, fournisseurs, partenaires) est hors de la frontière physique : zone distincte avec ses propres exigences |

### 4.5 Les conduits

Un conduit est un regroupement de **canaux de communication** partageant les mêmes exigences. Pour chaque conduit, documentez :

- les **extrémités** (zones reliées) ;
- les **protocoles et ports** autorisés ;
- le **sens** et l'**initiateur** de la connexion ;
- le **propriétaire** du conduit ;
- le **dispositif qui applique les règles** : pare-feu, passerelle unidirectionnelle (diode), serveur de rebond, proxy.

> Attention : un équipement relié à deux réseaux (à deux interfaces) est, de fait, un **conduit** même si on ne l'a pas prévu comme tel.

### 4.6 Un exemple de découpage

![Exemple de zones et de conduits pour une ligne de production fictive](../5-IEC_62443/zones_conduits.svg)

Dans cet exemple fictif : l'entreprise (Z1) est séparée de la zone industrielle par une zone démilitarisée (Z2) ; la supervision et l'ingénierie (Z3) sont séparées du contrôle-commande (Z4) ; la sécurité fonctionnelle (Z5) est une **zone à part** (ZCR 3.3) ; les accès distants (Z6) passent par un conduit à contrôle renforcé (ZCR 3.6). Une zone supplémentaire (non dessinée) peut regrouper les **appareils temporaires** (ZCR 3.4), reliés par un conduit dédié.

### 4.7 Livrable

Un **schéma de zones et de conduits** (ZCR 6.3) où **chaque actif est affecté à une zone ou à un conduit**, accompagné d'un tableau de leurs caractéristiques (voir ZCR 6.4).

:::debutant Comment savoir si mon découpage est bon ?

Posez-vous trois questions pour chaque zone : (1) tous les équipements ont-ils **la même criticité** ? (2) ont-ils **le même responsable** ? (3) les flux qui y entrent et en sortent sont-ils **connus et limités** ? Si une réponse est « non », la zone est trop large : divisez-la. Si, à l'inverse, vous avez 40 zones de 2 équipements, vous avez trop découpé : regroupez ce qui partage les mêmes exigences.

:::

---

## 5. ZCR 4 — Comparer le risque initial au risque tolérable

*(3-2, 4.5)*

### 5.1 L'exigence (ZCR 4.1)

Le risque initial de ZCR 2 est comparé au **risque tolérable** de l'organisation. S'il le **dépasse**, une **analyse détaillée** (ZCR 5) est obligatoire.

### 5.2 Ce que cela veut dire

Le **risque tolérable** est fixé par l'organisation dans sa politique de gestion des risques : ce qu'elle accepte de supporter. Si le pire scénario d'une zone est de toute façon sous ce seuil, **inutile d'aller plus loin**, à condition de **consigner la justification**. Si le pire scénario le dépasse, on détaille.

> Cette étape fait gagner du temps : l'historien, par exemple, peut très bien être sous le seuil, tandis que le système de sécurité fonctionnelle ne le sera jamais.

---

## 6. ZCR 5 — Évaluation détaillée du risque (13 sous-étapes)

*(3-2, 4.6)*

Elle s'applique à **chaque zone et conduit** concerné. Si plusieurs zones partagent les mêmes menaces, conséquences et actifs, on peut les **analyser ensemble**. Si une zone est **standardisée** (copie d'une architecture de référence), on peut **réutiliser** les résultats.

### 6.1 Vue d'ensemble

| Sous-étape | Question | Résultat |
|---|---|---|
| **5.1** Identifier les menaces | Qui ou quoi peut nuire ? | Liste des menaces |
| **5.2** Identifier les vulnérabilités | Quelles faiblesses ? | Liste des vulnérabilités |
| **5.3** Conséquence et impact | Quelle gravité si la menace réussit ? | Impact |
| **5.4** Probabilité sans mesures | Quelle chance ? | Probabilité non atténuée |
| **5.5** Risque non atténué | Probabilité × impact | Risque « brut » |
| **5.6** Déterminer le **SL-T** | Quel niveau viser ? | SL-T de la zone/du conduit |
| **5.7** Comparer au risque tolérable | Trop haut ? | Accepter, transférer ou atténuer |
| **5.8** Contre-mesures existantes | Qu'a-t-on déjà ? | Liste évaluée |
| **5.9** Réévaluer probabilité et impact | Avec ces mesures ? | Valeurs atténuées |
| **5.10** Risque résiduel | Que reste-t-il ? | Risque résiduel |
| **5.11** Comparer au risque tolérable | Acceptable ? | Accepter, transférer ou atténuer |
| **5.12** Contre-mesures supplémentaires | Que faut-il ajouter ? | Plan de réduction |
| **5.13** Documenter et communiquer | Qui doit savoir ? | Rapport archivé |

### 6.2 ZCR 5.1 — Identifier les menaces

La liste des menaces affectant les actifs de la zone ou du conduit. Une bonne description comprend : la **source** de la menace ; sa **capacité** ou son niveau de compétence ; les **vecteurs** possibles ; les **actifs** potentiellement touchés. On peut **regrouper** par classes pour éviter une liste interminable.

Exemples fournis par la norme :

- un employé non malveillant accède physiquement à la zone de contrôle et branche une clé USB sur un ordinateur ;
- une personne de support autorisée accède logiquement à la zone avec un portable infecté ;
- un employé non malveillant ouvre un courriel d'hameçonnage et compromet ses identifiants.

### 6.3 ZCR 5.2 — Identifier les vulnérabilités

La zone ou le conduit est analysé pour documenter les **vulnérabilités connues** de ses actifs, y compris les points d'accès. Une approche courante est l'**évaluation de vulnérabilités** (la 3-2 renvoie à la spécification ISA-TR84.00.09), complétée par les sources publiques (équipes de réponse aux incidents des systèmes de contrôle, fournisseurs).

Catégories utiles à examiner : comptes partagés ou par défaut, réseau à plat, protocoles non authentifiés, logiciels non maintenus, supports amovibles non contrôlés, accès distants permanents, absence de journalisation.

### 6.4 ZCR 5.3 — Conséquence et impact

Chaque scénario de menace est évalué : **conséquence** au pire sur les domaines retenus (sécurité des personnes, pertes financières, interruption d'activité, environnement). Si l'impact au pire est faible, l'équipe peut **passer à la menace suivante**. On réutilise les analyses de dangers existantes et l'échelle de conséquence de l'organisation.

### 6.5 ZCR 5.4 — Probabilité sans mesures

La **probabilité non atténuée** est la chance que la menace se réalise **sans tenir compte des contre-mesures cyber existantes** (on les élimine « par hypothèse »). Sont cependant prises en compte les protections **inhérentes** aux composants et les couches de protection **non cyber** : sécurité physique, protections mécaniques (soupapes), procédures d'urgence.

Facteurs : motivation et capacité de la source, historique de menaces similaires, vulnérabilités connues, attractivité de la cible.

La norme autorise aussi les méthodes **fondées uniquement sur la conséquence**, qui supposent une probabilité constante.

### 6.6 ZCR 5.5 — Risque non atténué

On **combine** impact et probabilité (souvent avec la matrice de risques).

### 6.7 ZCR 5.6 — Déterminer le SL-T

**Le moment clé.** Un SL-T doit être établi pour **chaque zone et conduit**. Il peut s'exprimer par **une valeur unique** ou, mieux, par un **vecteur** de sept valeurs (une par exigence fondamentale), comme le décrit l'annexe A de la 3-3.

**Il n'existe pas de méthode prescrite.** Trois approches courantes :

1. **Par l'écart de risque** : le SL-T est fixé d'après la différence entre risque non atténué et risque tolérable.
2. **Par les définitions** des niveaux : on compare l'attaquant plausible aux définitions de SL 1 à SL 4.
3. **Par itération avec la matrice** : on part d'une estimation raisonnable du SL (même « aucun »), on évalue le risque en tenant compte des contre-mesures impliquées par ce niveau ; si le risque est inacceptable, **on monte le niveau** (donc on ajoute des contre-mesures) jusqu'à ce qu'il soit acceptable ; le niveau obtenu devient le SL-T.

| Niveau | Protège contre | Exemple d'usage |
|---|---|---|
| SL 1 | Violation fortuite ou accidentelle | Zones peu exposées, sans enjeu fort |
| SL 2 | Violation intentionnelle, moyens simples, faible motivation | Défaut raisonnable pour des zones industrielles courantes |
| SL 3 | Violation intentionnelle, moyens sophistiqués, compétences industrielles, motivation modérée | Zones critiques, sécurité des personnes, accès distants |
| SL 4 | Idem avec ressources étendues, motivation élevée | Infrastructures critiques très exposées |

> Le niveau n'est pas un **chiffre à copier** d'un voisin. Un SL-T se **justifie** par le scénario, l'attaquant plausible et la conséquence.

:::plus Le vecteur de niveaux : un exemple

Une zone d'automates pilotant un four : **FR 1 (authentification) 2, FR 2 (contrôle d'usage) 2, FR 3 (intégrité) 3, FR 4 (confidentialité) 1, FR 5 (flux) 3, FR 6 (réponse aux événements) 2, FR 7 (disponibilité) 3**. L'intégrité et la disponibilité sont renforcées, la confidentialité ne l'est pas : les recettes ne sont pas secrètes, mais un four qui chauffe trop est dangereux. Le vecteur dit **où concentrer l'effort**.

:::

### 6.8 ZCR 5.7 — Comparer au risque tolérable

Le risque non atténué de **chaque menace** est comparé au risque tolérable. S'il le dépasse, l'organisation détermine s'il faut **accepter, transférer ou atténuer**. Pour atténuer, on poursuit en ZCR 5.8 à 5.13. Sinon, on documente (5.13) et on passe à la menace suivante.

### 6.9 ZCR 5.8 à 5.12 — Contre-mesures et risque résiduel

- **5.8** : identifier et **évaluer les contre-mesures existantes**. La 3-3 aide en attribuant à chaque exigence un niveau de capacité (SL-C), ce qui permet d'estimer leur efficacité.
- **5.9** : **réévaluer** la probabilité et l'impact **compte tenu** des contre-mesures (techniques, administratives, procédurales).
- **5.10** : calculer le **risque résiduel** par menace.
- **5.11** : le comparer au risque tolérable. S'il dépasse : accepter, transférer ou atténuer selon la politique.
- **5.12** : identifier les **contre-mesures supplémentaires** pour les menaces dont le risque résiduel est trop élevé (sauf décision de tolérer ou transférer). Une option : **déplacer un actif** d'une zone moins protégée vers une zone plus protégée pour profiter de ses mesures. La 3-3 sert de catalogue de contre-mesures, avec leur SL-C, ce qui aide aussi à comparer **coût et complexité**.

### 6.10 ZCR 5.13 — Documenter et communiquer

Les résultats sont **documentés, rapportés et mis à disposition** des parties prenantes. La documentation doit :

- porter une **classification** (elle contient des vulnérabilités sensibles) ;
- indiquer la **date de chaque séance** et les **noms et fonctions** des participants ;
- archiver les **documents sources** : schémas d'architecture, analyses de dangers, évaluations de vulnérabilités, bilans d'écarts, sources de renseignement sur les menaces.

> Une analyse de risques est un **document vivant** : il sert aux tests, aux audits et aux analyses futures.

---

## 7. ZCR 6 — Documenter les exigences de cybersécurité

*(3-2, 4.7)*

### 7.1 La spécification des exigences de cybersécurité (CRS)

Une **CRS** (*Cyber Security Requirements Specification*) doit être créée (ZCR 6.1). Elle consigne les **contre-mesures obligatoires** du SUC d'après l'analyse détaillée, plus les exigences générales issues des politiques, normes et réglementations de l'entreprise ou du site. Elle n'est pas forcément **un seul document** : beaucoup d'organisations la placent dans d'autres documents d'ingénierie.

### 7.2 Contenu minimal

| ZCR | Contenu | Détail |
|---|---|---|
| **6.2** | **Description du SUC** | Nom, fonction et usage, équipement ou procédé commandé ; illustration avec flux de données et de procédé |
| **6.3** | **Dessins des zones et conduits** | Plan de l'ensemble, **chaque actif** affecté à une zone ou un conduit |
| **6.4** | **Caractéristiques des zones et conduits** | Quatorze rubriques (voir plus bas) |
| **6.5** | **Hypothèses d'environnement d'exploitation** | Environnement physique (plans de site, plans d'étage, schémas de câblage) et logique (réseaux, protocoles, systèmes interfacés, électricité, ventilation, détection incendie) |
| **6.6** | **Environnement de menaces** | Menaces actuelles et émergentes, **avec les sources** (équipes d'intervention, centres d'échange sectoriels, fournisseurs, agences, services de renseignement) |
| **6.7** | **Politiques de sécurité de l'organisation** | Contre-mesures qui mettent en œuvre les politiques de base |
| **6.8** | **Risque tolérable** | Seuil retenu, pour que tous les acteurs le connaissent |
| **6.9** | **Exigences réglementaires** | Textes applicables |

### 7.3 Les 14 caractéristiques d'une zone ou d'un conduit (ZCR 6.4)

| N° | Rubrique | Pourquoi c'est utile |
|---|---|---|
| a | Nom ou identifiant unique | Pour la conception et la documentation |
| b | Organisation(s) responsable(s) | Qui répond de la sécurité (le responsable et l'exécutant peuvent différer) |
| c | Frontière logique | Délimite la zone et repère le point où passent les communications |
| d | Frontière physique | À documenter si la sécurité physique est nécessaire pour atteindre le SL-T |
| e | Désignation de sûreté | Zone liée à la sécurité fonctionnelle ou non |
| f | Points d'accès logiques | Là où l'information électronique traverse la frontière |
| g | Points d'accès physiques | Clôtures, portes, armoires |
| h | Flux de données par point d'accès | Source, destination, protocole : pour détecter les anomalies |
| i | Zones ou conduits connectés | Pour repérer tous les accès |
| j | Actifs : classification, criticité, valeur métier | Pour mesurer la conséquence d'une compromission |
| k | **SL-T** | Niveau de protection requis |
| l | Exigences de sécurité applicables | Pour atteindre le SL-T (à finaliser après l'analyse détaillée) |
| m | Politiques de sécurité applicables | Idem, côté organisation |
| n | Hypothèses et dépendances externes | Alimentation propre, couches de sécurité physique et réseau supplémentaires |

---

## 8. ZCR 7 — Approbation par le propriétaire d'actifs

*(3-2, 4.8)*

### 8.1 L'exigence (ZCR 7.1)

La spécification doit être **approuvée par le propriétaire d'actifs** ou son représentant.

### 8.2 Pourquoi c'est une étape à part

Le propriétaire est **celui qui assume le risque résiduel** : l'intégrateur construit conformément à la spécification, mais **n'accepte pas** le risque à sa place. Cette approbation doit être **formelle, datée, tracée** et porter sur le **risque résiduel**, pas seulement sur les exigences.

:::debutant Un exemple

L'intégrateur remet la CRS : « zone des automates : SL-T 3 pour l'intégrité. Reste un risque résiduel parce que le fabricant d'un automate ne peut pas signer ses mises à jour, compensé par une zone dédiée et une surveillance du trafic. » Le directeur d'usine **signe** : il accepte ce risque et la mesure compensatoire. Sans cette signature, la CRS n'est qu'un avis.

:::

### 8.3 Ce qui doit déclencher une nouvelle analyse

- un **nouveau conduit** (nouvelle connexion) ;
- l'arrivée d'un **fournisseur avec accès distant** ;
- un **changement de procédé** ou d'architecture ;
- une **évolution de la menace** ou de la réglementation ;
- un **incident** significatif ;
- l'expiration de la période de revue fixée par la politique.

La CRS doit être **sous gestion des modifications** : les intégrateurs construisent sur elle, les auditeurs testent contre elle.

---

## 9. Le cas fil rouge : la ligne de conditionnement

Les fascicules 3, 4 et 5 suivent le même exemple **fictif** : la **ligne de conditionnement L2** de l'usine de Lyon (comme dans les données de démonstration de WerbSMSI). Aucune donnée ne vient d'une installation réelle.

### 9.1 ZCR 1 — Le SUC

**Fonction** : remplir, boucher, étiqueter et palettiser des bouteilles.
**Frontière** : de l'automate principal aux automates d'îlot, au système de sécurité de palettisation, à la supervision et au poste d'ingénierie, plus l'historien miroir en zone démilitarisée.
**Actifs** : un automate principal ; trois automates d'îlot ; deux variateurs réseau ; un automate de sécurité (SIS) de l'îlot de palettisation ; un poste de supervision (IHM) ; un poste d'ingénierie ; un serveur historien ; un commutateur industriel ; un pare-feu industriel ; un serveur de rebond.
**Points d'accès** : liaison vers le réseau d'entreprise (flux historien), télémaintenance du constructeur de la ligne (VPN), port USB du poste d'ingénierie, portable du prestataire pour les mises à jour, tablette de maintenance en WiFi.

### 9.2 ZCR 2 — Risque initial

| Sous-système | Pire conséquence plausible | Gravité (A/B/C) | Décision |
|---|---|---|---|
| Automate de sécurité de palettisation | Blessure grave d'un opérateur si la fonction d'arrêt est neutralisée | **A** | Analyse détaillée |
| Automates de contrôle | Arrêt de la ligne plus de deux jours, production hors spécification | **B** | Analyse détaillée |
| Supervision et poste d'ingénierie | Perte de contrôle visuel, modification d'un programme d'automate | **B** | Analyse détaillée |
| Historien miroir | Perte de données d'historique | **C** | Sous le seuil, justification consignée |

### 9.3 ZCR 3 — Zones et conduits

| Zone | Contenu | Règle appliquée |
|---|---|---|
| **Z1** Entreprise | ERP, messagerie | Hors périmètre IACS (ZCR 3.2) |
| **Z2** Zone démilitarisée industrielle | Serveur de rebond, historien miroir | Passage unique entre IT et OT |
| **Z3** Supervision et ingénierie | IHM, poste d'ingénierie, historien | Couche supervision |
| **Z4** Contrôle-commande | Automates, variateurs, réseau de terrain | Couche contrôle |
| **Z5** Sécurité fonctionnelle | Automate de sécurité | ZCR 3.3 |
| **Z6** Accès distants | Prestataire, VPN | ZCR 3.6 |
| **Z7** Équipements temporaires | Portables et tablettes de maintenance | ZCR 3.4 et 3.5 |

| Conduit | Reliant | Dispositif |
|---|---|---|
| **C1** | Z1 ↔ Z2 | Pare-feu entreprise |
| **C2** | Z2 ↔ Z3 | Pare-feu industriel, flux filtrés |
| **C3** | Z3 ↔ Z4 | Segmentation réseau, protocoles industriels autorisés |
| **C4** | Z4 ↔ Z5 | Liaison minimale, sens et données limités |
| **C5** | Z2 ↔ Z6 | Serveur de rebond, authentification multifacteur |
| **C6** | Z6 ↔ Z3 | Session contrôlée et enregistrée |
| **C7** | Z7 ↔ Z3 | Point de connexion unique, contrôle préalable |

### 9.4 ZCR 5.6 — SL-T (exemples)

| Zone | FR 1 | FR 2 | FR 3 | FR 4 | FR 5 | FR 6 | FR 7 |
|---|---|---|---|---|---|---|---|
| Z2 DMZ | 2 | 2 | 2 | 1 | 3 | 2 | 2 |
| Z3 Supervision | 2 | 2 | 2 | 1 | 2 | 2 | 2 |
| Z4 Contrôle-commande | 2 | 2 | 3 | 1 | 3 | 2 | 3 |
| Z5 Sécurité fonctionnelle | 3 | 3 | 3 | 1 | 3 | 2 | 3 |
| Z6 Accès distants | 3 | 3 | 2 | 2 | 3 | 3 | 2 |
| Z7 Équipements temporaires | 2 | 2 | 2 | 1 | 2 | 2 | 1 |

*Valeurs pédagogiques, non à reprendre telles quelles.*

### 9.5 ZCR 5.8 à 5.12 — Un scénario complet

**Scénario** : un technicien branche un portable infecté sur le poste d'ingénierie pendant une maintenance.

| Élément | Valeur |
|---|---|
| Menace | Portable de prestataire infecté, branché sur le poste d'ingénierie |
| Vulnérabilités | Aucun contrôle du portable, droits administrateur partagés, USB ouvert |
| Impact | Modification d'un programme d'automate → arrêt prolongé (B), voire danger (A) si l'automate de sécurité est atteint |
| Probabilité non atténuée | Possible (3) |
| Risque non atténué | Élevé |
| Contre-mesures existantes | Aucune |
| Risque résiduel avant ajout | Élevé |
| Contre-mesures supplémentaires | Zone Z7 + point de connexion contrôlé ; compte nominatif ; suppression des droits administrateur partagés ; blocage USB sauf contrôle préalable ; sauvegarde des programmes avec empreinte ; surveillance du trafic de programmation |
| Risque résiduel après ajout | Moyen (accepté par le propriétaire, ZCR 7) |

### 9.6 ZCR 6 et ZCR 7

La CRS reprend : fiche SUC, schéma des zones et conduits, caractéristiques des sept zones et sept conduits, SL-T, hypothèses (l'alimentation électrique est fiable, la sécurité physique de la salle d'armoires est assurée), environnement de menaces (sources suivies), politiques applicables, risque tolérable, textes applicables. La **directrice d'usine** l'approuve, avec le **risque résiduel** consigné.

---

## 10. Les erreurs fréquentes

| Erreur | Conséquence | Remède |
|---|---|---|
| Périmètre flou (« tout l'atelier ») | Zones incomplètes, accès oubliés | Dessiner la frontière et lister les points d'accès (ZCR 1) |
| Accès de maintenance oubliés | Porte dérobée non analysée | Interviewer maintenance et constructeurs |
| Zones trop larges ou trop nombreuses | Mesures inadaptées ou ingérables | Test des trois questions (criticité, responsable, flux) |
| Système de sécurité fonctionnelle mêlé au contrôle de base | Niveau tiré vers le bas ou conflit de responsabilités | Zone dédiée (ZCR 3.3) |
| Matrice de risques inventée par le consultant | Résultats contestés | Utiliser la matrice approuvée par le propriétaire |
| Mesures existantes comptées dans la probabilité « non atténuée » | Risque brut sous-estimé | Les « éliminer par hypothèse » en 5.4 |
| SL-T identique partout | Gaspillage ou insuffisance | Vecteur par zone et par FR |
| Analyse non datée, participants non notés | Analyse non défendable | ZCR 5.13 : dates, noms, fonctions |
| CRS sans approbation | Risque non assumé | ZCR 7 |
| Analyse jamais revue | Obsolescence | Revue à chaque changement et à intervalle fixé |
| Mesure de sécurité qui coupe une fonction essentielle | Arrêt de production ou risque de sécurité | Tester avant déploiement (3-3, 4.2) |

---

## 11. Les livrables et leur suivi dans WerbIEC62443

| Livrable | Origine | Dans WerbIEC62443 |
|---|---|---|
| Fiche SUC | ZCR 1 | Cadrage : fiche d'identification du système, périmètre inclus et exclu |
| Évaluation initiale | ZCR 2 | Note de cadrage, annexes |
| Zones, conduits, SL-T | ZCR 3, 5, 6 | Zones et conduits avec leur niveau cible par exigence fondamentale |
| Exigences retenues | ZCR 6 | Référentiel des exigences de la 3-3 (51 SR, 49 RE) avec niveau minimal |
| Plan de traitement | ZCR 5.12 | Plan de traitement : actions, priorités, critères de réussite |
| Approbation | ZCR 7 | Approbation du cadrage, tracée au journal |
| Prestataires | 2-4 | Prestataires et cahier d'exigences |

Les zones et conduits publiés par le module sont repris par les autres modules du site (par exemple pour rattacher un inventaire à une zone).

---

## 12. Pour vérifier que vous avez compris

1. Que signifie ZCR ?
2. À quoi sert l'évaluation initiale (ZCR 2) si une analyse détaillée suit ?
3. Quelles sont les deux séparations **obligatoires** et les trois **recommandées** de ZCR 3.2 à 3.6 ?
4. Pourquoi élimine-t-on les contre-mesures existantes pour calculer la probabilité non atténuée ?
5. Citez les trois approches possibles pour déterminer un SL-T.
6. Combien de caractéristiques doit-on documenter pour une zone ou un conduit ?
7. Qui approuve la CRS et pourquoi ?
8. Qu'est-ce qui doit déclencher une nouvelle analyse ?

:::debutant Réponses

1. *Zone and Conduit Requirement* : exigence relative aux zones et conduits.
2. À **hiérarchiser** les systèmes (lesquels méritent une analyse détaillée) et à guider le **découpage** en zones.
3. Obligatoires : IACS séparé de l'entreprise (3.2) ; actifs de sécurité fonctionnelle séparés (3.3). Recommandées : appareils temporaires (3.4), sans fil (3.5), connectés par réseaux externes (3.6).
4. Pour mesurer le risque **brut**, puis juger l'**efficacité** des mesures en comparant au risque résiduel.
5. Par l'écart entre risque non atténué et risque tolérable ; par les définitions des SL ; par itération avec une matrice de risques jusqu'à un risque acceptable.
6. **Quatorze** (a à n).
7. Le **propriétaire d'actifs**, car il assume le risque résiduel.
8. Nouveau conduit, nouveau fournisseur avec accès distant, changement de procédé ou d'architecture, évolution de la menace ou de la réglementation, incident, échéance de revue.

:::

---

## Pour continuer

Le [fascicule 4](8-Approfondi_4_Exigences_du_systeme.md) présente la 3-3 : une fois le SL-T connu, quelles **exigences techniques** appliquer, exigence par exigence.

## Sources du fascicule

- IEC 62443-3-2:2020, chapitres 4 (ZCR 1 à 7), annexes A (niveaux de sécurité) et B (matrices de risques) — texte consulté, reformulé ici.
- IEC 62443-3-3:2013, annexe A (vecteur de niveaux).
- IEC 62443-1-1:2009, chapitres 5.9 à 5.12 (zones, conduits, niveaux).
- ISA — [page de la série](https://www.isa.org/standards-and-publications/isa-standards/isa-iec-62443-series-of-standards) ; IEC — [fiche IEC 62443-3-2:2020](https://webstore.iec.ch/en/publication/30727).
- Guides publics : [synthèse sur zones, conduits, ZCR et SL-T](https://nhimg.org/iec-62443-guide) ; [niveaux de sécurité et cycle de vie IACS](https://iec62443.au/security-levels.html).
