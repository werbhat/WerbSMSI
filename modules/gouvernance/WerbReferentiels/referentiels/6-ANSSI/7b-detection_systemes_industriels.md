<!-- WerbReferentiels – Développé par @WerbHat -->
# Détection des attaques en milieu industriel — doctrine de l'ANSSI

Synthèse du guide *Doctrine de détection pour les systèmes industriels* (ANSSI-PA-084, version 1.0, 3 décembre 2020, 36 pages). Le guide répond à une question précise : **où et comment surveiller un système industriel** pour repérer une attaque. Il complète les mesures de supervision du [guide de mesures détaillées](5-mesures_techniques.md) et le guide de [journalisation](9-journalisation.md). Le texte est cité par les guides plus récents de l'ANSSI (mesures détaillées, classification, journalisation).

:::debutant En termes simples

La supervision d'un atelier (le SCADA) sert à **piloter le procédé** et à voir qu'il fonctionne : elle n'est ni prévue ni adaptée pour **repérer une attaque**. La détection de sécurité est une couche en plus. Comme un procédé industriel est **répétitif et prévisible**, la meilleure idée est de **décrire ce qui est normal** et de lever l'alerte dès que le comportement s'en écarte : c'est la **détection d'anomalies**.

:::

## Sommaire

1. Les particularités des systèmes industriels
2. Définir ce que l'on surveille : les périmètres
3. Capter : les trois sources de données
4. Analyser : trois méthodes
5. Où placer les points de détection
6. Les liens avec les autres référentiels et WerbSMSI

## 1. Les particularités des systèmes industriels

Le guide en retient plusieurs, avec leur conséquence sur la détection :

| Particularité | Conséquence pour la détection |
|---|---|
| **Convergence croissante avec le système d'information de l'entreprise** (technologies, interconnexions, télémaintenance) | Un système de détection cohérent combine des fonctions **propres à l'industrie** (détection au niveau des automates) et des fonctions **communes** avec l'informatique de gestion ; la détection réseau **aux interfaces** avec l'entreprise et Internet est essentielle, car c'est de là que viennent la plupart des attaques |
| **Fonctionnement déterministe et parfois cyclique** (mêmes cycles, plages de valeurs maîtrisées, évolutions peu fréquentes) | Utiliser **d'abord la détection d'anomalies**, complétée par la détection par signatures (qui prévaut en informatique de gestion) |
| **Étendue géographique, multiplicité de sous-systèmes, équipements dans l'espace public** | Tenir compte des **opportunités d'accès non prévues** (sans-fil, interconnexions peu sûres, accès à des composants) et placer des dispositifs de détection **au cœur** des systèmes industriels, en plus du périmètre |
| **Durée de vie jusqu'à quarante ans** et évolution complexe des équipements | Certaines mesures (mises à jour) sont difficiles à appliquer à temps : la **supervision est alors un complément indispensable** ; préférer des **taps réseau passifs** pour ne pas nuire à la disponibilité |
| **Périmètres difficiles à définir** (complexité, hétérogénéité, parfois caractère mobile) | Un **travail préliminaire** d'identification à la bonne granularité conditionne la pertinence des mesures |
| **Objectifs prioritaires : intégrité, puis disponibilité** | La confidentialité vient après et n'a pas le même traitement qu'en informatique de gestion |

> Dans certains cas, **augmenter le niveau de sécurité réduit le nombre de dispositifs de détection à déployer** : un VPN IPsec correctement configuré sur une liaison inter-sites peu maîtrisée peut rendre la détection sur cette liaison moins prioritaire.

## 2. Définir ce que l'on surveille : les périmètres

Le guide propose de **découper** le système en sous-ensembles avant de choisir où détecter :

1. un **premier découpage** ;
2. un **raffinement** pour la détection : par **zone** (au sens de la sécurité), par **segmentation topographique**, par **regroupement par composant**.

Il applique la démarche au cas d'un **tunnel routier**. L'esprit : plus le périmètre est précis, plus la détection est pertinente.

## 3. Capter : les trois sources de données

