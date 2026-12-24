<!-- WerbCyberDoc – Développé par @WerbHat -->
# Rédiger une fiche Markdown

## Pourquoi une fiche Markdown ?
Une procédure technique, une méthode, une fiche de dépannage détaillée ou une demande de détails techniques se rédige **une seule fois**, dans WerbCyberDoc, et se cite ensuite **partout** par son identifiant : plusieurs sites peuvent appeler la même fiche. Le texte est rangé dans un fichier `.md` de l'espace WerbSMSI, **jamais dans les bases** des modules : elles restent légères.

:::debutant En termes simples
1. Créez le document dans la pyramide (➕ dans la sous-section voulue) : il est d'office une **fiche Markdown**.
2. **✏️ Rédiger la fiche** : à gauche le texte, à droite l'aperçu.
3. **💾 Enregistrer la fiche**, puis approuvez le document quand il est prêt.
4. Dans les fiches réflexes, de dépannage, de sauvegarde ou les procédures de reprise, le site rattache la fiche à la rubrique qu'elle complète.
:::

## Où trouver l'éditeur ?
Menu **📝 Fiches Markdown** :
- **Éditeur** : ouvrez une fiche existante, ou créez-en une (niveau, groupe ou site, type, libellé) ; elle s'ouvre aussitôt dans l'éditeur.
- **Catalogue des fiches** : toutes les fiches, avec filtres (niveau, statut, groupe ou site) ; **👁 Lire**, **✏️ Éditer**, **📄 PDF** sur chaque ligne. **🔎 Chercher aussi dans le texte** lit les fichiers de l'espace pour que la recherche porte aussi sur leur contenu (un extrait est affiché).

Depuis la fiche d'un document dont l'emplacement est « 📝 Fiche Markdown », **✏️ Rédiger la fiche** ouvre le même éditeur.

## Où est rangé le fichier ?
Dans `groupe/documents/`, un sous-dossier par niveau (`1-politique`, `2-politiques-thematiques`, `3-procedures`, `4-documents-techniques`), sous le nom de l'identifiant : `groupe/documents/3-procedures/DOC-3-0007.md`. Les dossiers sont créés automatiquement dès que l'espace est connecté à la base rattachée au groupe (état affiché dans *Intégration WerbSMSI*). Le module n'écrit nulle part ailleurs, sauf pour retirer une fiche proposée par WerbDocTech de `groupe/documents/_a_valider/` une fois acceptée (guide « Recevoir les fiches de WerbDocTech »).

## L'éditeur
- **Texte brut** à gauche, **aperçu** à droite, mis à jour à chaque frappe (même rendu que les guides).
- Un document neuf part d'un **modèle** : objet, quand l'utiliser, étapes, contacts.
- **💾 Enregistrer la fiche** (ou Ctrl+S) écrit le fichier dans l'espace et l'inscrit à l'historique du document ; enregistrez aussi la base.
- **📄 Exporter en PDF** produit une page A4 : identifiant, version, statut, propriétaire, puis le texte.
- Un document **validé** est figé : **🆕 Nouvelle version** pour le modifier. Le fichier est réécrit ; l'historique du registre et l'empreinte relevée à l'approbation gardent la trace de chaque version approuvée.

:::plus Syntaxe utile
| Écrire | Pour obtenir |
|---|---|
| `# Titre`, `## Section` | titres |
| `- élément` | liste à puces |
| `1. étape` | liste numérotée |
| `**gras**`, `*italique*` | mise en valeur |
| `[texte](https://…)` | lien |
| `\| A \| B \|` puis `\|---\|---\|` | tableau |
| `> remarque` | encadré |
:::

:::expert Reconnexion de l'espace
À l'ouverture d'une base rattachée au groupe, le module rouvre l'espace sans question quand l'autorisation a déjà été donnée (base ouverte depuis le portail). Sinon, un bandeau propose **Reconnecter l'espace** : un seul clic, le navigateur demandant une action de l'utilisateur avant d'accéder à un dossier.
:::

## Des images dans la fiche
- **🖼 Image** au-dessus du texte, ou **coller** une capture d'écran (Ctrl+V), ou **glisser** un fichier dans la zone de texte : l'image est insérée à l'endroit du curseur, avec son nom pour légende.
- Elle est **réduite** à 1 600 px de large et recompressée (PNG pour les captures et schémas, JPEG pour les photos) ; 2 Mo par image et 10 Mo par fiche au plus.
- Elle est écrite **dans la fiche** en Base64 : le fichier `.md` reste autonome (il se copie et s'archive avec ses images). Dans la zone de saisie, la longue donnée est remplacée par un **jeton court** `«ab12cd»` pour garder le texte lisible ; **⟷ Base64 complet** montre les données réelles. Pour déplacer une image vers une autre fiche, copiez-la en Base64 complet.
- L'image s'affiche partout où la fiche est lue (aperçu, pastille 📝, fiches liées), dans le **PDF** et dans le **Word**. Une image web (`https://…`) n'est jamais chargée : elle devient un lien.

:::plus Une capture peut en dire trop
Une capture d'écran peut montrer une adresse IP, un nom de compte ou un schéma réseau : recadrez-la avant de l'insérer. La fiche suit la diffusion de son document (registre).
:::

## Exporter en Word, au modèle de l'entreprise
**📝 Exporter en Word** (éditeur, ou ligne du catalogue) produit un document avec un cartouche (identifiant, version, statut, type, propriétaire), le texte et les images. Si un **modèle de l'entreprise** est chargé (*Intégration WerbSMSI › Modèle de l'entreprise* : le modèle commun de l'espace, ou un fichier), le document en prend l'en-tête, le pied de page, les marges et les styles, et ses balises sont remplies : titre, référence, version, date, organisation, site, niveau, propriétaire.
