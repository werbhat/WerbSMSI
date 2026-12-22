<!-- WerbCyberDoc – Développé par @WerbHat -->
# Premiers pas : un seul registre pour les documents du SMSI

## À quoi sert ce module ?
WerbCyberDoc tient le **registre de tous les documents du SMSI** : la politique et la PSSI, les politiques thématiques et les normes, les procédures, les documents techniques. Pour chacun : un **identifiant unique**, sa **version**, son **statut**, qui l'a **approuvé** et quand, sa **prochaine revue**, et les **sites** auxquels il s'applique.

Tout document se crée ici, **même s'il ne concerne qu'un seul site**. Les sites n'ont rien à recopier : chaque enregistrement publie le registre, et chaque module de site n'en voit que les documents qui le concernent.

:::debutant En termes simples
1. Un document = une ligne du registre, avec un numéro qui ne change jamais (par exemple `DOC-3-0007`).
2. Le fichier lui-même reste où il est (dans l'espace WerbSMSI, sur un partage réseau, sur l'intranet ou même sur papier) : le registre garde le **lien**.
3. Quand le document est prêt, on l'**approuve** : la date est notée et la prochaine revue est calculée.
4. On **enregistre** : les sites voient aussitôt le document.
:::

## Ce que le module ne fait pas
- Il ne reprend pas ce qu'un autre module gère déjà : les **schémas** restent dans WerbCartoSI, la **documentation constructeur** dans WerbDocTech.
- Les **contenus opérationnels** saisis dans les modules restent où ils sont : fiches réflexes et fiches de dépannage (WerbExploitation), procédures de reprise (WerbPCR).
- Il ne **rédige** pas : les aides à la rédaction (générateur de PSSI, catalogue des politiques thématiques) restent dans WerbGouvernance.
- Il ne copie, ne déplace et n'envoie **aucun fichier**.

## Démarrer
1. Saisissez votre nom (il apparaît dans le journal et l'historique des documents).
2. **Nouvelle base**, **Ouvrir**, ou **Base d'exemple** pour essayer (pyramide fictive).
3. Menu **Administration › Intégration WerbSMSI** : ouvrez l'espace du groupe et **rattachez la base au groupe**. Les sites du groupe apparaissent alors en onglets dans chaque niveau.
4. Menu **Reprise › Reprise des documents existants** : reprenez d'un coup ce que les modules publient déjà (voir le guide [Reprendre les documents existants](3-Reprendre_les_documents_existants.md)).
5. Complétez la pyramide niveau par niveau (voir le guide [Organiser la pyramide documentaire](2-Organiser_la_pyramide.md)), puis **enregistrez**.

## Où ranger la base ?
C'est une base du **groupe**, une seule pour tout le groupe : rangez-la dans `groupe/gouvernance/` de l'espace WerbSMSI. Les fichiers des documents se rangent à part : ceux du groupe dans `groupe/gouvernance/` (ou un sous-dossier), ceux d'un site dans le dossier du site.

:::plus Publication à l'enregistrement
À chaque enregistrement, si l'espace est ouvert et la base rattachée au groupe, le module publie `groupe:documents` : un élément par document **non brouillon** (identifiant, niveau, type, nom, libellé, version, statut, porteur, sites concernés, rangé dans, emplacement et lien, dates, propriétaire, document parent). Le commentaire, l'historique, le nom de l'approbateur et l'empreinte du fichier **ne sont jamais publiés**. Les brouillons restent dans la base. La publication automatique se désactive dans *Intégration WerbSMSI* ; le bouton **📤 Publier maintenant** reste disponible.
:::

:::expert Identifiant unique
L'identifiant suit la forme `DOC-<niveau>-<nnnn>`. Il est attribué à la création, ne change jamais (même si le document change de type ou de version) et **n'est jamais réattribué**, même après la suppression d'un brouillon. C'est lui que les autres modules citent pour référencer un document.
:::
