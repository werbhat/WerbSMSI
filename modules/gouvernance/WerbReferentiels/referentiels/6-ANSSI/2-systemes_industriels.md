<!-- WerbReferentiels – Développé par @WerbHat -->
# Classification ANSSI en quatre classes — systèmes industriels, version 2.0

Synthèse du guide *La cybersécurité des systèmes industriels — Méthode de classification* (ANSSI-PA-107, version 2.0, 10 mars 2025, 54 pages), publié sous Licence ouverte / Open Licence (Étalab, version 2). Cette page donne les repères ; la classification d'une installation se conduit avec le guide officiel et ses échelles complètes. Le guide des **mesures détaillées** qui en découle est présenté dans les pages suivantes de ce référentiel.

> **Ce qui a changé par rapport à 2014.** La première version de la méthode comptait **trois** classes et croisait la gravité et la vraisemblance. La version 2.0 compte **quatre** classes, déterminées par la **gravité maximale** des événements redoutés ; la vraisemblance est prise en compte ensuite, par les scénarios de l'analyse de risque (méthode EBIOS Risk Manager). Si vous avez un dossier de 2014, il faut le réviser.

:::debutant En termes simples

On ne demande pas la même protection à un petit poste de pompage et à un site chimique à haut risque. L'ANSSI propose de **ranger chaque système industriel dans une classe de 1 à 4** selon le **pire accident plausible** qu'une attaque pourrait provoquer. Plus la classe est haute, plus la liste des mesures à appliquer est longue.

:::

## Sommaire

1. À quoi sert la classification
2. Les quatre classes
3. Les quatre échelles de gravité
4. La méthode en trois activités
5. Surclassement et dépendances fonctionnelles
6. Le lien avec EBIOS Risk Manager
7. Le lien avec l'IEC 62443
8. Un exemple pas à pas
9. Pièges fréquents

## 1. À quoi sert la classification

La classe donne un **socle de mesures proportionné** : les recommandations du guide de mesures détaillées sont chacune repérées C1, C2, C3 ou C4, et un système de classe 3 applique celles de C1, C2 et C3. La classification répond à une question simple : *quelle exigence appliquer, sans sous-protéger ni sur-protéger ?*

Elle repose sur **deux critères de sécurité seulement** : la **disponibilité** et l'**intégrité**, qui sont liés à la sûreté de fonctionnement. La confidentialité, la traçabilité ou l'imputabilité peuvent être ajoutées selon le secteur, mais le guide ne les traite pas.

## 2. Les quatre classes

| Classe | Impact d'une attaque | Ce que cela implique |
|---|---|---|
| **1** | **Faible** | Mesures de base, sous la responsabilité de l'entité |
| **2** | **Modéré** | Pas de contrôle étatique, mais l'entité doit pouvoir **apporter la preuve** de la mise en place des mesures en cas de contrôle ou d'incident |
| **3** | **Fort** | Mesures détaillées **renforcées** ; il est **recommandé** de faire vérifier la conformité par un organisme qualifié |
| **4** | **Catastrophique** | Mesures **les plus fortes** ; vérification de conformité par un organisme qualifié recommandée |

Chaque classe **renforce les mesures de la ou des classes inférieures**, sauf exceptions. Toute modification fonctionnelle ou technique d'un système industriel (hors mesures de sécurité elles-mêmes) impose de **réexaminer** la classe.

:::plus Une même installation, plusieurs classes

Le périmètre doit être choisi avec soin. Un site à risque très élevé (par exemple un établissement de type Seveso seuil haut) sera globalement de classe 3, voire 4. Mais en affinant, il apparaîtra sans doute que **seuls les systèmes de protection des biens et des personnes** sont de classe 3, et que certains systèmes de production restent de classe 2. Une mauvaise définition du périmètre peut conduire à imposer des mesures de classe 3 à des systèmes de classe 2 : un coût inutile.

Si l'on découpe une infrastructure en plusieurs systèmes industriels, une **analyse de risque globale** doit vérifier que toutes les menaces sont couvertes, y compris celles qui viennent de l'ensemble.

:::

## 3. Les quatre échelles de gravité

La classe se déduit de l'événement redouté **le plus grave**, sur quatre échelles à quatre niveaux. Un nombre pair de niveaux oblige à se prononcer et évite la « zone refuge » du milieu.

