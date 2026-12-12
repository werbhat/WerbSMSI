# Bibliothèques de politiques : lister, créer, corriger sans écrire de JSON

## À quoi ça sert ?
Les politiques de durcissement et les jeux de liaisons sont des **fichiers JSON**. L'**éditeur intégré** permet de les lire, de les corriger et d'en créer **avec des formulaires** (listes déroulantes, cases à cocher, champs contrôlés), sans toucher au JSON à la main et sans risquer une virgule oubliée.

## Où le trouver ?
**⚙ Paramètres → onglet *Bibliothèque de politiques***.
1. Choisissez le dossier (ou laissez vide pour la bibliothèque fournie) : la **liste** des fichiers apparaît, avec leur état (valide, erreurs, illisible…).
2. Sélectionnez un fichier, puis **Modifier…** ; ou **Nouveau…** (bibliothèque de politiques, ou jeu de liaisons) ; ou **Ouvrir…** pour un fichier ailleurs.

## L'éditeur
| Zone | Contenu |
|---|---|
| **En haut à gauche** | Nom, version et description du fichier |
| **Liste** | Les politiques (ou les liaisons) ; **en rouge** celles qui ont une erreur |
| **Ajouter / Dupliquer / Supprimer** | Un nouvel élément reçoit **automatiquement un identifiant libre** (`WIN-SYS-003`, `LNK-005`…) ; *Dupliquer* copie l'élément sélectionné |
| **À droite** | Le formulaire de l'élément sélectionné |
| **En bas** | L'état (« Aucune erreur : prêt à enregistrer » ou le nombre d'erreurs), **Enregistrer**, **Enregistrer sous…**, **Fermer** |

### Une politique, champ par champ
- **Identifiant** : `WIN-DOMAINE-NNN`, unique dans le fichier (ex. `WIN-USB-001`).
- **Sévérité** et **Impact OT** : listes déroulantes (l'impact OT est le risque pour la **production**).
- **Profils** : cases *safe / standard / strict*.
- **Type de cible** : *registry* (clé de registre) ou *service*. Les champs affichés **changent** selon le type : pour un service, plus de clé de registre ; pour le registre, plus de nom de service.
- **Version de Windows** (facultatif) : build minimal / maximal et type de système (poste, serveur). Voir le [guide 10](10-politiques-de-durcissement.md).
- **Références** : une par ligne (ex. `ANSSI-PA-108 R178 (C2)`). Un format inhabituel est signalé « à noter ».

### Une liaison, champ par champ
Identifiant, titre, **contrôle** (tcp, modbus, s7…), **port** (vide = port par défaut du protocole), **résultat attendu** (open, closed, filtered, unreachable), sévérité. Voir le [guide 07](07-valider-une-liaison.md).

## Les erreurs
L'éditeur applique **en direct les mêmes règles que le chargeur** : une valeur invalide est signalée **tout de suite**, sous l'élément concerné, et le bouton **Enregistrer reste grisé** tant qu'il reste une erreur. Exemples : identifiant mal formé ou en double, sévérité inconnue, clé de registre hors `HKLM\SOFTWARE` / `HKLM\SYSTEM`, build non numérique, port hors 1-65535. **Un fichier invalide n'est jamais écrit.**

## Enregistrer en sécurité
- **Rien n'est écrit tant que vous ne cliquez pas** sur *Enregistrer* (zéro trace : pas de brouillon automatique, pas de copie de secours, pas de liste de fichiers récents).
- **Préférez « Enregistrer sous… »** pour une bibliothèque de site : gardez la bibliothèque fournie intacte, et placez la vôtre dans son propre dossier (le chargeur lit **tous** les `.json` d'un dossier).
- **Bibliothèque signée ?** Si le dossier contient un `manifest.json`, modifier un fichier rend le manifeste **obsolète** et la **signature invalide** : l'éditeur vous **prévient** avant d'écraser. Il faudra ensuite **régénérer le manifeste et re-signer** (⚙ Paramètres → *Signature et confiance*, voir le [guide 09](09-signature-et-confiance.md)).
- Les noms `manifest.json` et `*.schema.json` sont **réservés** et refusés. Le fichier est écrit en **UTF-8 sans BOM**, avec une mise en forme **stable** (deux enregistrements successifs donnent le même fichier).

## Ce que l'éditeur ne fait pas (volontairement)
- Il ne permet **pas de saisir une commande** à exécuter : un fichier JSON est une **donnée**. Il décrit *quoi vérifier* (une clé de registre, une valeur attendue, un port) ; seul le **code** de WerbOTHarden sait *comment*, avec un nombre fini de types de cibles. C'est ce qui empêche un fichier modifié sur une clé USB de faire exécuter n'importe quoi.
- Il ne modifie **pas** les types de cible non encore gérés (`firewall`, `auditpol`, `secedit`) : ils sont **conservés tels quels**.

## En cas de problème
- *« JSON invalide : le fichier ne peut pas être ouvert »* : le fichier est cassé (virgule manquante…). Corrigez-le d'abord dans un éditeur de texte, ou reprenez une copie saine.
- *Un fichier de la liste ne peut pas s'éditer* : ce n'est ni une bibliothèque de politiques ni un jeu de liaisons.

## Pour aller plus loin
[10 Politiques de durcissement](10-politiques-de-durcissement.md) · [07 Valider une liaison](07-valider-une-liaison.md) · [09 Signature et confiance](09-signature-et-confiance.md)
