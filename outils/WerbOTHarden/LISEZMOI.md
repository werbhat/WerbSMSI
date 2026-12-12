<!-- WerbOTHarden – Développé par @WerbHat -->
# WerbOTHarden 0.6.0 : livrable

Outil compagnon **autonome** de WerbSMSI (durcissement de machines OT isolées, PowerShell, hors ligne). Il fonctionne sans WerbSMSI ; le seul lien est un contrat de données (`schemas/`).

Livrable signé : le script et le manifeste des politiques portent une signature vérifiable (menu Signature de l'outil).

| | |
|---|---|
| Fichier | `WerbOTHarden-Win-0.6.0.zip` |
| SHA-256 | `72382f03927d3bf68c247786bdfc1c6f26777cba86a9536d1e382aff06029e44` |
| Publié le | 2026-12-12 |

## Vérifier l'empreinte

```powershell
(Get-FileHash .\WerbOTHarden-Win-0.6.0.zip -Algorithm SHA256).Hash.ToLower()
# à comparer avec la ligne de SHA256SUMS et avec l'empreinte affichée dans le portail WerbSMSI (Outils › Outils compagnons)
```

Une seule version est conservée ici : la plus récente. Historique : `CHANGELOG.md`.
