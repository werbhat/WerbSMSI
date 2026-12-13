<!-- WerbOTHarden – Développé par @WerbHat -->
# WerbOTHarden 0.8.1 : livrable

Outil compagnon **autonome** de WerbSMSI (durcissement de machines OT isolées, PowerShell, hors ligne). Il fonctionne sans WerbSMSI ; le seul lien est un contrat de données (`schemas/`).

Livrable signé : le script et le manifeste des politiques portent une signature vérifiable (menu Signature de l'outil).

| | |
|---|---|
| Fichier | `WerbOTHarden-Win-0.8.1.zip` |
| SHA-256 | `caa4635908f02fae5f163311a4c963b833ac517fa14ed98107492040dda5fb7c` |
| Publié le | 2026-12-13 |

## Vérifier l'empreinte

```powershell
(Get-FileHash .\WerbOTHarden-Win-0.8.1.zip -Algorithm SHA256).Hash.ToLower()
# à comparer avec la ligne de SHA256SUMS et avec l'empreinte affichée dans le portail WerbSMSI (Outils › Outils compagnons)
```

Une seule version est conservée ici : la plus récente. Historique : `CHANGELOG.md`.
