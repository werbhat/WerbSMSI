# Changelog — WerbCyberDoc

Toutes les évolutions notables de WerbCyberDoc sont consignées ici.
Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/), numérotation [SemVer](https://semver.org/lang/fr/).

## [0.1.0] — 2026-12

### Ajouts
- Création du module (lot 4 des évolutions de décembre 2026) : registre unique des documents du SMSI, au groupe.
- **Pyramide documentaire** : une page par niveau (politique ; politiques thématiques et normes ; procédures ; documents techniques), rôles du groupe et des sites, onglet Groupe et un onglet par site, sous-sections par type de document, documents du groupe applicables rappelés dans l'onglet d'un site.
- **Formulaire unique** : type, nom, libellé, rangé dans, emplacement et lien dynamique (fichier choisi dans l'espace, partage réseau, https, papier), version, date, propriétaire, approbateur, prochaine revue, sites concernés, document parent, dérogation justifiée.
- **Identifiant unique** `DOC-<niveau>-<nnnn>`, jamais réutilisé.
- **Cycle de vie** : brouillon, en revue, validé, obsolète ; approbation avec empreinte SHA-256 du fichier de l'espace ; révision ou nouvelle version ; historique par document.
- **Registre** trié, filtré, colonnes redimensionnables ; export Excel ; tableau de bord (pyramide, À traiter, vérification des fichiers).
- **Publication `groupe:documents` à chaque enregistrement** (documents non brouillons), filtrée par chaque site.
- **Reprise des documents existants** depuis les publications de WerbGouvernance et WerbExploitation, avec table de correspondance et détection des doublons.
- Guides : Premiers pas, Organiser la pyramide documentaire, Reprendre les documents existants.
- **Sources reprises publiées** (`reprisDe` de `groupe:documents`) : le module d'origine (WerbGouvernance) affiche l'identifiant WerbCyberDoc de son document.

### Format de données
- `WERBCYBERDOC`, schéma 1.

---

WerbCyberDoc — Développé par @WerbHat
