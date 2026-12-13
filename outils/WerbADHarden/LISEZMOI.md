<!-- WerbADHarden – Développé par @WerbHat -->
# WerbADHarden 0.1.0 : livrable

Outil compagnon **autonome** de WerbSMSI (annuaire Active Directory : audit, administration encadrée, catalogue et sauvegardes de GPO ; PowerShell 5.1 et RSAT, hors ligne). Il fonctionne sans WerbSMSI ; le seul lien est un contrat de données (`schemas/`).

Livrable signé : le script et le manifeste des politiques portent une signature vérifiable (menu Signature de l'outil).

| | |
|---|---|
| Fichier | `WerbADHarden-Win-0.1.0.zip` |
| SHA-256 | `6580b7136b708f993963bec93116673c8bc190b238a3604b03a0cdd160c701fb` |
| Publié le | 2026-12-13 |

## Vérifier l'empreinte

```powershell
(Get-FileHash .\WerbADHarden-Win-0.1.0.zip -Algorithm SHA256).Hash.ToLower()
# à comparer avec la ligne de SHA256SUMS et avec l'empreinte affichée dans le portail WerbSMSI (Outils › Outils compagnons)
```

Une seule version est conservée ici : la plus récente. Historique : `CHANGELOG.md`.
