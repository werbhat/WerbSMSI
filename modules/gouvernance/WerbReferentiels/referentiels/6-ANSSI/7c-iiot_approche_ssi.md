<!-- WerbReferentiels – Développé par @WerbHat -->
# Internet industriel des objets (IIoT) — l'approche de l'ANSSI

Synthèse du guide *Approche SSI pour l'Internet des objets industriels* (ANSSI-PG-109, version 1.0, 30 mai 2025, 34 pages). Il traite de ce qui change pour la sécurité d'une usine quand on y ajoute des **capteurs connectés** dont les données partent vers des systèmes de traitement, et que ces systèmes **renvoient des consignes** au procédé.

:::debutant En termes simples

Avant, l'usine était un monde fermé : les capteurs parlaient à des automates, qui commandaient des machines. Avec l'IIoT, des capteurs supplémentaires envoient leurs mesures **à l'extérieur** (parfois dans le nuage) pour analyse, et l'analyse peut **renvoyer un ordre** : une « consigne intelligente ». Ce retour est le point le plus sensible : si quelqu'un peut falsifier la consigne, il pilote la machine.

:::

## Sommaire

1. Ce qu'est l'IIoT
2. L'impact sur l'architecture de l'usine
3. Les risques nouveaux
4. Assurer la confiance dans la donnée et la consigne
5. L'architecture sécurisée proposée
6. Les liens avec les autres référentiels et WerbSMSI

## 1. Ce qu'est l'IIoT

L'IIoT désigne une infrastructure industrielle d'entités, de personnes, de systèmes et de sources d'informations interconnectés qui traitent des informations du monde physique et du monde virtuel et réagissent à ces informations (définition de la norme ISO 24591-1:2024 citée par le guide). Concrètement : **plus de captation** de données sur le terrain, valorisées par des traitements automatisés massifs.

Les usages dépassent le périmètre historique de l'usine : **maintenance prédictive**, traitements par apprentissage automatique sur de nouveaux jeux de données, intégration à des modèles de simulation ou de recherche, accès aux données par des personnes **extérieures à l'usine**, revente des données. S'y ajoute l'apparition de **systèmes commandés depuis des infrastructures distantes non industrielles**, via des **consignes intelligentes** : reconfiguration des lignes sur la base de commandes prévues, optimisation de la production d'énergie, déport des calculs avec seulement des modules d'entrée et de sortie dans l'usine.

Le guide note que les procédés industriels peuvent devenir **dépendants** de l'IIoT, y compris des systèmes « utilitaires » (par exemple le traitement des eaux usées d'une usine textile) souvent classés de faible criticité mais nécessaires au bon fonctionnement.

## 2. L'impact sur l'architecture de l'usine

Le guide part du **modèle de Purdue** comme représentation historique de l'usine (du terrain à l'entreprise) et de l'**importance de la boucle d'asservissement** : le capteur mesure, l'automate calcule un ordre, l'actionneur agit sur le procédé, et la boucle recommence.

L'IIoT ajoute une **branche « intelligente »** à cette boucle :

1. le capteur IIoT mesure une grandeur et envoie la donnée au **système de stockage** ;
2. le **système de traitement** calcule une consigne à partir de données IIoT, industrielles et externes ;
3. la **consigne intelligente** est envoyée à l'automate.

À côté, la **branche locale** continue de fonctionner : capteur, automate, ordre, actionneur. Le guide place ces nouveaux éléments dans le modèle de Purdue.

## 3. Les risques nouveaux

Le guide distingue quatre familles de scénarios de risque, puis en fait la synthèse :

| Famille | Exemple de préoccupation |
|---|---|
| **Disponibilité ou intégrité du système industriel** | Une donnée ou une consigne falsifiée perturbe le procédé |
| **Confidentialité des données de la chaîne de collecte** | Le savoir-faire de l'usine peut se déduire de ses données |
| **Disponibilité et intégrité des données de la chaîne de collecte** | Données manquantes ou altérées, décisions faussées |
| **Disponibilité et intégrité des fonctions de la chaîne de traitement** | Un service de traitement indisponible ou compromis |

