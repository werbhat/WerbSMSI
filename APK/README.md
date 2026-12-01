<!-- WerbSMSI – Développé par @WerbHat -->
# Application WerbVeille Droid (Android)

Application Android de veille de vulnérabilités, à utiliser avec le module **WerbVeille** (*Collecte › Export pour téléphone*). Projet distinct de WerbSMSI : ce dossier ne fait que la mettre à disposition.

| | |
|---|---|
| Fichier | **[WerbVeilleDroid-1.0.3.apk](WerbVeilleDroid-1.0.3.apk)** (2581 Ko) |
| Version | 1.0.3 |
| Empreinte SHA-256 du fichier | `E2D6 787F 4C17 E1A8 F6B2 8FD6 F5F2 248F 6D63 4061 9A2A D223 B278 9B9B 048D 6BE0` |
| Signé par | CN=WerbHat, OU=WerbVeille Droid, C=FR |
| Empreinte SHA-256 du certificat de signature | `A650 622C AFF6 8CA2 CBC1 4128 8027 7476 9D2E 9FEA 1A7B 6B2D 93D7 27C6 A9D2 6CAF` |
| Android | 8 ou plus récent, avec un verrouillage d'écran |

## Vérifier avant d'installer

L'empreinte du fichier doit être celle ci-dessus (Windows : `certutil -hashfile WerbVeilleDroid-1.0.3.apk SHA256` ; Git Bash : `sha256sum WerbVeilleDroid-1.0.3.apk`), et l'empreinte du certificat de signature doit être la même d'une version à l'autre : une autre empreinte signifie une application qui ne vient pas de vous.

## Installer

1. Copier `WerbVeilleDroid-1.0.3.apk` sur le téléphone (ou, par câble USB : `adb install WerbVeilleDroid-1.0.3.apk`).
2. L'ouvrir et autoriser *Installer des applications inconnues* pour l'application qui l'ouvre. Une ancienne version signée par une autre clé doit d'abord être désinstallée.
3. Suivre le guide **« WerbVeille Droid : la veille sur téléphone »** (WerbVeille › ❓ Aide) : certificat du téléphone, clé d'émetteur, export, import.

Avant tout usage sur un parc réel : validation du RSSI.

*Mis à disposition le 2026-12-01 par `WerbVeilleDroid/outils/publier_apk.sh`.*
