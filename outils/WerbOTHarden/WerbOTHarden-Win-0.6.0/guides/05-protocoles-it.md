# Protocoles IT : vérifier NTP, un WSUS, un certificat, un service SSH

## À quoi ça sert ?
Valider les services d'infrastructure dont dépend une machine OT : le serveur de temps, le serveur de mises à jour, le chiffrement d'un service web, l'accès d'administration.

## Les outils
| Outil | Port par défaut | Ce qu'il fait | Besoin typique |
|---|---|---|---|
| NTP : requête d'heure | 123 (UDP) | Demande l'heure sans modifier l'horloge du poste | « Mon serveur NTP répond-il ? Est-il à l'heure ? » |
| HTTP : en-tête (HEAD) | 80 | Requête HEAD, sans proxy | « Mon WSUS (port 8530) répond-il ? » |
| TLS : certificat et protocole | 443 | Poignée de main TLS, lit le certificat | « Le certificat est-il expiré ? Le protocole est-il obsolète ? » |
| Bannière TCP | 22 | Lit ce que le service annonce, sans rien envoyer | « Quelle version de SSH / FTP / SMTP tourne ici ? » |

## Quand l'utiliser ?
- Après avoir configuré le client NTP ou le serveur de mises à jour (menus *Réseau* et *Mises à jour Windows*) : testez que la cible répond **avant** de compter dessus.
- Pour préparer une demande de renouvellement de certificat.
- Comme les autres tests actifs : uniquement au clic, sur vos équipements, avec l'accord de l'exploitant.

## Comment faire ?
```powershell
.\WerbOTHarden.ps1 -Mode Net -NetTool ntp    -Target 10.0.0.1
.\WerbOTHarden.ps1 -Mode Net -NetTool http   -Target wsus.usine.local -Port 8530
.\WerbOTHarden.ps1 -Mode Net -NetTool tls    -Target 10.0.0.9
.\WerbOTHarden.ps1 -Mode Net -NetTool banner -Target 10.0.0.9 -Port 22
```

## Comment lire le résultat ?
**NTP**
| Vous voyez | Signification |
|---|---|
| strate 1 à 4 | Serveur synchronisé et utilisable (plus la strate est petite, plus il est proche de la source) |
| strate 0 / « kiss-of-death » | Le serveur refuse le service |
| « Alarme : non synchronisé » | Ce serveur n'a lui-même pas de source fiable : ne pas l'utiliser |
| décalage > 1 s | L'heure de ce poste ou du serveur est fausse |
| aucune réponse | UDP 123 filtré, serveur absent, ou mauvaise adresse |

**HTTP** : `200` = répond ; `401/403` = répond mais demande une authentification ; `404` = répond, chemin différent (suffisant pour prouver que le service vit) ; redirection `301/302` = le service existe, il vous renvoie ailleurs.

**TLS** : regardez la ligne *protocole* (TLS 1.2 ou 1.3 attendu ; Ssl/TLS 1.0/1.1 = obsolète), le certificat (*EXPIRÉ*, *auto-signé* signalés). **La chaîne de confiance n'est volontairement pas validée** : c'est un outil de diagnostic, il lit le certificat quel qu'il soit. Aucune donnée applicative n'est envoyée.

**Bannière** : le texte annoncé par le service (ex. `SSH-2.0-OpenSSH_9.2`). « Aucune bannière » est normal pour les services qui attendent d'abord une requête (HTTP…).

## Risque pour la production
Faible : une requête ou une connexion par test. Le test NTP **ne règle pas** l'horloge : pour configurer le client NTP, utilisez *Réseau → Client NTP*.

## Pour aller plus loin
[03 Tests réseau](03-tests-reseau.md) · [04 Protocoles industriels](04-protocoles-industriels.md)
