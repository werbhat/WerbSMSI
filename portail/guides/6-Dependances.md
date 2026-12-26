<!-- WerbSMSI – Développé par @WerbHat : guide de la page Dépendances -->
# Les dépendances d'un site

Une liste d'actifs ne dit pas ce qui se passe quand l'un d'eux tombe. La page **📊 Pilotage et audit › Dépendances** relie les processus, les systèmes d'information, les actifs, les hyperviseurs et les baies d'un site, et répond à deux questions : **que touche une panne ?** et **de quoi cet élément a-t-il besoin ?**

:::debutant En termes simples

Il n'y a rien à saisir : les liens viennent de ce que les modules ont **publié**. Choisissez un élément ; en **rouge**, ce qu'une panne toucherait ; en **bleu**, ce dont il a besoin.

:::

## 1. Lire le graphe

- **Partir de** : cliquez dans le champ pour voir la liste, ou tapez quelques lettres d'un TAG, d'un nom ou d'un type (« baie 42 », « supervision »). Les pastilles limitent la liste à une famille : systèmes, actifs, baies… Les éléments les plus critiques viennent d'abord. Seuls les voisins de l'élément choisi s'affichent. Une pastille **+2** signale deux voisins cachés : cliquez-la pour les déplier.
- **Deux dessins**, un seul à la fois : **Colonnes** (du processus à la baie, de gauche à droite) ou **Exploration libre** (déplacer, zoomer, double-cliquer pour déplier). L'élément choisi est gardé en changeant de dessin.
- **Filtres** par type et par criticité. **Afficher tout l'impact** ajoute les éléments touchés qui étaient cachés.
- **Criticité héritée** : un actif au service d'un SI de niveau 4 est de niveau 4, même si rien n'est saisi sur lui.
- **Pointillé** : redondance ou prestataire, sans effet de panne. Deux actifs redondants placés **dans la même baie** sont signalés : une seule panne les arrête tous les deux.

## 2. Voir les échanges : VLAN, flux et protocoles

Le bouton **🔀 Échanges** remplace la question « que touche une panne ? » par « **qui est raccordé, et qui parle à qui ?** ».

- **Partir d'un pare-feu** : ses VLAN, tous les systèmes raccordés à ces VLAN, les accès extérieurs du site et les flux autorisés qui passent par lui.
- **Partir d'un système** : ses VLAN, le pare-feu qu'il traverse, les systèmes avec qui il échange et ses partenaires extérieurs.
- **Protocole et port** sont écrits sur le lien (Modbus 502, S7 102, HTTPS 443…) et repris dans le tableau. Le filtre **Protocole** ne garde que celui choisi.
- **⚠ À vérifier** (orange) : flux entre deux zones sans pare-feu renseigné, ouvert à tous les ports ou à toute adresse.

> Ce sont les flux **déclarés dans WerbMap**, pas la configuration réelle du pare-feu. Deux systèmes sur le même VLAN peuvent se parler sans passer par lui, et les règles de refus ne sont pas dessinées.

Pour qu'un pare-feu montre ses VLAN : dans le **Plan IP** de WerbMap, donnez-lui l'adresse de passerelle de chaque VLAN (case **Actif passerelle**), enregistrez, puis publiez. Seul son TAG est publié, jamais l'adresse.

## 3. D'où viennent les liens

| Lien | Module qui le publie |
|---|---|
| SI → actifs (par les VLAN de leurs adresses) | WerbMap |
| Machine virtuelle → hyperviseur, actif → coffret ou baie, redondance | WerbMap |
| Processus → bien support → actifs | WerbEBIOS |
| VLAN d'un actif et d'un SI, équipement passerelle, flux, partenaires extérieurs, accès du site | WerbMap |
| Prestataire d'un SI ou d'un actif | WerbPresta |

Les **flux** ne comptent jamais dans l'impact d'une panne : échanger des données n'est pas dépendre. Les sauvegardes n'y sont pas.

## 4. Ce que le graphe ne dit pas

- **« Aucun élément connu n'en dépend » ne veut pas dire « sans importance »** : le lien n'est peut-être pas publié. Un contrôleur de domaine rattaché à aucun SI paraît sans impact, alors que tout le site s'en sert.
- Un graphe presque vide signale un inventaire non publié. Les dates de publication sont rappelées sous le graphe.
- Pour corriger un lien, corrigez-le **dans son module**, puis publiez : cette page ne modifie rien.

:::plus Une information sensible
Cette vue montre les points faibles d'un site. Elle suit vos droits, site par site, et rien n'est enregistré ni exporté. Évitez les captures d'écran dans un document largement diffusé.
:::
