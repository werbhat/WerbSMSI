<!-- WerbReferentiels – Développé par @WerbHat -->
# Sauvegarde des systèmes d'information — les fondamentaux (ANSSI)

Synthèse du guide *Sauvegarde des systèmes d'information : les fondamentaux* (ANSSI-BP-100, version 1.0, 18 octobre 2023, 12 pages), publié sous Licence ouverte v2. Il s'adresse aux développeurs, administrateurs, RSSI et DSI. Ses recommandations en gras dans le guide sont les plus prioritaires ; cette page en donne l'essentiel dans l'ordre du guide.

:::debutant En termes simples

La sauvegarde ne sert plus seulement à se remettre d'une panne : face aux **rançongiciels**, c'est souvent la **seule façon de reconstruire**. Les attaquants le savent : ils cherchent à **chiffrer, effacer ou rendre indisponible** la sauvegarde pour ralentir la reconstruction et augmenter leurs chances d'obtenir une rançon. Une sauvegarde qui n'est pas protégée, **hors ligne** et **testée** ne vaut pas une sauvegarde.

:::

## Sommaire

1. Les rappels utiles
2. Architecture : où placer les sauvegardes
3. Opérations : comment les exploiter
4. Protection des données
5. Virtualisation
6. Externalisation
7. Liste de contrôle
8. Les liens avec l'industrie et avec WerbSMSI

## 1. Les rappels utiles