| Gravité | Qualificatif | Humaine | Environnementale | Macroéconomique (service rendu) |
|---|---|---|---|---|
| 1 | Mineur | Accident déclaré avec arrêt ou traitement médical | Dépassement d'une norme de rejet à déclarer, sans conséquence | Impacts lourds sur 10 000 personnes, perturbation de l'économie locale |
| 2 | Modéré | Invalidité permanente | Pollution modérée limitée au site | Impacts lourds sur 100 000 personnes, économie régionale |
| 3 | Majeur | Un décès | Pollution significative ou externe au site, évacuation | Impacts lourds sur 1 000 000 de personnes, économie nationale, perte temporaire d'une infrastructure critique |
| 4 | Catastrophique | Plusieurs décès | Pollution majeure aux conséquences durables hors site | Impacts lourds sur 10 000 000 de personnes, perte définitive d'une infrastructure critique |

La **quatrième échelle**, économique pour le propriétaire de l'installation, est **laissée à l'appréciation de l'exploitant** (valeurs en euros, en pourcentage du chiffre d'affaires…) : perte de matériel, manque à gagner, sanctions.

La formule du guide : **classe = maximum, sur toutes les échelles et tous les événements redoutés, du niveau d'impact.**

> **Attention.** Adapter les échelles à un secteur ne doit pas les **dégrader** : cela sous-estimerait la classe et donc les mesures. Si une analyse de sûreté de fonctionnement (AMDEC) existe, on reprend ses échelles.

:::debutant Les cyberattaques ont des « modes communs »

Une panne physique frappe un équipement. Une cyberattaque peut frapper **tous les équipements qui partagent la même vulnérabilité en même temps**. Deux automates **redondants matériellement** doivent donc être considérés comme **attaqués ensemble** ; seule une redondance **fonctionnelle** (deux technologies différentes) les sépare. Cela fait monter la classe des **petites installations largement réparties** : l'impact d'une attaque simultanée sur cent postes n'est pas celui d'un seul.

:::

## 4. La méthode en trois activités

La méthode est **autonome** mais harmonisée avec EBIOS RM : elle s'insère dans l'**atelier 1** (cadrage et socle de sécurité).

| Activité | Objectif | Résultat |
|---|---|---|
| **1. Définir le cadre de l'étude** | Objectifs, hypothèses, périmètres métier et technique | Cadre de l'étude |
| **2. Établir des zones** au sein du périmètre | Découper le système en sous-ensembles cohérents | Liste des zones |
| **3. Identifier les événements redoutés et en déduire la classe** | Pour chaque zone, trouver l'événement le plus grave et lire la classe sur les échelles | Classe par zone |

La méthode s'applique **en deux temps** : d'abord à l'ensemble de l'infrastructure ou du site (pour connaître la classe la plus élevée à laquelle il faudra répondre), puis, une fois l'architecture fonctionnelle établie, à des sous-ensembles plus petits, que la littérature appelle **zones** (en particulier dans l'IEC 62443).

Pour chaque événement redouté d'une zone, on se demande notamment : *cet événement peut-il être facilité par un équipement informatique ou d'informatique industrielle, tel qu'un automate ?* La gravité maximale **est** la classe de la zone. Le regroupement de zones prend la classe **la plus élevée** des zones regroupées.

## 5. Surclassement et dépendances fonctionnelles

### Surclassement

Selon la définition du périmètre, il est possible de **surclasser** une zone :

- **installations réparties** : l'impact pour un site peut être faible, mais l'attaque simultanée d'un ensemble de sites peut avoir un impact significatif ; on **surclasse chaque site** pour tenir compte de l'impact maximal à l'échelle de l'ensemble ;
- **zones non cloisonnables** : si deux zones de classes différentes ne peuvent pas être cloisonnées au niveau recommandé (par exemple un automate de sécurité fonctionnelle et un automate standard qui ne peuvent pas être séparés), on surclasse vers la classe la plus élevée.

### Dépendances fonctionnelles

Une dépendance fonctionnelle apparaît dès qu'une **communication** doit s'établir entre deux zones parce qu'une fonction dépend d'une donnée de l'autre :

- entre deux zones **de même classe**, le risque induit est considéré **acceptable** ;
- sinon, l'**interconnexion doit être sécurisée** selon le guide de mesures détaillées (flux unidirectionnels, filtrage…).

Le guide note que la partie 3-2 de l'IEC 62443 pose un principe équivalent : un équipement interconnecté **hérite du niveau de sécurité le plus élevé** des biens connectés, et un conduit entre zones **hérite du niveau le plus élevé** des zones reliées.

## 6. Le lien avec EBIOS Risk Manager

Une fois les classes déterminées :

