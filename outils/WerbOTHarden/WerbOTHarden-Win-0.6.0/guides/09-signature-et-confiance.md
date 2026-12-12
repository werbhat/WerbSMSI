# Signature et confiance : prouver qu'un script ou une bibliothèque n'a pas été modifié

## À quoi ça sert ?
Une clé USB peut être piégée, un fichier de politiques modifié par erreur ou par malveillance. La **signature** prouve deux choses : **qui** a produit le fichier et qu'il **n'a pas changé** depuis. WerbOTHarden sait signer et vérifier :
- ses **scripts** (`.ps1`, `.psm1`, `.psd1`) : signature Windows « Authenticode » ;
- ses **bibliothèques de politiques** (dossier de fichiers `.json`) : le manifeste `manifest.json` est signé (fichier `manifest.json.p7s`), et le manifeste liste l'empreinte de chaque fichier. Les `.json` restent lisibles et inchangés.

> Un simple manifeste d'empreintes détecte une erreur, **pas un attaquant** qui le régénère. La signature, si : il faudrait la clé privée.

## Qui fait quoi ? (important)
| Rôle | Où | Actions |
|---|---|---|
| **Signataire** (ingénierie) | Un poste d'ingénierie, **jamais** une machine OT | Créer le certificat, signer |
| **Vérificateur** (exploitation) | Toute machine, y compris OT | Vérifier, lister les certificats de confiance |

La **clé privée** (fichier `.pfx` + mot de passe) ne quitte jamais le poste d'ingénierie. Les machines OT ne reçoivent que le **certificat public** (`.cer`).

## Mise en place, une seule fois (poste d'ingénierie)
1. **Créer le certificat** : bouton **⚙ Paramètres** → onglet *Signature et confiance*. Renseigner le **fichier PFX** (où écrire, ex. `D:\cles\usine.pfx`, bouton *Parcourir…*) et le **nom du certificat**, décocher *Simulation*, puis *Créer un certificat*. Choisir un mot de passe de **12 caractères minimum** : il n'est jamais conservé.
   Résultat : `usine.pfx` (clé privée, **à sauvegarder** hors des machines OT, sans lui plus de signature possible) et `usine.cer` (certificat public). Rien n'est ajouté au magasin Windows. Validité : 2 ans par défaut (réglable en jours), clé RSA 3072.
