# Valider une liaison : ce qui doit passer passe-t-il, ce qui doit être bloqué est-il bloqué ?

## À quoi ça sert ?
Un test isolé répond à « est-ce que ça répond ? ». Le **test de liaison** répond à la vraie question : « le réseau se comporte-t-il **comme prévu** ? ». Vous décrivez ce que vous **attendez** (Modbus ouvert, Telnet fermé, NTP joignable…), l'outil teste chaque liaison vers une cible et affiche **Conforme / Non conforme**, avec un score dans le rapport.

Deux usages typiques :
- **Valider un câblage, un VLAN ou une règle de pare-feu** : « ces flux doivent passer ».
- **Vérifier une segmentation** : « ces services d'administration ne doivent **pas** être joignables depuis ici ».

## Les résultats attendus
| Attendu (`expect`) | Conforme quand… |
|---|---|
| `open` | le service répond **et** est reconnu (le bon protocole) |
| `closed` | la connexion est **refusée** (la machine répond, mais aucun service n'écoute) |
| `filtered` | **aucune réponse** (un pare-feu jette les paquets) |
| `unreachable` | refusé **ou** filtré : « je ne dois pas pouvoir l'atteindre », sans m'importer comment |

> `closed` et `filtered` ne disent pas la même chose : « refusé » signifie que la cible a répondu (elle est joignable, le service est absent) ; « filtré » signifie que quelque chose bloque en chemin. Pour un contrôle de segmentation, `unreachable` est presque toujours le bon choix.

## Profils fournis
| Profil | Usage |
|---|---|
| `dockprotosim` | Les services du simulateur DockProtoSim, avec leurs ports par défaut (Modbus 5020, S7 102, OPC UA 4840, NTP 123, web 8080/8443, SSH 2222…). Voir plus bas. |
| `segmentation-ot` | Services d'administration ou obsolètes (Telnet, FTP, RDP, VNC, SMB, RPC, WinRM, HTTP) qui ne doivent **pas** être joignables vers la cible |

Liste : `.\WerbOTHarden.ps1 -Mode Net -NetTool link -Links list`

## Comment faire ?
**Interface** : menu *Test de liaison* → renseigner **CIBLE** (IP de la machine à tester) et **LIAISONS** (nom de profil ou chemin d'un fichier `.json`) → ▶ Exécuter. Compter jusqu'à 3 s par liaison : la fenêtre peut sembler figée quelques instants.

**Ligne de commande**
```powershell
.\WerbOTHarden.ps1 -Mode Net -NetTool link -Target 10.0.0.50 -Links dockprotosim
.\WerbOTHarden.ps1 -Mode Net -NetTool link -Target 10.0.0.50 -Links segmentation-ot -ReportPath .\segmentation   # rapport HTML + JSON + CSV
.\WerbOTHarden.ps1 -Mode Net -NetTool link -Target 10.0.0.50 -Links .\mes-liaisons.json
```

## Écrire vos propres liaisons
> L'**éditeur intégré** (⚙ Paramètres → *Bibliothèque de politiques* → *Nouveau…* → *jeu de liaisons*) permet de les créer par formulaire, sans écrire de JSON : [guide 08](08-bibliotheques-de-politiques.md). La suite décrit le format du fichier.
Un petit fichier JSON (modèle complet : `policies\schema\links.schema.json`) :
```json
{
  "schema_version": 1,
  "name": "ligne-3",
  "description": "Automate ligne 3 depuis le poste de supervision",
  "links": [
    { "id": "L3-MODBUS", "title": "Modbus automate", "check": "modbus", "port": 502, "expect": "open" },
    { "id": "L3-TELNET", "title": "Telnet",          "check": "tcp",    "port": 23,  "expect": "unreachable", "severity": "high" }
  ]
}
```
- `check` : `tcp`, `ping`, `modbus`, `s7`, `enip`, `opcua`, `iec104`, `ntp`, `http`, `tls`, `banner`. Les contrôles de protocole vérifient que **le bon protocole** répond (voir le [guide 04](04-protocoles-industriels.md)) ; `tcp` vérifie seulement qu'une connexion s'établit.
- `port` : obligatoire pour `tcp`, facultatif pour les protocoles (port par défaut), interdit pour `ping`.
- 64 liaisons maximum. Le fichier est **vérifié** avant tout test : un champ inconnu, un identifiant en double ou un port invalide le fait refuser en entier.
- Le fichier est de la **donnée** : il n'est jamais exécuté.

## Valider avec le simulateur DockProtoSim
DockProtoSim (projet voisin) démarre des services de test sur une machine **de labo** (jamais sur une machine de production).
1. Sur la machine de labo : démarrer les services voulus, par exemple `dockprotosim up modbus s7comm opc-ua ntp web`.
2. Depuis le poste qui exécute WerbOTHarden : lancer le profil `dockprotosim` vers l'IP de la machine de labo.
3. Les services démarrés doivent être **Conformes**. Les autres apparaissent **Non conformes** : normal s'ils ne sont pas lancés. Pour ne tester que ceux que vous avez démarrés, copiez le profil et ne gardez que ces lignes.
4. Pour vérifier une règle de pare-feu : bloquez un port, relancez ; la liaison passe en *filtré* ou *refusé*. Ajoutez une ligne `"expect": "unreachable"` pour en faire un test de conformité.
5. **Arrêtez le simulateur** à la fin : il expose des services modifiables.

Sous Windows, le port 123 (NTP) est déjà pris par le service Heure de Windows et le port 445 (SMB) par Windows : ces liaisons ne seront pas conformes sur un hôte Windows ; retirez-les du fichier.

## Comment lire le résultat ?
| Vous voyez | Cela veut dire |
|---|---|
| **Conforme** | Le constaté correspond à l'attendu |
| **Non conforme** : *refusé* alors que `open` attendu | La machine répond mais le service n'est pas démarré, ou mauvais port |
| **Non conforme** : *filtré* alors que `open` attendu | Un pare-feu, une route ou un VLAN bloque le flux |
| **Non conforme** : *ouvert* alors que `unreachable` attendu | **Le port est accessible alors qu'il ne devrait pas** : défaut de segmentation, à traiter |
| **Non conforme** : *répond, mais ce n'est pas ce protocole* | Un autre service écoute sur ce port |
| **Erreur** | Le test n'a pas pu s'exécuter (nom de cible invalide, par exemple) |

## Risque pour la production
Comme les autres tests actifs : quelques paquets par liaison, une connexion courte, **jamais d'écriture**. Évitez de lancer `segmentation-ot` ou un profil industriel vers un équipement de production sans l'accord de l'exploitant.

## Pour aller plus loin
[03 Tests réseau](03-tests-reseau.md) · [04 Protocoles industriels](04-protocoles-industriels.md) · [05 Protocoles IT](05-protocoles-it.md)
