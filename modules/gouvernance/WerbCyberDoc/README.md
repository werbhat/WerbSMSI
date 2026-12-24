# WerbCyberDoc

> Registre et cycle de vie des documents du SMSI : pyramide documentaire, versions, approbation, diffusion aux sites
> Version **0.5.0** — Développé par **@WerbHat**

---

## Pourquoi cet outil

Les documents du SMSI étaient décrits à plusieurs endroits (politiques et procédures dans WerbGouvernance, modes opératoires dans WerbExploitation, procédures locales ailleurs) : on ne savait plus où les saisir. WerbCyberDoc est **l'unique registre** des documents des niveaux 1 à 4 de la pyramide documentaire, tenu au groupe, avec leur cycle de vie (version, approbation, revue) et leur diffusion aux sites.

Principes : tout document se crée ici, même s'il ne concerne qu'un site ; chaque document a un identifiant unique (`DOC-<niveau>-<nnnn>`) que les autres modules citent ; le registre est publié à chaque enregistrement et chaque site n'en voit que ses documents ; ce qu'un autre module gère déjà n'est pas repris (schémas : WerbCartoSI ; documentation constructeur : WerbDocTech ; fiches opérationnelles : WerbExploitation, WerbPCR).

---

## Contenu du paquet

```
WerbCyberDoc/
├── README.md                    ← ce fichier
├── CHANGELOG.md                 ← historique des versions
├── SECURITY.md                  ← mesures de sécurité et limites
├── module.json                  ← manifeste lu par le portail WerbSMSI
├── WerbCyberDoc.sha256           ← empreinte de l'application
├── application/
│   └── WerbCyberDoc.html         ← l'outil (fichier unique)
├── exemples/                    ← base de démonstration fictive
├── guides/                      ← guides d'accompagnement (menu ❓ Aide)
├── outils/generer_exemple.py    ← base d'exemple construite par le module sur la démonstration
├── sources/                     ← code de l'application
└── tests/
```

---

## Démarrage rapide

1. Copier `application/WerbCyberDoc.html` sur le poste ou sur un partage en lecture seule.
2. L'ouvrir avec **Microsoft Edge** (ou Google Chrome), directement ou depuis le portail WerbSMSI.
3. **Ouvrir** une base existante, ou **Nouvelle base** puis **Enregistrer** (Ctrl+S) dans `groupe/gouvernance/` de l'espace WerbSMSI (une base pour tout le groupe).

> Sous Firefox, l'outil passe en *mode compatibilité* : l'enregistrement se fait par téléchargement du fichier.

---

## Fonctionnalités

