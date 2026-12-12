# Guides du novice — WerbOTHarden

> Développé par @WerbHat

## Le concept
Chaque **section du menu** de WerbOTHarden a un **guide** : un court fichier Markdown qui répond à cinq questions simples.

1. **À quoi ça sert ?** (le besoin, en une phrase)
2. **Quand l'utiliser ?** (et quand ne surtout pas le faire)
3. **Comment faire ?** (pas à pas : interface graphique, puis ligne de commande)
4. **Comment lire le résultat ?** (ce que signifie chaque réponse)
5. **Quel risque pour la production ?** (impact OT, précautions, retour arrière)

Le guide d'une section s'ouvre depuis l'interface avec le bouton **« ? Guide »** (affichage dans la zone de sortie) ou en ligne de commande :

```powershell
.\WerbOTHarden.ps1 -Mode Guide                          # liste des guides
.\WerbOTHarden.ps1 -Mode Guide -GuideName 03-tests-reseau
```

Les guides sont **en lecture seule** : rien n'est écrit sur le disque, rien n'est exécuté (le contenu est affiché comme du texte). Ils sont livrés dans le dossier `guides/` du paquet.

## Index
| N° | Guide | Pour qui / pour quoi |
|---|---|---|
| 01 | [Premiers pas](01-premiers-pas.md) | Découvrir l'outil sans rien casser : simulation, audit, rapport, zéro trace |
| 02 | [Diagnostic réseau](02-diagnostic-reseau.md) | « Dans quel état est le réseau de cette machine ? » (lecture seule, local) |
| 03 | [Tests réseau](03-tests-reseau.md) | « Est-ce que je joins cet équipement ? » (ping, port, route, DNS) |
| 04 | [Protocoles industriels](04-protocoles-industriels.md) | « Cet automate répond-il vraiment en Modbus / S7 / EtherNet/IP / OPC UA / IEC 104 ? » |
| 05 | [Protocoles IT](05-protocoles-it.md) | Vérifier NTP, un WSUS, un certificat TLS, un service SSH |
| 06 | [Adresse IP et retour arrière](06-adresse-ip-et-rollback.md) | Changer l'IP d'une carte sans se couper du monde |
| 07 | [Valider une liaison](07-valider-une-liaison.md) | « Ce qui doit passer passe-t-il, ce qui doit être bloqué l'est-il ? » (attendu vs constaté, simulateur DockProtoSim) |
| 08 | [Bibliothèques de politiques](08-bibliotheques-de-politiques.md) | Lister, créer et corriger politiques et liaisons avec l'éditeur à formulaires (sans écrire de JSON) |
| 09 | [Signature et confiance](09-signature-et-confiance.md) | Prouver qu'un script ou une bibliothèque n'a pas été modifié : certificat auto-signé, signer, vérifier, mode strict |
| 10 | [Politiques de durcissement](10-politiques-de-durcissement.md) | Comprendre une politique, les profils, l'exemple USB (interdire / autoriser), les versions de Windows, les références ANSSI et IEC 62443 |
| 11 | [Diagnostic système et mises à jour](11-diagnostic-systeme.md) | État des mises à jour, modes Manual / Notify / WSUS, ce qui démarre tout seul, et le bouton « Comprendre » |
| 12 | [Programmes au démarrage](12-programmes-au-demarrage.md) | Ajouter ou retirer un programme lancé à l'ouverture de session, contrôles, retour arrière |
| 15 | [Inventaire de la machine](15-inventaire-de-la-machine.md) | Relevé complet (système, matériel, réseau, applications, comptes, durcissement) enregistrable en JSON pour WerbExploitation, sans clé de licence |
| 14 | [Pare-feu Windows](14-pare-feu-windows.md) | Profils (activation, entrant / sortant par défaut) et règles (ajouter, retirer, activer / désactiver), garde-fous, retour arrière |
| 13 | [Comptes, protection du poste, persistance](13-comptes-et-protection-du-poste.md) | Administrateurs, comptes, journal de sécurité, antivirus, BitLocker, certificats, tâches et services : lire les constats |

## Écrire un nouveau guide
1. Copier [_MODELE.md](_MODELE.md) vers `NN-nom-court.md` (NN = numéro suivant, nom en minuscules sans accent).
2. Première ligne : `# Titre` (elle sert de libellé dans la liste).
3. Écrire pour quelqu'un qui découvre le sujet : phrases courtes, pas de jargon non expliqué, un exemple concret.
4. Rattacher le guide à sa section : propriété `Guide = 'NN-nom-court'` dans `Get-OTHMenu` (`src/windows/Gui.ps1`).
5. Tout nouvel outil qui émet du trafic ou modifie la machine **doit** avoir son guide (règle de revue, voir `docs/SECURITE.md`).