> **Point d'attention.** Calculer une consigne **hors du système industriel** ne découle pas strictement de l'IIoT, mais il est tentant, pour réduire les coûts, de réutiliser la chaîne IIoT et le **serveur d'échange situé en zone démilitarisée** pour redescendre la consigne dans le procédé. Cela exposerait le procédé à un risque important si la consigne n'est ni **intègre** ni **authentifiée** : elle pourrait modifier le comportement du système industriel et conduire à un arrêt. **Les besoins de sécurité de l'interconnexion informatique vers industrielle (consigne) et industrielle vers informatique (IIoT) sont différents : ils doivent passer par des canaux distincts.**

Deux questions à traiter **avant** d'introduire une consigne intelligente :

- *Est-il acceptable, du point de vue de la **sûreté de fonctionnement**, de piloter le procédé avec cette consigne ?*
- *Comment mettre en place de manière sécurisée la **chaîne de communication** associée ?*

## 4. Assurer la confiance dans la donnée et la consigne

Il s'agit de vérifier l'**intégrité fonctionnelle** de la donnée : un attaquant qui contrôle la valeur d'une consigne pourrait modifier le comportement du système industriel (le guide donne l'exemple d'une centrifugeuse fragile dont un réglage « d'optimisation » accélérerait l'usure).

Les mesures proposées :

- **vérifier la vraisemblance** de la consigne **dans le système industriel lui-même** ; par exemple un **score de confiance** : très élevé, intégration en temps réel ; élevé, intégration et signalement pour vérification a posteriori ; médiocre, **validation humaine** avant intégration ;
- la capacité du système industriel à **rejeter une consigne** (manuellement ou automatiquement) et à **passer en mode local** (le *mode îlot* préconisé par l'IEC 62443) ;
- la **récupération de la consigne à l'initiative du système industriel**, qui garde la main sur l'échange avec le concentrateur de données.

> **Conclusion du guide.** Malgré ces mesures, le risque peut rester inacceptable, en particulier pour une consigne calculée dans le nuage (environnement non maîtrisé) ou par des algorithmes complexes (statistiques, intelligence artificielle). **Il n'est donc pas recommandé, a priori, d'utiliser la consigne intelligente pour piloter le procédé.**

## 5. L'architecture sécurisée proposée

Quand la communication entre l'IT et l'OT doit exister, le guide recommande une architecture à **deux passerelles** et une **infrastructure de transport de la donnée**.

| Élément | Rôle |
|---|---|
| **Passerelle OT vers IT** (de l'usine vers l'entreprise) | Garantir la **confidentialité** (seules les données destinées à l'IT sont envoyées), l'**intégrité** (la donnée côté IT correspond à sa source OT) et **limiter la latéralisation** d'un attaquant (en particulier l'établissement d'un lien avec un serveur de commande et de contrôle) ; l'architecture tient compte d'une possible compromission du système industriel hors passerelle |
| **Fonctionnement de cette passerelle** | Les données OT sont envoyées **à l'initiative du système industriel**, **uniquement** celles à communiquer ; **contrôle d'autorisation** sur liste ; **transformation de format** (avec protection d'intégrité par un mécanisme cryptographique) ; **fonction d'unidirectionnalité** placée au plus près de la frontière IT/OT |
| **Passerelle IT vers OT** (de l'entreprise vers l'usine) | Pour la consigne ; besoins de sécurité différents, traitée à part |
| **Infrastructure de transport** | Le canal d'acheminement de la donnée |

## 6. Les liens avec les autres référentiels et WerbSMSI

| Référentiel | Équivalent |
|---|---|
| ANSSI systèmes industriels | R116 à R121 (interconnexion avec le système d'information de gestion, flux unidirectionnels), R101 à R115 (cloisonnement) — [mesures techniques](5-mesures_techniques.md) |
| IEC 62443 | Zones et conduits (3-2), SR 5.1 et 5.2 (segmentation et frontières de zone), mode îlot (SR 5.2 RE 2) |
| ReCyF | Objectif 7 (architecture), objectif 3 (écosystème) |
| WerbSMSI | **WerbMap** (flux et interconnexions), **WerbIEC62443** (zones, conduits), **WerbEBIOS** (analyse de risques : le guide recommande d'y intégrer le système IIoT) |

*Source : ANSSI, **Approche SSI pour l'Internet des objets industriels**, ANSSI-PG-109, version 1.0, 30/05/2025. Synthèse et reformulation de l'auteur ; la licence n'a pas été relevée dans le texte consulté : aucun passage n'est repris tel quel.*
