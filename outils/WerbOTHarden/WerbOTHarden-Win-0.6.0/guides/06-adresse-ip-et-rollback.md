# Adresse IP, DNS et retour arrière : changer la config réseau sans se couper du monde

## À quoi ça sert ?
Fixer proprement l'adresse IP, le masque et la passerelle d'une carte (au lieu du DHCP), les serveurs DNS ou le client NTP, **en pouvant revenir en arrière**.

## Quand l'utiliser ? Quand l'éviter ?
- Utilisez-le **à la console du poste** (clavier/écran), en fenêtre de maintenance.
- **N'utilisez jamais** « Adresse IP statique » depuis une session à distance (RDP, VNC…) passant par **la même carte** : la session coupera au moment de l'application.
- Évitez en production sans accord : changer une IP interrompt les communications du poste (impact OT **élevé**).

## Comment faire ?
**Interface** : menu *Réseau* → *Adresse IP statique* ; renseigner INTERFACE (nom exact de la carte, ex. `Ethernet`), IP, PREFIXE (ex. 24 = 255.255.255.0), PASSERELLE (facultative).
1. **Simulation cochée** → ▶ Exécuter : vérifier « actuel » et « attendu ».
2. Décocher la simulation → ▶ Exécuter → confirmer.
3. Tester avec *Diagnostic réseau → Configuration IP*, puis un [ping](03-tests-reseau.md) vers la passerelle.

**Ligne de commande**
```powershell
# Simulation (rien n'est modifié)
.\WerbOTHarden.ps1 -Mode Net -NetTool ipset -Interface Ethernet -IpAddress 10.0.0.20 -PrefixLength 24 -Gateway 10.0.0.1 -Execute -WhatIf
# Application réelle (administrateur, confirmation « OUI »)
.\WerbOTHarden.ps1 -Mode Net -NetTool ipset -Interface Ethernet -IpAddress 10.0.0.20 -PrefixLength 24 -Gateway 10.0.0.1 -Execute
```

## Ce que l'outil vérifie pour vous
Adresse IPv4 valide ; ni `127.x`, ni multidiffusion ; ni adresse réseau, ni adresse de diffusion ; préfixe entre 8 et 30 ; passerelle **dans le même sous-réseau** et différente de l'IP. Une valeur incorrecte est refusée avant toute modification.

## Revenir en arrière
Avant de modifier, l'outil sauvegarde la configuration précédente (DHCP, ou ancienne IP/masque/passerelle). Pour restaurer :
- Interface : menu *Maintenance* → **Annuler la dernière session**.
- Ligne de commande : `.\WerbOTHarden.ps1 -Mode Rollback` (ajouter `-WhatIf` pour simuler).

Limites : « Effacer les traces locales » supprime la sauvegarde (plus de retour arrière) ; *Vider le cache DNS* n'est pas réversible mais ne laisse aucun effet durable.

## Comment lire le résultat ?
| Statut | Signification |
|---|---|
| Simulé | Serait appliqué ; rien n'a changé |
| Appliqué | La carte porte la nouvelle configuration, vérifiée après coup |
| Erreur « Interface introuvable ou ambiguë » | Le nom ne correspond à aucune carte (voir *Diagnostic réseau → Configuration IP*) ou en désigne plusieurs |

## Risque pour la production
**Élevé** : coupure de la communication du poste le temps du changement. Prévenez l'exploitant, notez l'ancienne configuration (le rapport « avant » le fait), gardez un accès console.

## Pour aller plus loin
[01 Premiers pas](01-premiers-pas.md) · [02 Diagnostic réseau](02-diagnostic-reseau.md)
