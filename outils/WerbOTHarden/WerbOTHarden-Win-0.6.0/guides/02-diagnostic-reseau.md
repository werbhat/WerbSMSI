# Diagnostic réseau : l'état du réseau de cette machine

## À quoi ça sert ?
Répondre à « comment cette machine est-elle connectée ? » : quelle adresse, quelles routes, quels ports ouverts, quelles connexions en cours. **Aucun paquet n'est envoyé vers le réseau** : l'outil lit seulement l'état local. Aucun fichier n'est écrit.

## Quand l'utiliser ?
- Avant de configurer quoi que ce soit (photographie de départ).
- Pour trouver pourquoi « ça ne communique pas » (mauvaise passerelle, carte déconnectée…).
- Pour vérifier la surface d'attaque : quels ports écoute ce poste ?

## Les outils
| Outil | Question à laquelle il répond |
|---|---|
| Configuration IP | Quelle adresse, masque, passerelle, DNS, DHCP ou statique ? |
| Statistiques des interfaces | La carte est-elle active ? Y a-t-il des erreurs (câble, switch) ? |
| Connexions TCP établies | Avec qui ce poste parle-t-il, via quel programme ? |
| Ports TCP en écoute | Quels services sont accessibles depuis le réseau ? |
| Table ARP | Quels équipements voisins ai-je vus (IP ↔ MAC) ? |
| Table de routage IPv4 | Par où part le trafic vers chaque réseau ? |
| Cache DNS client | Quels noms ont été résolus récemment ? |
| Proxy WinHTTP | Un proxy est-il configuré pour le système ? |
| Profil réseau | Le réseau est-il classé Public, Privé ou Domaine (règles du pare-feu) ? |
| Synchronisation horaire | W32Time est-il synchronisé, sur quelle source, à quelle strate ? |

## Comment faire ?
**Interface** : menu *Diagnostic réseau* → outil → ▶ Exécuter. Le champ INTERFACE (facultatif) filtre sur une carte, par exemple `Ethernet`.
**Ligne de commande** :
```powershell
.\WerbOTHarden.ps1 -Mode Net -NetTool list        # catalogue
.\WerbOTHarden.ps1 -Mode Net -NetTool listen      # ports en écoute
.\WerbOTHarden.ps1 -Mode Net -NetTool ipcfg -Interface Ethernet
```

## Comment lire le résultat ?
- **Ports en écoute** : `0.0.0.0` ou `::` = accessible depuis tout le réseau ; `127.0.0.1` = local seulement. Un port que vous ne reconnaissez pas, avec un processus inconnu, mérite une question à l'exploitant.
- **Processus « inconnu »** : relancez en administrateur.
- **Connexions établies vers Internet** sur une machine OT isolée : anormal, à signaler.
- **Erreurs / rejets** non nuls et qui augmentent : câble, switch, ou duplex à vérifier.
- **« Ignoré »** : cette information n'existe pas sur cette version de Windows (par exemple Windows 7).

## Risque pour la production
Aucun : lecture seule, locale. Seule limite : certaines informations demandent les droits administrateur.

## Pour aller plus loin
[03 Tests réseau](03-tests-reseau.md)
