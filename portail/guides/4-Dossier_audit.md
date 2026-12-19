<!-- WerbSMSI – Développé par @WerbHat : guide du dossier d'audit du portail -->
# Préparer un audit

La page **📊 Pilotage et audit › Préparer un audit** produit, en une fois, le dossier de preuves à remettre à un auditeur : un PDF A4 par famille de preuves, une synthèse avec la correspondance exigences → preuves et un bordereau des pièces. Elle est réservée aux comptes qui voient le groupe.

Le portail **lit les publications** des modules (`publications/` du groupe et des sites). Il n'écrit rien dans l'espace : le dossier est écrit, après votre autorisation, dans le dossier que vous choisissez, hors de l'espace.

:::debutant En une phrase

Choisissez le profil (NIS2 ou hygiène ANSSI), vérifiez l'en-tête et les sites, cochez les familles, puis **Choisir le dossier cible…** : le portail range lui-même les PDF dans un dossier daté.

:::

## 1. Profil d'audit et en-tête des documents

- **Profil** : *NIS2* (référentiel de l'ANSSI, entité essentielle ou importante) ou *hygiène informatique de l'ANSSI* (42 mesures). Le profil fixe la correspondance de la synthèse et propose les familles utiles.
- **Référence, version, date, commanditaire, destinataire, classification** : ces valeurs remplissent les balises du modèle Word. La classification vaut **Diffusion restreinte** par défaut.
- **Modèle de document** : le modèle commun du groupe (`modeles/Modele_entete.docx` de l'espace, charte §7.2) est lu d'office ; *Autre modèle Word…* en prend un autre (.docx ou .dotx, 8 Mo au plus) ; *Sans modèle* garde un en-tête simple. L'en-tête et le pied de page du modèle (texte, tableau, logo, numéros de page, marges) sont repris sur chaque page.

| Balise | Valeur |
|---|---|
| `{{TITRE}}` | titre du document (famille, synthèse, bordereau) |
| `{{PROJET}}` | « Audit » suivi du profil |
| `{{REFERENCE}}` | référence de l'audit suivie du numéro du document (`-00`, `-01`…, `-BOR`) |
| `{{VERSION}}`, `{{DATE}}` | version et date saisies |
| `{{CLASSIFICATION}}` | classification choisie ; ajoutée au pied de page si le modèle n'a pas cette balise |
| `{{ORGANISATION}}`, `{{SITE}}` | organisation du groupe, périmètre retenu |
| `{{MOA}}`, `{{PRESTATAIRE}}` | commanditaire, destinataire (auditeur) |
| `{{MODULE}}` | WerbSMSI |

## 2. Périmètre et familles de preuves

Cochez le groupe et les sites à couvrir, puis les familles. Chaque case du tableau indique le nombre d'éléments publiés et leur dernière mise à jour : **à jour**, nombre de jours au-delà de 90 jours, ou **rien de publié**.

| N° | Famille | Objets publiés repris |
|---|---|---|
| 01 | Gouvernance, politiques et procédures | rôles, politiques, procédures, mesures du socle, application des politiques |
| 02 | Cartographie et inventaires | SI, actifs, zones, conduits, VLAN, flux, points d'entrée, cartographies, inventaires |
| 03 | Analyse de risques | échelles, valeurs métier, biens supports, événements redoutés, sources de risque, synthèse |
| 04 | Conformité et durcissement | suivi et synthèses NIS2, synthèse de conformité, durcissement |
| 05 | Identités et accès | annuaire, profils, comptes d'accès |
| 06 | Exploitation, mises à jour et sauvegardes | catalogue, sauvegardes, versions, difficultés de mise à jour, PLM, documents, fiches de dépannage |
| 07 | Incidents, continuité et reprise | fiches réflexes, plans de reprise |
| 08 | Prestataires et fournisseurs | prestataires, questionnaire, évaluations |
| 09 | Contrôles, audits et vulnérabilités | remédiations, veille, sources publiques |
| 10 | Formation et sensibilisation | formations, défis cyber |

Les champs sensibles (mots de passe, empreintes, jetons) ne sont jamais repris. Un tableau garde six colonnes au plus ; les autres champs restent dans la base du module, listée au bordereau.

## 3. Détail des bases et pièces complémentaires

Les PDF de famille reprennent les données **publiées** ; le détail reste dans les bases des modules.

**Détail automatique des bases** (case cochée d'office) : le portail lit lui-même, dans l'espace, chaque base du périmètre et la joint en **classeur Excel** (`PJ_Base_<nom de la base>.xlsx`) : une feuille *Informations* (module, niveau, chemin, date et auteur de la dernière modification), puis une feuille par tableau ou rubrique de la base. Aucun module n'est ouvert, aucune base n'est modifiée. Chaque base est rangée **une seule fois**, dans la famille de son module (WerbMap et WerbCartoSI en cartographie, WerbEBIOS en risques, WerbNIS2 et WerbIEC62443 en conformité, WerbExploitation en exploitation…), ou à défaut dans la première famille retenue où ce module publie. Ne sont jamais repris : journal, verrou, comptes, modèles et fichiers embarqués, champs sensibles (mots de passe, empreintes, jetons) ; textes coupés à 1 000 caractères, 5 000 lignes par feuille.

**Ajouter…** : une procédure signée, un compte rendu de revue, une capture d'écran. Types admis : pdf, docx, xlsx, xlsm, pptx, odt, ods, csv, txt, md, json, png, jpg, vsdx, zip ; 50 Mo par fichier, 500 Mo en tout. Un exécutable ou un script est refusé.

**Rapports mis en forme des modules (facultatif).** Dans la partie repliée *Facultatif : joindre aussi les rapports mis en forme des modules*, le bouton d'une base ouvre le module avec une demande du portail : un encadré **📎 Dossier d'audit** y propose les exports utiles, cochés d'office ; **Envoyer au portail** les produit et les envoie à la page « Préparer un audit », qui les ajoute aux pièces de la famille (origine : nom du module et du fichier). Laissez la page du portail ouverte pendant l'envoi.

| Module | Exports envoyés |
|---|---|
| WerbNIS2 | grille d'audit de la campagne en cours, base complète (Excel) |
| WerbEBIOS | rapport de l'analyse (Word), analyse complète (Excel) |
| WerbGouvernance | PSSI, charte utilisateur, politiques thématiques approuvées (Word), base complète (Excel) |
| WerbExploitation | registres complets (Excel), fiches réflexes usagers, de sauvegarde et de dépannage (PDF) |
| WerbMap | inventaires du site (Excel), fiches de synthèse des SI, rapport des échanges (Word) |

Les autres modules (WerbCartoSI, WerbIEC62443, WerbPresta, WerbPCR, WerbPentest, WerbVeille, WerbAcademie…) s'ouvrent aussi depuis ce bouton : exportez depuis le module, puis **Ajouter…**.

Les pièces restent en mémoire jusqu'à la production (✕ pour en retirer une). Elles sont copiées octet pour octet dans le dossier de la famille, sous un nom normalisé `PJ_<nom d'origine>` (suffixé `-2`, `-3`… en cas de doublon), inscrites au bordereau avec leur nom d'origine et leur empreinte, et comptées comme preuves dans la correspondance de la synthèse.

## 4. Produire le dossier

**Format** — deux choix :

- 🔒 **Archive chiffrée** (proposée d'office, recommandée) : tout le dossier est produit en mémoire puis écrit en **une seule archive** `.zip` chiffrée en **AES-256** (format WinZip, le même que la sauvegarde de l'espace), protégée par un mot de passe. Aucun fichier en clair n'est écrit sur le disque. L'archive s'ouvre avec **7-Zip** ou WinZip ; les noms des fichiers restent visibles, pas leur contenu.
- 📁 **Dossier en clair** : les fichiers sont écrits tels quels.

**Mot de passe de l'archive.** Le portail en tire un au hasard : 25 caractères en cinq groupes (`Xk7pQ-…`), sans caractères ambigus (ni 0/O, ni 1/l/I). **Afficher**, **Copier**, **Nouveau tirage**, ou **Choisir le mien** (12 caractères au moins). Il n'est **enregistré nulle part** : notez-le avant de quitter la page. Transmettez-le à l'auditeur **par un autre canal** que l'archive — téléphone, SMS, remise en main propre — jamais dans le même courriel.

Après l'écriture, le portail affiche l'**empreinte SHA-256 de l'archive** et propose **Copier la fiche de transmission** : nom de l'archive, taille, empreinte, mode d'ouverture et de vérification (`Get-FileHash`), contenu — **sans le mot de passe**. À joindre au message qui accompagne l'archive ; l'empreinte se confirme avec le mot de passe, par l'autre canal.

**Choisir le dossier cible…** affiche d'abord une demande d'autorisation : ce qui sera créé, et l'assurance que rien n'est remplacé. **J'autorise l'écriture et je choisis le dossier…** ouvre le sélecteur d'Edge, qui demande à son tour l'accès en écriture.

```
<dossier choisi>/
  2026-12-13_NIS2_AUD-2026-NIS2/
    00_Synthese/
      00_Synthese_et_correspondance.pdf
      00_Bordereau.pdf
    01_Gouvernance/
      01_Gouvernance.pdf
    02_Cartographie/
      02_Cartographie.pdf
      PJ_Base_WerbMap_LYON.xlsx
      PJ_Rapport-carto.pdf
    …
```

- Deux niveaux de dossiers au plus (dans l'archive comme sur le disque). Si le dossier ou l'archive de l'audit existe déjà, le nouveau est suffixé (`_2`, `_3`…) : aucun fichier n'est remplacé.
- Le dossier de l'espace WerbSMSI (ou d'un site) est refusé comme cible.
- La **synthèse** reprend les informations de l'audit, le contenu du dossier, la correspondance exigences → preuves (une ligne par rubrique NIS2 ou par mesure d'hygiène, « Preuve jointe » ou « À fournir ») et les points d'attention (familles vides, publications anciennes, sites non lus).
- Le **bordereau** donne l'origine (portail ou pièce jointe) et l'empreinte SHA-256 de chaque fichier (à vérifier avec `Get-FileHash`), puis les bases des modules du périmètre.
- **Aperçu de la synthèse** télécharge la synthèse seule, pour contrôler l'en-tête.

:::expert Correspondances

La correspondance rubrique ou mesure → familles est une donnée du portail (`portail/src/audit_correspondances.json`) ; les lignes des référentiels viennent de la table des exigences (`charte/exigences/referentiels.json`, charte §5.10), intégrées à l'assemblage du portail.

:::

## 5. Pour un dossier complet

Faites republier chaque module concerné avant l'audit : la case du tableau passe à **à jour**. Le dossier contient des données en diffusion restreinte : rangez-le dans un dossier aux droits limités au commanditaire et aux auditeurs.