2. **Déclarer la confiance** : copier `usine.cer` dans le dossier `trust\` du projet, puis refaire le build : l'empreinte du certificat est **épinglée dans le script signé**. Un `.cer` ajouté ensuite dans `trust\` d'un paquet livré est ignoré (on ne peut pas se déclarer de confiance soi-même).
3. **Signer le livrable** : `tools\Build-Windows.ps1 -SignPfx D:\cles\usine.pfx` (mot de passe demandé) signe le script et le manifeste des politiques.

## Comprendre le chiffrement en 4 phrases
- Une **paire de clés** est créée : la **clé privée** (secrète) sert à signer, la **clé publique** (dans le certificat `.cer`) sert à vérifier.
- La **signature** est l'empreinte SHA-256 du fichier, chiffrée avec la clé privée. Tout le monde peut la vérifier avec le `.cer`, mais seul le détenteur du `.pfx` peut la produire.
- Si **un seul octet** du script ou d'un fichier de politiques change, la vérification échoue : état *Altéré*.
- Le `.pfx` est un coffre protégé par **votre mot de passe**. L'outil ne le stocke jamais : si vous le perdez, plus aucune signature n'est possible.

## Fichier ou dossier ? Que saisir dans chaque champ ?
| Champ (onglet *Signature et confiance*) | Il faut donner | Exemple | Bouton |
|---|---|---|---|
| **Fichier PFX** | un **nom de fichier** complet, terminé par `.pfx`. Pour *Créer un certificat* : un **nouveau** nom (le fichier ne doit pas exister, le dossier doit exister). Pour *Signer* ou *Infos* : le fichier **existant** | `C:\cles\usine.pfx` | Parcourir… |
| **Empreinte** | 40 caractères hexadécimaux d'un certificat déjà dans le magasin Windows. **Facultatif** : à utiliser à la place du PFX | `3A5F…` | (à coller) |
| **Validité** | un **nombre de jours** entier (1 à 3650), seulement pour *Créer un certificat* : 730 = 2 ans (défaut). Plus c'est long, plus un vol de clé dure ; plus c'est court, plus il faut re-signer et redéployer le `.cer`. Notez la date d'expiration : sans horodatage, les signatures cessent de valoir à ce moment-là. En ligne de commande : `-CertDays 365` | `730` | (à taper) |
| **Nom du certificat** | un **texte libre** (pas un fichier), seulement pour *Créer un certificat* | `Site Usine-3` | (à taper) |
| **À vérifier ou signer** | soit un **fichier script** (`.ps1`, `.psm1`, `.psd1`), soit un **dossier** de bibliothèque (celui qui contient les `.json`). **Jamais un `.json` seul** : on signe le dossier entier | `C:\WerbOTHarden\policies` | Fichier… ou Dossier… |

Résultat de *Créer un certificat* : deux fichiers **côte à côte**, de même nom : `usine.pfx` (clé privée, secret) et `usine.cer` (certificat public, à distribuer).

## Signer le livrable de l'outil, pas à pas (poste d'ingénierie)
1. **Créer le certificat** (une seule fois) : onglet *Signature et confiance*, remplir *Fichier PFX* (nouveau nom) et *Nom du certificat*, **décocher Simulation**, *Créer un certificat*, choisir le mot de passe (12 caractères minimum, deux saisies).
2. **Déclarer la confiance** : copier le `.cer` dans le dossier `trust\` du projet.
3. **Construire et signer** (ligne de commande, dans le dossier du projet) :
```powershell
$pw = Read-Host "Mot de passe du PFX" -AsSecureString
powershell -ExecutionPolicy Bypass -File tools\Build-Windows.ps1 -SignPfx C:\cles\usine.pfx -SignPfxPassword $pw
```
   Le build assemble le script, **signe le manifeste** des politiques (liste des empreintes de chaque `.json`, signée en `manifest.json.p7s`), **signe le script** (Authenticode SHA-256, sans horodatage : la signature expire avec le certificat), lance les auto-tests, puis produit le zip et `SHA256SUMS`.
4. **Vérifier** : dans le dossier construit, *Vérifier* sur le script (**fichier**) puis sur `policies` (**dossier**). Les deux doivent afficher *Signé et de confiance*.
5. **Diffuser** : le zip, puis le `.cer` et `SHA256SUMS` **par un autre canal** (sinon la signature ne prouve rien au destinataire).

> Après la création, déplacez le `.pfx` hors du poste de travail courant (clé USB chiffrée, coffre) : c'est la seule copie de la clé privée.

## Au quotidien
**Vérifier** (partout) : **⚙ Paramètres** → onglet *Signature et confiance*, renseigner le *chemin* (script ou dossier de bibliothèque), bouton *Vérifier*. La signature de la bibliothèque active se vérifie aussi depuis l'onglet *Bibliothèque de politiques*.
```powershell
.\WerbOTHarden.ps1 -Mode Sig -SigTool verify -SignPath .\policies
.\WerbOTHarden.ps1 -Mode Sig -SigTool verify -SignPath .\WerbOTHarden.ps1
.\WerbOTHarden.ps1 -Mode Sig -SigTool trustlist
```
**Signer votre propre bibliothèque** (poste d'ingénierie) :
```powershell
.\WerbOTHarden.ps1 -Mode Sig -SigTool sign -SignPath D:\bib-site -PfxPath D:\cles\usine.pfx -Execute
```
Cela écrit `manifest.json` et `manifest.json.p7s` dans le dossier. Pour un script, le fichier est modifié sur place (il doit être en **UTF-8 avec BOM** s'il contient des accents : l'outil le refuse sinon).

## Comment lire le résultat ?
| État | Signification | Que faire |
|---|---|---|
| **Signé et de confiance** | Signature valide, signataire connu | Rien : tout est bon |
| **Signé, émetteur inconnu** | Signature valide, mais ce certificat n'est pas dans la liste de confiance | Si c'est le vôtre : le déclarer (étape 2). Sinon : **ne pas utiliser** |
| **Non signé** | Aucune signature | Utilisable en mode *souple* après confirmation ; refusé en mode *strict* |
| **Altéré** | La signature ne correspond plus au contenu (fichier modifié, ajouté ou retiré) | **Ne pas utiliser.** Retrouver l'original |
| **Signature expirée** | Le certificat du signataire est hors validité | Renouveler le certificat et re-signer |

## Mode de confiance (⚙ Paramètres → onglet *Bibliothèque de politiques*)
- **souple** (défaut) : un fichier non signé de confiance reste utilisable, **après confirmation explicite** (case « Bibliothèque non signée » / `-AllowUnsigned`) et avec mention dans le rapport.
- **strict** : tout ce qui n'est pas signé par un certificat de confiance est **refusé** à l'application (la consultation et la simulation restent possibles). À utiliser sur les sites sensibles.
- Une signature **altérée** est toujours refusée à l'application, quel que soit le mode.

## À savoir
- **Pas d'horodatage** : l'outil est hors-ligne. Conséquence : à l'expiration du certificat (2 ans), les signatures cessent d'être valides. **Notez la date et renouvelez à l'avance** (l'écran « Informations du certificat » alerte à 30 jours).
- **Windows 7 / Server 2012** : on peut *vérifier*, mais on ne peut pas *créer* de certificat (poste d'ingénierie récent requis : Windows 10 / Server 2016 ou plus).
- **Perte du .pfx ou oubli du mot de passe** : aucun moyen de le récupérer. Créez un nouveau certificat, distribuez son `.cer`, re-signez, refaites le build.
- **Compromission du .pfx** : retirez son `.cer` de `trust\`, refaites le build et redistribuez.

## Risque pour la production
Aucun pour la vérification (lecture seule). La signature écrit des fichiers (script ou dossier de bibliothèque) : à faire sur un poste d'ingénierie, sur une copie de travail.

## Pour aller plus loin
Certificats pour d'autres besoins (serveur HTTPS, client, autorité locale ; choix de l'algorithme et du hachage) : guide **16** · [01 Premiers pas](01-premiers-pas.md) · `docs/SECURITE.md` (modèle de menace T1, T6)
