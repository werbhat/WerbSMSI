# Comptes, protection du poste, persistance : voir avant de décider

## À quoi ça sert ?
Avant de durcir une machine, il faut **voir** : qui peut l'administrer, comment les comptes sont protégés, si elle est protégée contre les codes malveillants, si ses données sont chiffrées, ce qui s'y lance tout seul. Ces outils sont tous en **lecture seule** : ils ne modifient rien, n'envoient rien sur le réseau, et n'affichent **aucun secret** (ni mot de passe, ni clé de récupération BitLocker).

Dans le menu, ils sont rangés dans la famille **VOIR** (symbole ◇ vert) :
- **Comptes et accès** : administrateurs locaux, comptes locaux, politique de mot de passe, journal de sécurité.
- **Protection du poste** : antivirus et Defender, BitLocker, certificats, état des mises à jour.
- **Démarrage et persistance** : démarrage automatique, tâches planifiées hors Microsoft, services automatiques arrêtés.

## Quand l'utiliser ? Quand l'éviter ?
- Utilisez-les **avant** d'appliquer des politiques de durcissement, pour savoir où vous en êtes, et **après**, pour vérifier.
- Pour le journal de sécurité et BitLocker, lancez l'outil en **administrateur** : sinon il répond « droits administrateur requis » (c'est normal, ce n'est pas une erreur).
- Ne tirez pas de conclusion d'une seule ligne orange : c'est un **constat à examiner**, pas un verdict. Beaucoup de machines OT ont des choix assumés (mot de passe qui n'expire pas, pas de chiffrement de disque).

## Comment faire ?
**Interface graphique**
1. Menu de gauche → **VOIR** → la section voulue → l'action.
2. **ℹ Comprendre** montre la commande exacte utilisée et son équivalent à taper soi-même.
3. **▶ Exécuter** (aucune simulation nécessaire : lecture seule), puis **Enregistrer le rapport…** si vous voulez en garder une trace.

**Ligne de commande**
```powershell
.\WerbOTHarden.ps1 -Mode Sys -SysTool list          # liste des diagnostics
.\WerbOTHarden.ps1 -Mode Sys -SysTool admins
.\WerbOTHarden.ps1 -Mode Sys -SysTool seclog -ReportPath C:\Rapports\securite
```

## Comment lire le résultat ?
| Outil | Vous voyez | Cela veut dire | Que faire |
|---|---|---|---|
| Administrateurs locaux | plus de 3 membres (orange) | beaucoup de comptes ont tous les droits | retirer ceux qui n'en ont pas besoin, garder des comptes nominatifs |
| Comptes locaux | « actif SANS mot de passe requis » (orange) | n'importe qui peut ouvrir une session | exiger un mot de passe ou désactiver le compte |
| Comptes locaux | « le mot de passe n'expire jamais » | fréquent en OT | acceptable si le mot de passe est long, unique et rangé dans un coffre |
| Politique de mot de passe | longueur minimale 0 | aucune exigence | voir les politiques de durcissement et la politique du site |
| Journal de sécurité | **JOURNAL EFFACÉ** (1102) | quelqu'un a vidé le journal : signe classique d'intrusion | à expliquer ; vérifier qui, quand, pourquoi |
| Journal de sécurité | beaucoup d'échecs de connexion (4625) | mots de passe devinés, ou compte de service mal configuré | repérer la source ; verrouillage de compte |
| Antivirus et Defender | temps réel inactif | pas de protection en continu | documenter le dispositif de remplacement (liste blanche, station de décontamination) |
| BitLocker | protection désactivée | disque non chiffré | choix à assumer : un poste OT qui démarre sans intervention n'est pas toujours chiffré |
| Certificats | EXPIRÉ (orange) | un certificat de la machine n'est plus valable | le renouveler (WerbExploitation suit leurs échéances) |
| Tâches planifiées hors Microsoft | une tâche inconnue | peut être légitime ou une persistance | vérifier l'éditeur et l'emplacement du programme |
| Services automatiques arrêtés | code de sortie ≠ 0 | un service a échoué | consulter le journal ; certains services à démarrage différé s'arrêtent normalement |

## Quel risque pour la production ?
Aucun : lecture seule, quelques requêtes locales (WMI, journaux, magasin de certificats). L'outil n'ouvre aucune connexion réseau et ne lance aucun programme. Les valeurs affichées sont assainies et le nombre de lignes plafonné.

## Pour aller plus loin
- Ajouter ou retirer un programme au démarrage : guide **12**.
- Voir ce qui démarre déjà tout seul : guide **11**.
- Appliquer des politiques de durcissement : guide **10**.
