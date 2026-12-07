<!-- WerbMap – Développé par @WerbHat -->
# Les échanges avec l'extérieur : qui entre, qui sort

> **À retenir d'abord** : un système d'information n'est jamais seul. Il reçoit des mises à jour d'Internet, envoie des fichiers à un cabinet comptable, laisse un prestataire intervenir à distance, remonte des chiffres au groupe. **Chaque échange est une porte** : l'inventaire de ces portes est la base de l'analyse de risques, du registre RGPD et de la maîtrise des fournisseurs.

---

:::debutant En termes simples

Pour chaque échange, **Routage & filtrage › Échanges avec l'extérieur** répond à six questions : **qui** échange (le SI), **avec qui** (le correspondant), **quoi** (les données), **comment** (protocole et méthode), **à quel point c'est grave** (D / I / C) et **comment c'est protégé** (chiffrement, authentification, traçabilité).

:::

## 1. Saisir un échange : la fiche

**➕ Nouvel échange** ouvre une **fiche** en six blocs, à remplir de haut en bas : 1) qui échange et avec qui ; 2) quelles données ; 3) comment (méthode, protocole, règle de flux) ; 4) quelle importance (D / I / C) et quelles protections ; 5) risque et mesures ; 6) suivi (responsable, contrat). La fiche s'ouvre aussi depuis le ✎ d'une ligne, ou depuis la **fiche du SI** (panneau « Échanges avec l'extérieur », bouton ➕ Nouvel échange, SI déjà choisi). Le tableau reste disponible pour relire, trier, chercher / remplacer et filtrer par SI.

## 2. Ce qu'on décrit sur une ligne

| Colonne | Question | Exemples |
|---|---|---|
| **SI concerné** | Quel système échange ? | Un SI de la « Liste des SI » |
| **Type de correspondant** et **Correspondant** | Avec qui ? | Internet ; site du groupe ; partenaire ; client ; fournisseur ; service dans le nuage ; organisme ; support amovible |
| **Sens** | Qui envoie ? | Entrant, sortant, les deux |
| **Données échangées**, **Type**, **Classification** | Quoi ? | Correctifs, paie, images de vidéosurveillance, consignes d'automates |
| **Données personnelles** | Est-ce du RGPD ? | À cocher |
| **D / I / C** | Que se passe-t-il si l'échange s'arrête, est altéré, est lu ? | Niveaux de l'échelle du groupe (celle de la Liste des SI) |
| **Protocole**, **Port**, **Méthode d'échange**, **Fréquence** | Comment ? | SFTP, API, VPN site à site, télémaintenance, support amovible |
| **Chiffré**, **Authentification**, **Tracé**, **Règle de flux liée** | Quelles protections ? | TLS ; certificat ; journaux ; règle de la Matrice de flux |

## 3. Le risque affiché

WerbMap calcule un **risque brut** : la gravité la plus haute des niveaux D / I / C, multipliée par l'**exposition** du correspondant (Internet et nuage 3 ; partenaire, client, fournisseur, organisme, support amovible 2 ; groupe 1). Le **risque résiduel** retire 15 % par mesure en place (chiffrement, authentification forte ou certificat, traçabilité, règle de flux liée).

:::plus Lire ce chiffre avec recul

C'est un **repère de tri**, pas une analyse : il met en haut de la liste les échanges à regarder en premier. Les scénarios, la vraisemblance et la décision d'acceptation se font dans **WerbEBIOS**. Le champ « Risque / menace » sert à noter en une phrase ce qui peut arriver, et « Mesures complémentaires » ce qui reste à faire.

:::

## 4. Les synthèses et le rapport

**⬇ Rapport Word** (page des échanges, synthèse par SI, ou fiche du SI) produit un rapport complet pour un SI : le SI et ses niveaux D / I / C, les indicateurs, la liste, **une fiche détaillée par échange** et les points d'attention. Il reprend le modèle Word de l'entreprise s'il est chargé.

Sous la table, deux synthèses : **par système d'information** (niveaux D / I / C du SI, nombre d'échanges, données personnelles, échanges non chiffrés, risque résiduel le plus haut) et **par type de correspondant**. Un SI sans aucun échange déclaré est signalé : c'est rarement vrai.

## 5. Contrôles automatiques

Le tableau de bord signale : un échange sans SI, ou dont le SI n'existe plus ; des données **confidentielles échangées sans chiffrement** ; un échange sensible avec Internet **sans authentification forte** ; une règle de flux citée mais absente de la Matrice ; des niveaux D / I / C non évalués.

:::expert Publication et Excel

**Publication** : « Intégration WerbSMSI › Publier » ajoute l'objet **site:echanges** (SI, correspondant, sens, données, type, classification, protocole, méthode, authentification, niveaux D / I / C, données personnelles, chiffrement, traçabilité, risques). **Jamais** d'adresse IP, de port ni de commentaire libre. **Excel** : feuille « Echanges_Exterieur », exportée avec le classeur simple et reprise à l'import ; absente du classeur, la table de la base est conservée.

:::

## 6. Par où commencer

1. Partir de la **Liste des SI** : un SI à la fois.
2. Lister ses **échanges** de tête, puis relire la **Matrice de flux** pour compléter ce qui y apparaît (sorties vers Internet, accès de prestataires).
3. Poser **D / I / C** honnêtement : commencer par la confidentialité des données qui sortent.
4. Traiter d'abord ce qui est **critique ou élevé** et sans chiffrement ni authentification forte.
