# Premiers pas : découvrir WerbOTHarden sans rien casser

## À quoi ça sert ?
WerbOTHarden regarde l'état d'une machine isolée (usine, poste d'automaticien, serveur sans Active Directory), la configure (DNS, heure, mises à jour) et la durcit, **avec un rapport** et **un retour arrière**.

## Les trois règles à connaître
1. **Rien n'est modifié par défaut.** Un audit ne change rien. La case **« Simulation »** est cochée au démarrage : elle montre ce qui *serait* fait.
2. **Tout est réversible** (sauf mention contraire). Chaque modification sauvegarde l'ancienne valeur ; « Annuler la dernière session » (menu *Maintenance*) restaure.
3. **Zéro trace.** L'outil ne laisse aucun fichier sans que vous le demandiez. Seules exceptions, uniquement après une *vraie* modification : un journal et la sauvegarde de retour arrière dans `%ProgramData%\OTHarden`. « Effacer les traces locales » les supprime.

## Votre première session (10 minutes)
1. Lancez `WerbOTHarden.ps1` (clic droit → *Exécuter avec PowerShell*, de préférence en administrateur).
2. Menu **Audit → Audit complet** → ▶ Exécuter. Lisez le résultat dans la zone noire.
3. Cliquez **Enregistrer le rapport…** si vous voulez en garder un (HTML + JSON + CSV, à l'endroit de votre choix). **Ouvrir le rapport** crée seulement un fichier temporaire supprimé à la fermeture.
4. Explorez **Diagnostic réseau** : tout y est en lecture seule. Le bouton **ℹ Comprendre** explique n'importe quelle action **avant** de l'exécuter (commandes utilisées, trame envoyée, ce qui serait modifié). Les réglages qui ne dépendent pas d'une action (profil de durcissement, dossier de bibliothèque, mode de confiance, signature) sont dans le bouton **⚙ Paramètres**, pas dans le menu.
5. Pour modifier quelque chose : choisissez l'action, laissez « Simulation » cochée, vérifiez ce qui serait fait, puis décochez et recommencez.

## Lire le résultat
| Statut | Signification |
|---|---|
| Conforme | L'état actuel correspond à la cible |
| Non conforme | Écart constaté (rien n'a été modifié en audit) |
| Simulé | Serait appliqué, mais la simulation est active |
| Appliqué | Modifié et vérifié |
| Info | Simple constat, sans cible |
| Ignoré | Non applicable ici (ex. fonction absente de cette version de Windows) |
| Erreur | Échec : lire la ligne « ! » qui explique |

## Risque pour la production
Pour toute action marquée *impact OT élevé* (adresse IP, blocage des mises à jour…), faites-la hors production ou en fenêtre de maintenance, après un test en machine virtuelle si possible.

## Pour aller plus loin
[02 Diagnostic réseau](02-diagnostic-reseau.md) · [06 Adresse IP et retour arrière](06-adresse-ip-et-rollback.md)
