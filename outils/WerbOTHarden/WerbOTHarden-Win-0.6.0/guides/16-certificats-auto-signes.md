# Certificats auto-signés : choisir l'usage, l'algorithme et le hachage

## À quoi ça sert ?
Un **certificat** relie une **clé publique** à un nom (une machine, une personne, un éditeur). Un certificat **auto-signé** est signé par sa propre clé : aucune autorité ne le garantit, c'est **à vous de le déclarer de confiance** là où il sert. C'est suffisant dans un réseau fermé (OT) où vous maîtrisez toutes les machines, et c'est l'usage prévu ici.

Cette zone (⚙ **Paramètres** → onglet **Certificats auto-signés**) crée des certificats pour d'**autres besoins** que la signature des livrables de l'outil (celle-ci : guide **09**).

## Quand l'utiliser ? Quand l'éviter ?
- Utilisez-le pour un **serveur HTTPS interne** (supervision, historian), l'**authentification de postes** entre eux, la **signature de scripts** maison, ou une **petite autorité locale**.
- Évitez-le pour un service **accessible depuis Internet** ou par des partenaires : ils ne feront pas confiance à votre certificat. Utilisez une autorité reconnue.
- À faire sur un **poste d'ingénierie**, jamais sur une machine OT : la clé privée est créée là.

## Que choisir ? (les 5 listes)
| Choix | Valeurs | Conseil |
|---|---|---|
| **Usage** | Signature de code · Serveur TLS · Client TLS · Courriel (S/MIME) · Autorité locale | Un certificat = **un usage**. Ne réutilisez pas le même pour deux usages. |
| **Algorithme** | RSA 2048 / 3072 / 4096 · ECDSA P-256 / P-384 / P-521 | **RSA 3072** est le meilleur compromis compatibilité/sécurité. **P-256** donne des clés courtes et rapides, mais d'anciens équipements ne le gèrent pas : testez-le avant. RSA 2048 est un minimum, à réserver aux vieux systèmes. |
| **Hachage** | SHA-256 · SHA-384 · SHA-512 | SHA-256 suffit presque toujours. SHA-1 et MD5 sont **refusés** (cassés). |
| **Mode RSA** | PKCS#1 v1.5 · PSS | **PKCS#1** : compatible partout. **PSS** : plus moderne, mais refusé par certains équipements, et **impossible pour la signature de code** (Windows ne le lit pas). Avec ECDSA, aucun mode à choisir. |
| **Validité** | 1 à 3650 jours | 2 ans (730) par défaut. Plus c'est long, plus un vol de clé dure. **Notez la date de renouvellement** : sans horodatage, tout cesse de marcher à l'expiration. |