- Une stratégie de sauvegarde tient compte de la **perte de données maximale admissible** (PDMA, ou *RPO* en anglais) et de la **durée maximale d'interruption admissible** (DMIA, ou *RTO*) définies pour les valeurs métier du système d'information.
- **Ce que la sauvegarde ne couvre pas** : un besoin de perte de données inférieure à 24 heures (préférer une **réplication**, synchrone ou asynchrone), et l'**archivage légal** qui demande parfois de garantir l'authenticité des données.
- **Quatre composants** d'une infrastructure de sauvegarde : le **catalogue** (ce qui est sauvegardé), l'**agent** installé sur les serveurs, le **serveur de sauvegarde**, le **support** (disques, bandes, disque externe).
- La stratégie fixe les **durées de rétention** (par exemple 15 jours de sauvegardes quotidiennes, 1 an de mensuelles, 5 ans d'annuelles).
- Une sauvegarde **hors ligne** est sur un support **déconnecté** de tout système d'information ; la **bande magnétique** reste le moyen le plus efficace pour cet usage.
- Un **opérateur de sauvegarde** est un **administrateur à hauts privilèges** : la confiance qu'on lui accorde, et les clauses de sécurité en cas de sous-traitance, doivent être traitées en conséquence.

## 2. Architecture : où placer les sauvegardes

- **Cloisonner** les serveurs de sauvegarde, dans le système d'information d'**administration** ou au moins une zone réseau distincte de la production.
- Faire transiter les flux de sauvegarde dans le **réseau d'administration**, dans un **sous-réseau logique dédié** (VLAN), **filtrés strictement** par un pare-feu interne ; les magasins de données ne sont accessibles que depuis les serveurs de sauvegarde ; les flux sont **à l'initiative du serveur** vers les clients.
- Prévoir **une instance de sauvegarde et un magasin de données par niveau de sensibilité** (administration, systèmes stockant des secrets comme l'annuaire ou le coffre-fort, postes).
- **Ne pas intégrer** l'infrastructure de sauvegarde à l'annuaire Windows de production : authentification **indépendante** (comptes locaux ou annuaire d'administration).
- Si une infrastructure obsolète doit être conservée, la maintenir **hors ligne** et ne la reconnecter que depuis un réseau déconnecté ou cloisonné.
- **Journaliser** les actions sur l'infrastructure de sauvegarde, et les centraliser.

## 3. Opérations : comment les exploiter

- Appliquer la règle **3-2-1** : **3** copies, sur **2** supports différents, dont **1 hors ligne**. Une sauvegarde hors ligne (ou à défaut hors site, sous conditions) est **indispensable**, même moins fréquente.
- Les opérations de sauvegarde sont des **opérations d'administration** : comptes d'administrateur **dédiés et nominatifs**, **rôles séparés** (exploitation courante ; administration avancée de la stratégie et de la configuration), comptes techniques à privilèges réduits et secrets renouvelés.
- **Ne pas laisser les utilisateurs lancer eux-mêmes** une sauvegarde ou une restauration (risque d'accès illégitime et d'élévation de privilèges) ; **désactiver la restauration croisée** par défaut.
- **Tenir à jour** tous les composants et suivre les alertes de l'éditeur.
- **Contrôler chaque sauvegarde** avec une liste de vérifications pour repérer un comportement inhabituel (volume incohérent, lenteurs, modification des politiques).
- **Tester** régulièrement les sauvegardes et **rédiger puis exercer** une procédure de restauration, avec un **ordre de reconstruction** (dépendances DNS, NTP, annuaire, criticité des applications, durée de restauration, mode de restauration).
- En cas d'incident, la mesure prioritaire est d'**isoler l'infrastructure de sauvegarde** : prévoir un mode « **bouton rouge** » (script automatisé, déconnexion d'un commutateur).
- **Sauvegarder aussi** les médias d'installation, les configurations des applications métier et **l'infrastructure de sauvegarde elle-même** (binaires, procédures d'import, catalogue, liste du matériel, procédures de gestion des clés).
- **Restaurer avec prudence après un incident de sécurité** : les sauvegardes peuvent contenir des implants de l'attaquant. Restaurer de façon **granulaire** : réinstaller les systèmes à partir d'images de confiance, les applications à partir de binaires signés, contrôler les configurations avant redémarrage, passer l'antivirus sur les données avant import.

## 4. Protection des données

- **Chiffrer** les flux de sauvegarde avec **authentification mutuelle** client-serveur (par exemple TLS).
- Aligner le niveau de protection des sauvegardes sur celui des données en production ; si elles sont chiffrées, **gérer les clés** (qui les détient, où, avec sauvegarde hors ligne).
- Si la sécurité physique d'un site de sauvegarde n'est pas jugée satisfaisante, **chiffrer systématiquement** les sauvegardes.
- À la **mise au rebut** d'un support : effacement sécurisé (suppression des clés, écriture de données aléatoires) ou **destruction physique**.

## 5. Virtualisation

Deux approches pour sauvegarder des machines virtuelles : **l'image disque** de la machine, ou un **agent** installé dedans. Le guide donne les avantages et inconvénients de chaque solution (volume modifié, granularité de restauration, chiffrement de la machine virtuelle, reconstruction automatisée). Le **mode hybride** associe une image complète à basse fréquence et les données à plus haute fréquence. Les serveurs de sauvegarde virtualisés ne sont mutualisés qu'avec des serveurs **de même sensibilité** que le système d'administration.

## 6. Externalisation

Pour des sauvegardes chez un hébergeur ou un prestataire :

- **localiser** les sauvegardes dans l'**Union européenne** (attention à la réplication interne de l'hébergeur) ;
- **chiffrer** par un moyen propre à l'entité **avant** envoi ;
- vérifier que le **délai de mise à disposition** (rapatriement de bandes, priorité contractuelle, débit du lien) est compatible avec la DMIA ;
- une solution **WORM** (écriture unique) peut compléter ; le guide demande d'en étudier le **mécanisme d'immuabilité** (logiciel ou matériel, comptes distincts pour l'écriture et la lecture). Une sauvegarde **hors ligne** reste plus robuste qu'une solution WORM en ligne ; un compromis acceptable : sauvegardes régulières sur WORM et sauvegardes hors ligne à fréquence moindre.

## 7. Liste de contrôle

- [ ] Les PDMA et DMIA sont définies pour chaque valeur métier.
- [ ] Une copie est **hors ligne** (règle 3-2-1).
- [ ] Les serveurs de sauvegarde sont **cloisonnés**, hors du domaine de production.
- [ ] Les flux sont **chiffrés et filtrés**, à l'initiative du serveur.
- [ ] Les comptes de sauvegarde sont **nominatifs, dédiés**, avec rôles séparés.
- [ ] La **restauration croisée** est désactivée.
- [ ] Les sauvegardes sont **testées** ; une procédure de restauration est écrite et exercée.
- [ ] Un **mode d'isolement d'urgence** (« bouton rouge ») existe.
- [ ] L'**infrastructure de sauvegarde** est elle-même sauvegardée.
- [ ] Les sauvegardes restaurées après incident sont **vérifiées** avant remise en service.
- [ ] Les supports mis au rebut sont **effacés ou détruits**.

## 8. Les liens avec l'industrie et avec WerbSMSI

| Référentiel | Équivalent |
|---|---|
| ANSSI systèmes industriels | R8 à R11 : sauvegarder les données et les configurations, **tester la restauration**, **mettre hors de portée** d'un attaquant ([liste de contrôle](6-checklist_par_classe.md)) |
| IEC 62443-3-3 | SR 7.3 (sauvegarde, avec vérification et automatisation) et SR 7.4 (reprise et reconstitution) |
| ANSSI hygiène | Mesure 37 (politique de sauvegarde des composants critiques) |
| ReCyF | Objectif 13 : continuité et reprise d'activité |
| WerbSMSI | **WerbExploitation** (sauvegardes, suivi des tests de restauration), **WerbPCR** (plans de reprise) |

*Source : ANSSI, **Sauvegarde des systèmes d'information : les fondamentaux**, ANSSI-BP-100, version 1.0, 18/10/2023 (Licence ouverte v2). Synthèse et reformulation de l'auteur ; se reporter au guide officiel pour les tableaux et le détail.*
