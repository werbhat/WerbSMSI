# Scénario de la vidéo « WerbSMSI de A à Z » (30 min)

Version 0.1 du scénario, à valider avant toute capture. Rien n'est encore filmé.

## 1. Objectif

Présenter WerbSMSI en simulant une vraie navigation sur tout l'environnement, du portail aux 17 modules. La vidéo sert aussi de **guide d'usage complet** : chaque séquence correspond à un chapitre cliquable et à un guide écrit du portail ou du module.

Public : un RSSI ou un responsable SI qui découvre l'outil (niveau 🌱 Découverte), avec des repères pour aller plus loin (🧭 Pratique, 🛡️ Expert).

## 2. Fil rouge

Un groupe fictif, **« Groupe Démo »**, avec 2 sites (siège et usine). Le spectateur suit la mise en place d'un SMSI :
**cadrer → inventorier → analyser les risques → se mettre en conformité → exploiter → tester → maintenir**.

Toutes les données sont fictives (base DEMO des modules). Aucun vrai nom, domaine ou adresse IP.

## 3. Méthode de production

- **Capture automatisée** : un script Playwright (Edge) rejoue chaque séquence dans les vraies applications et enregistre la vidéo, avec un curseur visible et des pauses lisibles. La navigation est donc identique à chaque prise et refaisable à chaque nouvelle version.
- **Voix off** : texte ci-dessous, enregistré par toi ou en synthèse vocale.
- **Habillage** : titre de chapitre, encadrés de niveau (🌱 🧭 🛡️), sous-titres français.
- **Sorties** : une vidéo de 30 min avec chapitres, plus un découpage par module (1 à 3 min) à poser dans WerbAcademie.
- **Contrainte** : la vidéo ne peut pas être embarquée dans les modules (fichiers de 16 Mo maximum). Elle reste un fichier à côté ou un lien.

## 4. Déroulé minuté

| # | Durée | Séquence | Cumul |
|---|-------|----------|-------|
| 1 | 1:30 | Accroche et fil rouge | 1:30 |
| 2 | 3:30 | Portail : premiers pas et création de l'espace | 5:00 |
| 3 | 2:00 | Tableau de bord GRC et guides à niveaux | 7:00 |
| 4 | 2:30 | Gouvernance et Référentiels | 9:30 |
| 5 | 2:30 | Risques : WerbEBIOS | 12:00 |
| 6 | 3:00 | Inventaires : WerbMap, WerbAssets, WerbCartoSI | 15:00 |
| 7 | 3:00 | Exploitation : WerbExploitation | 18:00 |
| 8 | 2:30 | Conformité : NIS2, RGPD, IEC 62443, Presta | 20:30 |
| 9 | 2:30 | Continuité et culture : PCR, CyberArcade, Académie, Veille | 23:00 |
| 10 | 2:00 | Tester et recetter : Pentest, Recette | 25:00 |
| 11 | 2:00 | Comptes, sauvegarde, thème, IA optionnelle | 27:00 |
| 12 | 2:00 | Sécuriser son espace et bonnes pratiques | 29:00 |
| 13 | 1:00 | Conclusion et prochaines étapes | 30:00 |

## 5. Séquences détaillées

### 1. Accroche et fil rouge (1:30)
- **Écran** : page d'accueil du portail, puis carte des 17 modules par famille.
- **Voix off** : « Le SMSI est un sujet vaste. WerbSMSI le découpe en modules simples, chacun dans un seul fichier, qui fonctionne sans serveur. Nous allons monter le SMSI d'un groupe fictif, de zéro à l'exploitation. »
- **À dire** : l'IA est optionnelle et éteinte par défaut ; tout fonctionne sans elle.

### 2. Portail : premiers pas (3:30)
- **Écran / actions** : « Ouvrir l'espace » → « Je commence » → bienvenue → questionnaire (8 questions, on répond lentement) → le profil proposé (Découverte, Pratique ou Expert) → fiche de parcours illustrée.
- **Création de l'espace guidée** : choix du nom, modules masqués selon le profil, **explication de l'emplacement du dossier** (pourquoi le placer hors d'un dossier partagé ouvert, droits d'accès, possibilité de le déplacer plus tard pour renforcer la sécurité).
- **Thème** : basculer clair / sombre avec le bouton en haut à gauche.
- **Voix off** : « Vous répondez à quelques questions, le portail vous propose un parcours adapté et ne montre que les modules utiles. »

