# Politiques de durcissement : comprendre, choisir, adapter

## À quoi ça sert ?
Une **politique** est une règle de sécurité précise et vérifiable, par exemple « les clés USB ne peuvent plus lancer de programmes ». WerbOTHarden **compare** l'état de la machine à ces règles (audit), vous montre les écarts, et, si vous le décidez, les **corrige** avec sauvegarde et retour arrière. Les politiques sont des **fichiers JSON** (des données, jamais du code) dans le dossier `policies\windows`.

## Ce que dit une politique
| Champ | Signification |
|---|---|
| **Identifiant** | `WIN-USB-001` : domaine (USB, NET, ACC, SYS, RDP, LOG, SVC, AUT) et numéro |
| **Sévérité** | Gravité du risque corrigé : low, medium, high |
| **Impact OT** | Risque **pour la production** si on l'applique : none, low, medium, **high** |
| **Profils** | À partir de quel niveau elle s'applique : *safe*, *standard*, *strict* |
| **Périmètre** (`applies_to`) | Versions de Windows concernées (voir plus bas) |
| **Références** | Exigences couvertes : ANSSI et IEC 62443 (voir plus bas) |

## Les trois profils
- **safe** : changements minimaux, quasi sans risque pour la production.
- **standard** : le niveau recommandé ; impact OT faible à moyen, à tester.
- **strict** : durcissement maximal ; certaines politiques ont un impact OT **élevé** (lisez-les une par une).

## Exemple : les supports USB, « interdire ou autoriser »
Par défaut Windows **autorise** les supports amovibles. Le fichier `usb-storage.json` propose trois niveaux, du plus léger au plus strict :

| Politique | Effet | Profil | Impact OT |
|---|---|---|---|
| `WIN-USB-001` | **Exécution de programmes interdite** depuis un disque amovible (données lisibles et modifiables) | standard, strict | moyen |
| `WIN-USB-002` | **Écriture interdite** : lecture seule | strict | moyen |
| `WIN-USB-003` | **Tout accès interdit** (clés, disques, CD/DVD, appareils portables ; claviers et souris non concernés) | strict | **élevé** |

- **Interdire** = choisir un profil qui inclut ces politiques (ou lancer le profil *strict*).
- **Autoriser** = **ne pas** les appliquer. Si elles l'ont été, **« Annuler la dernière session »** (menu *Maintenance*) remet l'état d'origine.
- Un site qui veut un autre mélange (par exemple *lecture seule* mais pas *tout interdit*) le fera par une bibliothèque de site, ou par la sélection politique par politique prévue dans une prochaine version (voir la feuille de route).
- Position de l'ANSSI : **ne pas interdire absolument, mais maîtriser l'usage** (mesure 15 du guide d'hygiène) ; et, pour les systèmes industriels, limiter les médias amovibles (R174), interdire les périphériques non vérifiés (R177) et désactiver les ports (R178) selon la classe du système.

## Faut-il distinguer les versions de Windows ? Oui.
Une clé de registre n'existe pas partout (la télémétrie `DiagTrack` n'existe qu'à partir de Windows 10, les règles USB depuis Vista). Appliquer une politique à une version qui ne la gère pas est **inutile ou trompeur**. Chaque politique peut donc déclarer son **périmètre** :

```json
"applies_to": { "min_build": 10240, "product_types": ["workstation"] }
```
- `min_build` / `max_build` : numéro de build Windows (inclus). Repères : 7601 = Windows 7 SP1 / Server 2008 R2 ; 9200 = Server 2012 ; 9600 = 8.1 / Server 2012 R2 ; 10240 = Windows 10 ; 14393 = LTSC 2016 / Server 2016 ; 17763 = LTSC 2019 / Server 2019 ; 20348 = Server 2022 ; 22000 et plus = Windows 11.
- `product_types` : `workstation` (poste) ou `server` (serveur, contrôleur de domaine).
- Hors périmètre, la politique apparaît **« Ignoré : non applicable à cette version de Windows »** avec la raison (par exemple *build 7601 < 10240 requis*). Elle n'est ni appliquée ni comptée comme un écart.
- De même, un **service absent** de la machine est « Ignoré » et non plus une erreur.

## Les références : ANSSI et IEC 62443
Chaque politique indique les exigences qu'elle aide à couvrir, au format :
- `ANSSI-PA-108 R178 (C2)` : recommandation **R178** du guide ANSSI *La cybersécurité des systèmes industriels : mesures détaillées* (v2.0), applicable à partir de la **classe C2** ;
- `ANSSI hygiène M15` : mesure 15 du *guide d'hygiène informatique* (42 mesures) ;
- `IEC 62443-3-3 SR 2.3` : exigence du système (ici : contrôle des équipements portables et mobiles) ; `IEC TR 62443-2-3` pour la gestion des correctifs.

Ces références servent à répondre à « quelle exigence ce contrôle couvre-t-il ? » dans un audit. Elles sont reprises du référentiel WerbReferentiels ; **le texte officiel des guides fait foi** en cas de doute.

## Les politiques fournies (aperçu)
| Thème | Exemples |
|---|---|
| Exécution automatique | AutoRun et autorun.inf désactivés |
| Supports amovibles (USB) | exécution / écriture / tout accès interdits |
| Réseau | SMB1 et LLMNR désactivés, signature SMB, routage source et redirections ICMP bloqués |
| Comptes et authentification | énumération anonyme restreinte, WDigest, NTLMv2 uniquement |
| Système | UAC, installation avec privilèges élevés interdite, Windows Script Host, assistance à distance |
| Accès distant | Bureau à distance : NLA obligatoire, ou désactivé |
| Journaux | tailles des journaux Sécurité, Système, Application |
| Services inutiles | Registre à distance, SSDP, UPnP, spouleur d'impression, télémétrie, Bluetooth |
| Mises à jour | Windows Update manuel (module dédié) |

## Comment procéder sans casser la production
1. **Auditer d'abord** (rien n'est modifié) et lire les politiques **« Non conforme »** avec leur impact OT.
2. Tester sur une **copie** du poste (machine virtuelle avec instantané) pour toute politique d'impact **moyen ou élevé**.
3. Appliquer en **simulation**, puis pour de bon, **en fenêtre de maintenance**, avec un accès console.
4. En cas de problème : **Annuler la dernière session**.

## Écrire une politique
**Le plus simple : l'éditeur intégré** (⚙ Paramètres → *Bibliothèque de politiques* → *Nouveau…* ou *Modifier…*) : formulaires, contrôle en direct, enregistrement sécurisé ; voir le [guide 08](08-bibliotheques-de-politiques.md). À la main : copier une politique existante, changer l'identifiant (`WIN-<DOMAINE>-<NNN>`, unique), le titre, la cible et l'impact ; renseigner `references` et, si besoin, `applies_to`. Le fichier est **vérifié** au chargement : clé de registre hors `HKLM\SOFTWARE` et `HKLM\SYSTEM`, champ inconnu ou valeur invalide = refus. Le format est décrit dans `policies\schema\policy.schema.json`.

## Pour aller plus loin
[01 Premiers pas](01-premiers-pas.md) · [09 Signature et confiance](09-signature-et-confiance.md)