- **Pyramide documentaire** : une page par niveau (1. Politique, 2. Politiques thématiques et normes, 3. Procédures, 4. Documents techniques), avec le rôle du groupe et des sites, un onglet **Groupe** et un onglet par **site**, des sous-sections par type de document ; l'onglet d'un site rappelle les documents du groupe qui s'y appliquent.
- **Formulaire unique** : type, nom, libellé, emplacement (espace WerbSMSI, partage réseau, lien https, papier) et lien dynamique (choix du fichier dans l'espace, chemins vérifiés), version, date, propriétaire, approbateur, prochaine revue, sites concernés, document parent du groupe, dérogation (règle et justification).
- **Cycle de vie** : brouillon, en revue, validé, obsolète ; approbation avec empreinte SHA-256 du fichier rangé dans l'espace, prochaine revue calculée par niveau ; révision ou nouvelle version (document validé figé) ; historique par document et journal de la base.
- **Registre** : colonnes triables et redimensionnables, filtres (texte, niveau, statut, applicables à un site), export Excel.
- **Tableau de bord** : pyramide cliquable, chiffres clés, « À traiter » (revue échue, lien ou empreinte manquant, dérogation non justifiée, parent introuvable), vérification des fichiers de l'espace (présence et empreinte).
- **Reprise des documents existants** : lecture des publications (`groupe:politiques`, `groupe:procedures`, `site:documents`), table de correspondance source → identifiant, doublons probables à rattacher, validation ligne par ligne ; rien n'est modifié dans les modules sources.
- **Propositions reçues** (0.4.0) : fiches techniques proposées par WerbDocTech (`groupe:propositionsDocs`) ; accepter crée un document de niveau 4 en brouillon (ou une nouvelle version) et range le texte dans `groupe/documents/4-documents-techniques/` ; refuser publie un motif (`groupe:propositionsDocsRetours`).

---

## Données et format

- Une base est un fichier **`*.werbcyberdoc.json`** à l'enveloppe commune WerbSMSI (`format` : `WERBCYBERDOC`, schéma 1).
- Contenu de `data` :

| Clé | Type | Description |
|---|---|---|
| `documents` | tableau | documents : `id`, `niveau`, `type`, `nom`, `libelle`, `porteur` (`groupe` ou code du site), `sites` (`*` ou codes), `rangeDans`, `emplacement`, `lien`, `version`, `dateDoc`, `statut`, `proprietaire`, `approbateur`, `approuveLe`, `empreinte` (SHA-256, taille, date, version), `prochaineRevue`, `parent`, `derogation`, `commentaire`, `historique`, `origine` |
| `compteurs` | objet | dernier numéro attribué par niveau (identifiants jamais réutilisés) |
| `correspondances` | tableau | reprise : clé de la source (`module:objet:identifiant`) → identifiant WerbCyberDoc, mode (créé ou rattaché) |
| `sites` | tableau | instantané des sites du groupe (code, nom) |
| `parametres` | objet | types de documents par niveau, cycle de revue (mois) par niveau, publication automatique |
| `publication` | objet | date et nombre de documents de la dernière publication |
| `largeurs` | objet | largeurs des colonnes du registre |

- Formats anciens encore lisibles : *aucun*.

---

## Intégration WerbSMSI

- Rubrique : **gouvernance**
- Niveau(x) d'utilisation : **groupe**
- Objet **publié** (`publications/werbcyberdoc.json`, à chaque enregistrement, ou *Publier maintenant*) : `groupe:documents` — les documents non brouillons, sans commentaire, historique, approbateur ni empreinte.
- Objets **lus** : `groupe:sites` (onglets par site) ; pour la reprise : `groupe:politiques`, `groupe:procedures`, `site:documents`.
- Emplacement de la base : `groupe/gouvernance/` (une base pour le groupe).
- Le portail ouvre WerbCyberDoc depuis *Référentiel documentaire*, qui résume le registre par niveau pour le site choisi.
- Le module fonctionne seul, sans le portail ni l'espace WerbSMSI.

---

## Confidentialité et sécurité

- **Hors ligne par construction** : la politique de sécurité (CSP) de la page bloque toute connexion sortante.
- **Rien dans le navigateur** : les données restent en mémoire puis dans votre fichier. Le stockage du navigateur propre au module est purgé à l'ouverture et à la fermeture.
- **La protection réelle est celle du dossier** où vous rangez la base : limitez les droits d'accès du drive.
- **Intégrité** : comparer l'empreinte du fichier à celle publiée dans `WerbCyberDoc.sha256` :

```powershell
Get-FileHash .\application\WerbCyberDoc.html -Algorithm SHA256
```

Détails dans [SECURITY.md](SECURITY.md).

---

## Développement

Le nom, la version et l'auteur sont définis dans `sources/src/signature.js` et `module.json`, qui doivent concorder.

```powershell
python <WerbSMSI>\charte\outils\werb_charte.py construire .
python <WerbSMSI>\charte\outils\werb_charte.py empreinte .
python <WerbSMSI>\charte\outils\werb_charte.py audit .
```

---

## Historique des versions

Version courante : **0.5.0** de décembre 2026 — repères dans les tables : ligne courante en surbrillance (teinte et liseré), flèches ↑ ↓, en-tête et colonnes d'identification figés au défilement (socle 1.25.0). Précédente : **0.4.0** de décembre 2026 — propositions reçues de WerbDocTech (fiches techniques rédigées par une IA, validées par un éditeur du groupe) : acceptées comme documents de niveau 4 en brouillon ou nouvelles versions, ou refusées avec un motif ; éditeur Markdown du socle 1.24.0.

---

**WerbCyberDoc** — Développé par **@WerbHat**
