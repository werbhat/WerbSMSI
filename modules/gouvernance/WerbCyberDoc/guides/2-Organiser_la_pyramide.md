<!-- WerbCyberDoc – Développé par @WerbHat -->
# Organiser la pyramide documentaire

## Quatre niveaux, du principe au geste
| Niveau | Types de documents | Groupe | Site |
|---|---|---|---|
| 1. Politique | PSSI, gouvernance | Rédige et approuve | Applique, avec une annexe locale si nécessaire |
| 2. Politiques thématiques et normes | Accès, classification, sauvegarde, cryptographie, fournisseurs | Rédige et approuve | Applique, demande des dérogations justifiées |
| 3. Procédures | Incidents, arrivées et départs, vulnérabilités, accès physique | Procédures communes à tous les sites | Déclinaisons et procédures locales |
| 4. Documents techniques | Durcissement, modes opératoires | Standards et architectures de référence | Configurations et modes opératoires propres au site |

Chaque niveau a sa page dans le menu **Pyramide documentaire**. En haut : le rôle du groupe et celui des sites. Puis un onglet **🏢 Groupe** (les documents socles) et un onglet par **site**. Dans chaque onglet, une sous-section par **type de document**, avec son bouton **➕**.

:::debutant En termes simples
- Le groupe écrit les règles (niveaux 1 et 2) et les procédures communes (niveau 3).
- Un site écrit ce qui lui est propre : une annexe locale, une procédure adaptée à son usine, ses modes opératoires.
- L'onglet d'un site rappelle aussi les **documents du groupe qui s'y appliquent**.
:::

## Le formulaire d'un document
Le même pour tous les documents :
- **Type de document**, **Nom** (référence courte, par exemple `PSSI-GDI`) et **Libellé** (le titre complet) ;
- **Rangé dans** : le classement (« Politiques du groupe », « Ressources humaines »…), proposé d'après les valeurs déjà saisies ;
- **Emplacement du document** et **lien vers le fichier**, qui s'adapte à l'emplacement :
  - *Espace WerbSMSI* : **📁 Choisir dans l'espace…** parcourt les dossiers de l'espace ; le chemin est vérifié ;
  - *Partage réseau* : `\\serveur\partage\…` ou `X:\…` ;
  - *Lien https* : intranet ou GED ;
  - *Papier ou autre support* : le lieu de rangement ;
- **Version** et **date du document** ;
- **Propriétaire** (un rôle ou une fonction, pas un nom), **Approbateur**, **Prochaine revue** ;
- **Site(s) concerné(s)** : *Tous les sites* ou une liste ; un document de site ne concerne que son site ;
- pour un document de site, le **document parent du groupe** qu'il décline ;
- pour une **dérogation** (niveau 2, onglet du site) : la règle du groupe concernée et la justification.

## Le cycle de vie
1. **Brouillon** : le document se prépare ; il n'est pas publié.
2. **📨 Mettre en revue** : il est relu ; il est publié, marqué « en revue ».
3. **✅ Approuver** : l'approbateur et le lien sont obligatoires. Si le fichier est dans l'espace, son **empreinte SHA-256** est relevée. La date d'approbation est notée et la **prochaine revue** calculée (12 mois par défaut, 24 pour les documents techniques ; réglable dans *Paramètres*).
4. **🆕 Nouvelle version** : un document validé est figé (version, emplacement, lien, date). Pour le modifier : *révision* (1.0 → 1.1) ou *nouvelle version* (1.1 → 2.0) ; il repasse en revue, à approuver de nouveau.
5. **🗄️ Rendre obsolète** : le document reste au registre et publié comme obsolète, pour que les sites sachent qu'il ne s'applique plus.

Chaque événement est inscrit dans l'**historique du document** (en bas de sa fiche) et dans le **journal** de la base.

:::plus Tableau de bord et vérification des fichiers
Le **tableau de bord** montre la pyramide (cliquez un niveau pour l'ouvrir) et la liste **À traiter** : revue échue, document validé sans lien ou sans empreinte, dérogation sans justification, document parent introuvable. **🔎 Vérifier les fichiers de l'espace** contrôle que chaque fichier lié est présent et qu'il n'a pas changé depuis son approbation (comparaison avec l'empreinte, sans rien écrire).
:::

:::plus Registre des documents
*Pilotage › Registre des documents* liste tout : filtre par texte, niveau, statut, ou « applicables à » un site ; tri en cliquant un en-tête ; largeur des colonnes réglable en glissant le bord d'un en-tête (gardée dans la base). Le bouton **Export Excel** du bandeau produit le registre complet.
:::