## Que saisir dans chaque champ ? (fichier, dossier ou texte)
| Champ | Il faut donner | Exemple |
|---|---|---|
| **Nom (CN)** | un **texte** : le nom de la machine ou de l'usage. Pas un fichier. | `srv-supervision` |
| **Organisation / Pays** | facultatifs : texte libre, et **2 lettres** pour le pays | `Usine Nord` · `FR` |
| **Noms du serveur** | **noms DNS ou adresses IP**, séparés par des virgules. **Obligatoire pour un serveur TLS** : les navigateurs ignorent le nom (CN) et ne regardent que cette liste. Sans objet pour les autres usages. | `srv.local, 10.0.0.5` |
| **Fichier PFX** | un **nouveau nom de fichier** terminé par `.pfx` (le dossier doit exister, le fichier ne doit **pas** exister : jamais d'écrasement). Bouton *Parcourir…*. | `C:\cles\srv-supervision.pfx` |

**Résultat : 3 fichiers côte à côte, de même nom.**
| Fichier | Contient | À qui le donner |
|---|---|---|
| `.pfx` | le certificat **et la clé privée**, protégés par votre **mot de passe** (12 caractères minimum, jamais conservé par l'outil) | **à personne** : sauvegarde hors ligne. Le serveur concerné en a besoin, pour s'en servir. |
| `.cer` | le certificat **public** (format DER) | à toutes les machines qui doivent lui faire confiance |
| `.pem` | le même certificat **public**, en texte | pour les équipements Linux ou les outils qui demandent du PEM |

## Comment faire ?
1. **⚙ Paramètres** → onglet **Certificats auto-signés**.
2. Choisissez l'**usage**, l'**algorithme**, le **hachage** : une ligne d'aide s'affiche sous les listes selon votre choix.
3. Renseignez le **nom**, les **noms du serveur** (serveur TLS) et le **fichier PFX** à créer.
4. Laissez **Simulation** cochée : *Générer* vérifie vos choix et dit ce qui serait écrit, sans rien écrire.
5. Décochez la simulation, *Générer le certificat*, **choisissez le mot de passe** (deux saisies), confirmez.

**Ligne de commande**
```powershell
# Serveur HTTPS en ECDSA P-384, valable 1 an (simulation d'abord avec -WhatIf)
.\WerbOTHarden.ps1 -Mode Sig -SigTool gencert -PfxPath C:\cles\srv.pfx -CertName srv-supervision -CertPurpose tlsserver -CertAlgo p384 -CertHash sha384 -CertSan "srv.local,10.0.0.5" -CertDays 365 -Execute
# Autorité locale RSA 4096
.\WerbOTHarden.ps1 -Mode Sig -SigTool gencert -PfxPath C:\cles\ac.pfx -CertName "AC Usine" -CertPurpose ca -CertAlgo rsa4096 -CertOrg "Usine Nord" -CertCountry FR -CertDays 1825 -Execute
```
Options : `-CertPurpose` codesign / tlsserver / tlsclient / email / ca · `-CertAlgo` rsa2048 / rsa3072 / rsa4096 / p256 / p384 / p521 · `-CertHash` sha256 / sha384 / sha512 · `-CertPadding` pkcs1 / pss · `-CertDays` · `-CertOrg` · `-CertCountry` · `-CertSan`.

## Comprendre ce que contient le certificat
- **Usage de la clé** (*Key Usage*) et **usage étendu** (*EKU*) : ce que le certificat a le droit de faire. Un certificat de serveur ne peut pas signer du code, et inversement : un programme sérieux refuse un usage non prévu.
- **Contraintes de base** : « autorité » ou non. Seul l'usage *Autorité locale* est une autorité (profondeur 0 : elle signe des certificats finaux, pas d'autres autorités).
- **Noms alternatifs** (SAN) : les noms pour lesquels le serveur est valable.
- **Hachage + algorithme** : la signature du certificat lui-même (ici, par sa propre clé).

## Comment faire confiance au certificat ? (et sur quelles machines)
Un auto-signé n'est reconnu que là où vous le **déclarez**. Sur un poste Windows : importer le `.cer` dans *Autorités de certification racines de confiance* (administrateur). C'est une décision **forte** : toute personne qui détient la clé privée peut alors se faire passer pour ce nom sur ce poste. Sur chaque machine, ne l'importez que si nécessaire, et pas dans le magasin de **tous** les postes OT par habitude.

Pour une **autorité locale** : importez **seulement le `.cer` de l'autorité** ; les certificats qu'elle signe sont alors reconnus. Protégez sa clé comme un secret majeur : si elle est volée, **tout ce qu'elle a signé** est compromis.

> Cette version crée l'**autorité** et les certificats **auto-signés**. La **signature d'un certificat par votre autorité** (certificat de serveur émis par l'AC locale) n'est pas encore proposée.

## Comment lire le résultat ?
| Vous voyez | Cela veut dire | Que faire |
|---|---|---|
| **Simulé** | vos choix sont valides, rien n'est écrit | décochez la simulation |
| **Appliqué** + chemins des 3 fichiers | c'est fait | sauvegardez le `.pfx` hors ligne ; donnez le `.cer` / `.pem` |
| **Erreur : Fichier déjà existant** | protection contre l'écrasement | choisissez un autre nom |
| **Erreur : Serveur TLS : indiquez au moins un nom DNS ou une adresse IP** | un serveur sans nom ne serait pas reconnu | remplissez *Noms du serveur* |
| **Erreur : mode PSS** | PSS refusé pour la signature de code, ou avec ECDSA | choisissez PKCS#1 |

## Quel risque pour la production ?
Aucun pour la création : le certificat est généré **en mémoire**, écrit **seulement** dans les fichiers que vous choisissez, **rien n'est ajouté au magasin Windows**. Le risque est dans l'usage : un `.pfx` perdu ou copié sur une machine OT donne le pouvoir de se faire passer pour ce serveur.

## Pour aller plus loin
- Signer les livrables et vérifier une bibliothèque : guide **09**.
- Pour tester qu'une connexion TLS accepte le certificat : guides **03** et **07** (tests de flux).
