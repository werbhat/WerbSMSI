<!-- WerbCyberDoc – Développé par @WerbHat -->
# Recevoir les fiches de WerbDocTech

## De quoi s'agit-il ?
WerbDocTech fait rédiger par une IA des **fiches techniques** courtes : sauvegarde de la configuration, mise à jour du firmware, durcissement, fiche produit, dépannage. L'IA travaille **uniquement à partir de la documentation officielle** des constructeurs. Chaque fiche est contrôlée, relue et **validée techniquement par un éditeur du groupe**, puis envoyée ici. WerbCyberDoc reste **le seul** à tenir le registre : c'est vous qui décidez si la fiche devient un document du SMSI.

:::debutant En termes simples
1. Menu **📝 Fiches Markdown › Propositions reçues** : le compteur indique les fiches en attente.
2. **👁 Lire** la fiche.
3. **✅ Accepter** : un document de niveau 4 est créé en **brouillon**. Relisez-le, complétez-le si besoin, puis mettez-le en revue et approuvez-le comme les autres.
4. Ou **✖ Refuser**, avec un motif : la fiche revient en correction dans WerbDocTech.
:::

## Ce que fait « Accepter »
- Le document est créé au **niveau 4 · Documents techniques**, pour le groupe et tous les sites. Son type est celui de la fiche (*Mode opératoire*, *Standard de durcissement* ou *Configuration*), son statut est **brouillon** et son origine est « WerbDocTech · fiche générée ». Son commentaire indique qui a fait la validation technique, et quand, ainsi que les sources.
- Le texte est rangé dans `groupe/documents/4-documents-techniques/DOC-4-<nnnn>.md`. L'en-tête de provenance est retiré, la section « Sources » est gardée. Le fichier proposé est retiré de `groupe/documents/_a_valider/`.
- Si la fiche reprend une fiche déjà acceptée (même produit, version plus récente), elle devient une **nouvelle version** du même document. Celui-ci repasse en revue et son texte est remplacé.
- L'acceptation est refusée si le fichier a changé depuis sa validation technique (empreinte différente). Refusez-la alors avec un motif, pour qu'elle soit validée de nouveau.

## Ce que fait « Refuser »
La fiche reste dans `_a_valider/`. Le motif est publié (`groupe:propositionsDocsRetours`) et WerbDocTech remet la fiche **en correction**. Si elle est corrigée et envoyée de nouveau, elle réapparaît ici en attente.

:::plus Le dossier _a_valider/
`groupe/documents/_a_valider/` n'est pas un dossier de niveau : il ne fait pas partie du registre et n'apparaît pas quand vous choisissez le fichier d'un document. C'est le seul endroit de l'espace où un module peut supprimer un fichier (socle 1.24.0) : une fiche `.md` proposée.
:::