| Source | Ce qu'on en tire | Précautions |
|---|---|---|
| **Flux réseau** | Duplication des flux (de préférence avec un **tap**, pas un port miroir, jugé moins fiable pour l'intégrité et la disponibilité), **normalisation** (reconnaissance et décodage des protocoles), **extraction de fichiers** (programmes, micrologiciels, configurations), **journalisation des métadonnées** | Même quand les flux sont chiffrés ou propriétaires, les **métadonnées** (adresses, ports, volumes, certificats) restent utiles ; les protocoles industriels reposent sur les mêmes couches IP, TCP et UDP, les spécificités étant dans les couches applicatives (Modbus, OPC UA…) |
| **Événements générés nativement** | Journaux des postes, serveurs, équipements industriels et d'infrastructure ; collecte (par exemple Syslog sous Linux, WinRM sous Windows), normalisation (horodatages), stockage | Les journaux d'un système industriel couvrent à la fois le fonctionnement général (arrêts, démarrages, erreurs) et le **procédé** lui-même |
| **Traces et indicateurs d'agents dédiés** | Agents déployés sur des postes, serveurs ou équipements | À n'utiliser que lorsque les **contraintes de sécurité et de production** l'autorisent |

Les trois familles sont **complémentaires** : quand les flux sont chiffrés ou les protocoles propriétaires, les deux dernières comblent les limites de l'approche réseau.

## 4. Analyser : trois méthodes

| Méthode | Principe | Quand |
|---|---|---|
| **Identification d'anomalies** | Connaître ce qui est **normal et autorisé** (valeurs, séquences, plages de maintenance, listes blanches d'équipements) et signaler l'écart | **En premier** sur les systèmes industriels |
| **Signatures simples** | Reconnaître un élément connu : adresse d'un serveur de commande et de contrôle, empreinte d'un maliciel | En complément |
| **Signatures complexes** | Reconnaître une séquence ou un décodeur de protocole caractéristique d'un mode opératoire | En complément |

Exemples de règles donnés par le guide, par flux réseau : valeurs de commande **hors des plages habituelles** ; actions d'administration **hors d'une plage de maintenance planifiée** ; **mise à jour non conforme** d'un programme d'automate ou d'un micrologiciel ; canal de commande et de contrôle entre un automate et le SCADA révélé par des **caractéristiques temporelles anormales** ; anomalies dans le **séquencement** des commandes entre un automate et des actionneurs.

## 5. Où placer les points de détection

Le guide classe les points de détection de l'extérieur vers l'intérieur :

| Point de détection | Idée | Méthode à privilégier |
|---|---|---|
| **Interconnexions « de profil d'activité » avec le système d'information de l'entreprise** | Frontière entre l'atelier et la bureautique ou Internet | Détection réseau sur les flux d'interconnexion |
| **Interconnexions « de profil d'activité » des systèmes industriels** | Échanges entre automates, supervision, actionneurs, dont le fonctionnement est régulier | **Anomalies** en premier, puis signatures simples, puis signatures complexes |
| **Opportunités d'accès** | Possibilités d'accès **hors des interfaces normales** : ports Ethernet exposés, détournement d'un lien d'équipement ou d'un lien sans fil, ports USB, cartes SD | Analyse de **journaux** judicieusement choisis des équipements accessibles, puis des flux de la zone ; **listes blanches** de nouveaux équipements ; méthodes statistiques |
| **Postes et serveurs** | Systèmes d'exploitation, applications | Voir le guide officiel (section 5.5) |
| **Équipements d'infrastructure** (commutateurs, routeurs, pare-feu, passerelles VPN) | Cible d'attaques visant à espionner ou modifier les flux à la volée | **Journaux d'événements** en premier ; agents dédiés en second lorsque c'est possible ; signatures simples, signatures complexes, anomalies |
| **Équipements industriels** (automates et capteurs) | Cœur du système | Voir le guide officiel (section 5.6) |

Exemples d'opportunités d'accès citées par le guide : propagation d'un maliciel par **support amovible**, **mise à jour du programme d'un automate** par substitution de la carte SD ou par USB à des fins de sabotage, compromission d'une zone annexe (par exemple le système vidéo) comme **rebond** vers des ressources critiques.

## 6. Les liens avec les autres référentiels et WerbSMSI

| Référentiel | Équivalent |
|---|---|
| ANSSI systèmes industriels | R203 à R214 (supervision), liste minimale des événements à journaliser ([mesures techniques](5-mesures_techniques.md)) |
| ANSSI journalisation | Les sources de journaux et leur collecte : [guide de journalisation](9-journalisation.md) |
| IEC 62443-3-3 | SR 6.2 (surveillance continue), SR 2.8 (événements auditables), SR 3.4 (détection des modifications du logiciel) |
| ReCyF | Objectif 20 (supervision), objectif 12 (incidents) |
| WerbSMSI | **WerbExploitation** (journaux, supervision), **WerbMap** (flux et interconnexions à surveiller), **WerbIEC62443** |

*Source : ANSSI, **Doctrine de détection pour les systèmes industriels**, ANSSI-PA-084, version 1.0, 03/12/2020. Synthèse et reformulation de l'auteur ; la licence n'est pas relevée dans le texte consulté : cette page ne reprend aucun passage tel quel. Se reporter au guide officiel pour les tableaux de règles de détection et l'étude de cas du tunnel.*
