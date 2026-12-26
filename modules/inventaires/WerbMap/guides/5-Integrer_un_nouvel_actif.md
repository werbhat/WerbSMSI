<!-- WerbMap – Développé par @WerbHat -->
# Intégrer un nouvel actif ou un projet

> **À retenir d'abord** : un actif s'intègre **avant** d'être branché. Pour des travaux neufs, les données se saisissent **dès la conception** : le système d'information, les actifs, les VLAN et les adresses sont réservés sur le papier, puis passent « en service » le jour de la mise en route. Un **schéma réseau**, même à l'état de brouillon, accompagne le projet dès le début.

---

:::debutant En termes simples

**Pilotage › Projets (nouveaux actifs)** guide la saisie, étape par étape :
1. **Projet** : nom, responsable, date de mise en service visée.
2. **Schéma réseau** : WerbMap signale s'il n'en existe pas encore (dans WerbCartoSI).
3. **Système d'information** : on cherche s'il existe ; sinon on le crée avec l'essentiel.
4. **Actifs** : on les ajoute un par un ; leur **type** les range dans la bonne table.
5. **VLAN** : WerbMap **propose** les réseaux nécessaires ; vous validez.
6. **Adressage** : vous saisissez le bloc d'adresse ; WerbMap crée les lignes du Plan IP.

Ensuite viennent les flux, la sécurisation, les sauvegardes, la recette et le suivi des risques, dans les autres modules.

:::

## 1. Pourquoi saisir dès la conception ?

- Les **VLAN** et les **adresses** se réservent avant l'achat du matériel : pas de conflit le jour de l'installation.
- Le **schéma réseau** se discute sur une base partagée, même incomplète, au lieu d'être dessiné après coup.
- Les autres modules (sécurisation, flux, sauvegardes, risques) voient arriver les actifs à l'avance.

Tant que le projet est en conception, ses actifs et ses VLAN sont au statut **Réservé**. La matrice VLAN les affiche en rouge (« réservé, non configuré sur les switchs »).

## 2. Les étapes de l'assistant

| # | Étape | Ce que fait WerbMap |
|---|---|---|
| 0 | Projet | Nom, responsable, date de mise en service visée, commentaire |
| 1 | Schéma réseau | Affiche les schémas WerbCartoSI liés au SI ou aux actifs du projet ; **signale** l'absence de schéma, sans bloquer |
| 2 | Système d'information | Recherche dans la Liste des SI ; création avec nom, fonction, périmètre et D / I / C (un nom déjà pris est refusé) |
| 3 | Actifs | Le type choisit la table : actifs réseau, machines physiques, machines virtuelles, coffrets. Statut « Réservé ». Un actif déjà inventorié peut aussi être rattaché au projet |
| 4 | VLAN | Propose un réseau par **famille d'actifs** ; rien n'est réservé sans validation |
| 5 | Adressage et Plan IP | Bloc d'adresse et masque de chaque réseau (Table IP VLAN), puis une ligne de Plan IP par actif, avec une adresse libre proposée |
| 6 à 10 | Suite de la démarche | Flux, sécurisation, sauvegardes et documentation, recette et schéma, risques et suivi : chaque étape se coche quand elle est faite |

**✅ Mettre le projet en service** fait passer, en une fois, les actifs, les adresses et les VLAN du projet au statut **En service**. Les étapes non terminées sont rappelées avant la confirmation.

## 3. Comment les VLAN sont proposés

Chaque type d'actif appartient à une **famille réseau** :

| Famille | Exemples | VLAN proposé |
|---|---|---|
| Process | automate, IHM, variateur, SCADA, PC industriel | ligne **rouge** de la matrice (réseaux process) |
| Administration | switch, pare-feu, routeur, onduleur | ligne dont le périmètre cite « admin » |
| Métier | serveur, poste, imprimante, téléphone | ligne **orange** si le SI a un D, I ou C de 3 ou plus, sinon **jaune** |
| Sûreté | caméra, enregistreur vidéo, contrôle d'accès | ligne **verte** |
| Réseau isolé | équipement sans échange hors de son SI | réseau isolé (ID VLAN 1), hors des plages |
| Sans adresse IP | panneau de brassage, coffret | aucun |

Règles :
- un VLAN du SI de la **même famille** est **réutilisé** avant d'en créer un ;
- sinon, c'est le **premier VLAN libre** d'une ligne de la bonne couleur, de préférence une ligne où le SI a déjà des VLAN ;
- un serveur, un hyperviseur ou un stockage a aussi une **interface d'administration** : elle compte dans la famille Administration et reçoit sa propre ligne de Plan IP (décochable) ;
- le **masque** proposé laisse de la marge (le double du nombre d'actifs) ;
- le nom proposé suit la convention `RSX_<famille>_<SI>` ; le nom de VLAN (`VL<n>_…`) en est déduit.

:::plus Régler les familles
**Administration › Référentiels › Familles d'actifs** (administrateurs) : changez la famille d'un type, ou cochez « Admin » s'il a une interface d'administration séparée. Un type sans famille est **à classer** : l'étape Actifs le signale.
:::

## 4. La procédure du SMSI

L'assistant suit la procédure **PRO-INT-001 « Intégration d'un nouvel actif ou d'un projet »**. Elle se crée dans **WerbGouvernance** (Procédures › + Depuis un modèle), avec ses responsables et ses preuves, puis s'enregistre dans WerbCyberDoc. WerbMap l'affiche dans **Procédures SMSI › Procédures du groupe**.

> **Une proposition, pas une décision** : les VLAN proposés sont un point de départ. La segmentation se valide avec l'architecte réseau, au regard des zones et des conduits du site (IEC 62443).
