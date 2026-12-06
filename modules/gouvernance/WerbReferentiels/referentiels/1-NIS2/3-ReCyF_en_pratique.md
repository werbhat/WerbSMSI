<!-- WerbReferentiels – Développé par @WerbHat -->
# ReCyF en pratique — les fiches de mise en œuvre de l'ANSSI

L'ANSSI publie, depuis septembre 2026, une collection de fiches **« ReCyF en pratique »** destinées aux équipes techniques chargées de mettre en œuvre le [ReCyF](2-ReCyF_referentiel_cyber_France.md). Chaque fiche explique les **concepts**, donne des **cas pratiques** et renvoie aux mesures du référentiel qu'elle éclaire. La collection est rangée en cinq rubriques : **Gouvernance, Défense, Protection, Résilience, Obligations NIS 2**.

Au moment de la rédaction, la page de l'ANSSI recensait **cinq fiches** :

| Fiche | Rubrique | Objectifs ReCyF éclairés (rapprochement par thème) |
|---|---|---|
| Gestion des identités | Protection | 10 |
| Architectures sécurisées | Protection | 7 (et 8) |
| Administration | Protection | 11 et 19 |
| Durcissement et sécurité des équipements | Protection | 18 |
| Supervision de sécurité | Défense | 20 |

Les deux premières sont résumées ci-dessous. Pour les trois autres, se reporter au site de l'ANSSI.

:::debutant En termes simples

Les fiches sont des **notices d'explication** : elles disent pourquoi une mesure existe et comment la comprendre, avec des exemples concrets. Les passages destinés aux entités essentielles uniquement sont repérés par un marqueur bleu en marge.

:::

## 1. Fiche « Gestion des identités » (objectif 10)

**Principe.** Chaque action sur le système doit pouvoir être **attribuée sans ambiguïté** à un utilisateur ou à un processus automatique : c'est l'**imputabilité**. Elle repose sur trois fonctions de sécurité — **identification**, **authentification**, **gestion des droits d'accès** — complétées par la **traçabilité**.

**Les idées clés de la fiche :**

- **Un compte par utilisateur ou processus.** Comptes **individuels** (une personne physique identifiable) et comptes **techniques** (rattachés à un programme, un service, un script ; leurs secrets ne sont connus d'aucun utilisateur physique).
- **Les comptes partagés sont une exception.** Ils se justifient dans certains cas (équipement qui n'offre qu'un compte unique, session qui doit rester ouverte, poste partagé) ; il faut alors des **mesures d'imputabilité équivalentes** : traces techniques (par exemple, l'usage de `sudo` journalisé), contrôle d'accès individuel par badge à une salle, ou un **cahier d'enregistrement** de l'utilisation du compte partagé, et des restrictions (plage horaire, équipements autorisés).
- **Désactiver plutôt que supprimer** un compte devenu inutile, pour conserver la traçabilité et les données liées ; désactivation **sans délai** (départ, absence prolongée), idéalement automatisée à partir du processus RH, avec une **revue régulière** des comptes.
- **Authentification.** Un secret au moins ; ne pas confondre **secret** (connu d'un nombre restreint de personnes) et **facteur d'authentification** (le visage est un facteur, pas un secret). Trois familles de facteurs : **connaissance** (mot de passe, code PIN), **possession** (carte à puce, téléphone, certificat), **inhérent** (empreinte).
- **Droits d'accès** et **cycle de vie des comptes** : section dédiée de la fiche.

**Où dans WerbSMSI.** WerbExploitation (comptes du système, accès depuis l'extérieur, comptes génériques et à privilèges, matrices d'accès).

## 2. Fiche « Architectures sécurisées » (objectifs 7 et 8)

**Principe.** Une architecture sécurisée vise non seulement à **prévenir** les intrusions mais aussi à les **détecter** et y **remédier** si les protections sont défaillantes. Elle réduit l'**exposition** (visibilité et accessibilité face à des acteurs externes ou internes) et limite la **latéralisation** (déplacement d'un attaquant d'une zone compromise vers d'autres).

**Les idées clés de la fiche :**

- **Cloisonnement périmétrique** (entre le SI et l'extérieur : Internet, fournisseurs, partenaires) et **cloisonnement interne** (entre sous-systèmes ou **zones de sécurité**). La fiche compare ces deux niveaux à des murs extérieurs et des cloisons de maison.
- **Une zone de sécurité** regroupe des environnements **homogènes** du point de vue de leur **exposition**, de leur **sensibilité** et de leur **niveau de sécurité**.
- Le cloisonnement s'applique à trois niveaux de ressources : **calcul** (serveurs physiques, machines virtuelles, conteneurs), **réseau** (commutateurs distincts, VLAN, VXLAN, tunnels IPsec ou OpenVPN, MACsec) et **stockage** (baies dédiées, espaces logiques, chiffrement).
- **Cloisonnement physique** (ressources dédiées à une zone) et **cloisonnement logique** (ressources partagées) n'offrent pas le même niveau de protection ; il faut en connaître les différences de risque.
- **Filtrage** : n'autoriser entre zones que les flux nécessaires, ce qui rend plus visibles les comportements anormaux.
- **Accès distants** : mesures adaptées aux contextes où la sécurité physique de l'utilisateur et de son équipement n'est pas garantie.

**Où dans WerbSMSI.** WerbMap (zones, flux, interconnexions), WerbIEC62443 (zones et conduits pour l'industrie), WerbCartoSI (schémas).

## 3. Comment les utiliser

1. Choisir l'**objectif** du ReCyF à traiter ([liste des 20 objectifs](2-ReCyF_referentiel_cyber_France.md)).
2. Lire la fiche correspondante pour comprendre les **concepts** et les **cas particuliers** (comptes partagés, systèmes industriels, conteneurs).
3. Revenir aux **moyens acceptables de conformité** du référentiel pour les mettre en œuvre et en conserver les preuves.
4. Suivre l'écart et le plan d'action dans **WerbNIS2** et **WerbGouvernance**.

*Source : ANSSI, **ReCyF en pratique**, fiches « Gestion des identités » et « Architectures sécurisées », version 1.0, septembre 2026 (messervices.cyber.gouv.fr/guides/fiches-pratiques-recyf). Synthèse de l'auteur ; la licence de réutilisation n'est pas précisée dans les PDF, aucun passage n'est repris tel quel.*