- l'ensemble des **mesures applicables** de la classe (guide de mesures détaillées) est **versé au socle de sécurité** de l'atelier 1 d'EBIOS RM ;
- aux ateliers 3 et 4, on peut conduire une **analyse allégée** : les modes opératoires usuels sont partiellement couverts par le socle, et l'on se concentre sur les scénarios qui exploitent les **particularités** du système industriel étudié.

Dans WerbSMSI, cela se traduit ainsi : le module **WerbEBIOS** porte l'analyse de risques, **WerbMap** décrit les zones et les flux, et **WerbIEC62443** suit les exigences de la série 62443.

## 7. Le lien avec l'IEC 62443

| Notion ANSSI (v2.0) | Notion IEC 62443 | Remarque |
|---|---|---|
| Classe de cybersécurité d'une zone | Niveau de sécurité cible (SL-T) d'une zone | **L'ANSSI ne définit pas de correspondance classe ↔ SL** ; chacun se justifie à partir de l'analyse de risques |
| Zone | Zone | Même notion ; le guide la rattache explicitement à l'IEC 62443 |
| Dépendance fonctionnelle | Conduit | Principe d'héritage du niveau le plus élevé, en commun |
| Recommandation de mesure | Exigences système (3-3), de composant (4-2), de programme (2-1, 2-4), de développement (4-1) | **L'annexe A du guide de mesures détaillées** donne, recommandation par recommandation, les exigences IEC 62443 couvertes (voir la page de correspondance) |

La classe est donc un **choix de socle de mesures** ; le niveau de sécurité est une **cible de protection** par exigence fondamentale. Les deux se complètent : la classe dit *quelles mesures commencer*, l'IEC 62443 dit *quelle robustesse* viser pour chaque famille de mesures.

## 8. Un exemple pas à pas

Reprenons l'exemple fictif d'une **ligne de conditionnement** (voir le guide IEC 62443).

1. **Cadre** : étudier la ligne L2 de l'usine ; objectif : fixer le socle de mesures.
2. **Zones** : supervision et ingénierie ; contrôle-commande ; sécurité fonctionnelle (automate de sécurité de la palettisation) ; accès distants.
3. **Événements redoutés** : blessure grave d'un opérateur si la fonction d'arrêt est neutralisée (impact humain : **un décès possible → gravité 3**) ; arrêt de la ligne plusieurs jours (impact économique selon l'échelle de l'exploitant) ; perte de l'historique (faible).
4. **Classes** : zone de sécurité fonctionnelle = **3** ; contrôle-commande = **2** ; supervision = **2** ; historique = **1**.
5. **Surclassement** : si l'automate de sécurité ne peut pas être cloisonné du contrôle de base, les deux passent en **classe 3**.
6. **Dépendances** : la supervision (classe 2) lit des données du contrôle (classe 2) : même classe, risque acceptable ; l'historique de classe 1 reçoit des données de classe 2 : interconnexion à sécuriser (flux unidirectionnel).
7. **Socle** : on verse les recommandations C1 à C3 aux zones concernées dans l'atelier 1 d'EBIOS RM.

*Exemple pédagogique, pas un cas réel.*

## 9. Pièges fréquents

| Piège | Conséquence | Remède |
|---|---|---|
| Classer « le site » en un bloc | Mesures de classe élevée partout, coût inutile | Découper en zones, classer chaque zone |
| Oublier les modes communs | Classe sous-estimée pour des sites répartis | Examiner le surclassement |
| Utiliser l'échelle de 2014 | Résultats inexacts | Utiliser les quatre échelles de la version 2.0 |
| Dégrader les échelles de gravité | Mesures insuffisantes | Adapter sans diminuer les niveaux |
| Ne pas réviser la classe après une modification | Socle périmé | Revoir la classe à chaque évolution fonctionnelle ou technique |
| Confondre classe et SL | Mauvaise cible | Justifier le SL-T zone par zone |

## Pour aller plus loin

- [Les faiblesses courantes d'une installation industrielle](3-faiblesses_installations_industrielles.md)
- [Les mesures organisationnelles](4-mesures_organisationnelles.md) et [les mesures techniques](5-mesures_techniques.md)
- [La liste de contrôle par classe](6-checklist_par_classe.md)
- [La correspondance avec l'IEC 62443](7-correspondance_ANSSI_IEC62443.md)
- La [carte ANSSI](0-carte.md) et le [tableau de correspondances](../correspondances.md).

*Source : ANSSI, **La cybersécurité des systèmes industriels — Méthode de classification**, ANSSI-PA-107, version 2.0, 10/03/2025 (Licence ouverte v2). Synthèse et reformulation de l'auteur ; se reporter au guide officiel pour les échelles complètes et l'étude de cas.*