### 3. Tableau de bord GRC et guides (2:00)
- **Écran / actions** : tableau de bord (indicateurs consolidés) → ouvrir le guide « Démarrer avec WerbSMSI » → montrer le sélecteur 🌱 Découverte / 🧭 Pratique / 🛡️ Expert et l'ouverture des zones « En termes simples », « Aller plus loin », « Pour les experts ».
- **Voix off** : « Chaque guide s'adapte à votre niveau. Le niveau choisi dans le portail est transmis aux modules. »

### 4. Gouvernance et Référentiels (2:30)
- **WerbReferentiels** : parcourir un référentiel (ISO 27001, NIS2), rechercher une exigence.
- **WerbGouvernance** : politique, rôles, revue de direction ; montrer le lien vers un référentiel.
- **Voix off** : « On fixe le cadre : quelles règles, quelles responsabilités, quels référentiels. »

### 5. Risques : WerbEBIOS (2:30)
- **Écran / actions** : atelier 1 (socle de sécurité, valeur métier), biens supports, barèmes et échelles fixées par le groupe, scénario stratégique, plan de traitement.
- **Voix off** : « EBIOS RM guide pas à pas l'analyse de risque. Les échelles sont définies une fois pour tout le groupe. »

### 6. Inventaires (3:00)
- **WerbMap** (1:20) : Plan IP et Table IP VLAN, statuts (Réservé, En cours, En service, Mise au rebut), coffrets, export Excel.
- **WerbAssets** (0:50) : fiche d'un switch, ports, « Brassé vers » vers un bandeau ou un autre équipement.
- **WerbCartoSI** (0:50) : cartographie du SI, liens entre applications et actifs.
- **Voix off** : « Impossible de protéger ce qu'on ne connaît pas. On inventorie réseau, équipements et applications. »

### 7. Exploitation : WerbExploitation (3:00)
- **Écran / actions** : annuaire du groupe et comptes système, fiche d'un site, **suivis** (actions de mise à jour, renouvellements de certificats, suivi des sauvegardes avec test de restauration), colonne « Dernière réalisation », Dimensionnement.
- **Voix off** : « Au quotidien, on suit ce qui expire, ce qui doit être mis à jour et ce qui est sauvegardé. »

### 8. Conformité (2:30)
- **WerbNIS2** (0:40), **WerbRGPD** (0:40), **WerbIEC62443** (0:40), **WerbPresta** (0:30) : un écran clé chacun (état de conformité, registre, niveau de sécurité industrielle, évaluation d'un prestataire).
- **Voix off** : « Un même socle, plusieurs réglementations. Les écarts remontent au tableau de bord. »

### 9. Continuité et culture (2:30)
- **WerbPCR** (0:40) : plan de continuité, scénario de crise. **WerbCyberArcade** (0:40) : jeu de sensibilisation. **WerbAcademie** (0:40) : parcours de formation. **WerbVeille** (0:30) : sources et alertes.

### 10. Tester et recetter (2:00)
- **WerbPentest** (1:00) : cadrage d'un test d'intrusion, constats. **WerbRecette** (1:00) : cahier de recette, résultat d'un test.

### 11. Comptes, sauvegarde, thème, IA (2:00)
- Comptes et droits, sauvegarde et restauration de l'espace, paramètres.
- Assistant IA : montrer qu'il est **éteint par défaut**, les 3 verrous d'activation, et qu'on peut s'en passer.

### 12. Sécuriser son espace (2:00)
- Où poser le dossier, droits d'accès, sauvegardes, déplacement ultérieur, signature des paquets et empreintes.
- Rappel des trois niveaux de lecture pour aller plus loin.

### 13. Conclusion (1:00)
- Récapitulatif du fil rouge sur la carte des modules, où trouver les guides, la prochaine étape selon le profil.

## 6. Livrables

1. Script de capture par séquence (rejouable à chaque version).
2. Texte de voix off final et sous-titres (SRT).
3. Vidéo complète avec chapitres.
4. Découpage par module pour WerbAcademie.
5. Guide écrit « Parcours complet » avec une capture par séquence, aux trois niveaux.

## 7. Points à trancher avant de commencer

1. **Voix** : toi ou synthèse vocale ?
2. **Durée** : 30 min d'un bloc, ou plutôt une série de courtes vidéos ?
3. **Fil rouge** : « Groupe Démo » te convient-il, ou un contexte plus précis (industrie, santé, collectivité) ?
4. **Diffusion** : fichier à côté du portail, ou lien vers une plateforme ?
