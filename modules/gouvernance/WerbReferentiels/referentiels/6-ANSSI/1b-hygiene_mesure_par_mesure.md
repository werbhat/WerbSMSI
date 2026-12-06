<!-- WerbReferentiels – Développé par @WerbHat -->
# Les 42 mesures d'hygiène, une par une — détail et recoupements

Complément de la page [Guide d'hygiène informatique — les 42 mesures](1-hygiene_informatique.md). Pour chaque mesure du guide de l'ANSSI (*Renforcer la sécurité de son système d'information en 42 mesures*, version 2.0, septembre 2017, Licence ouverte v1), cette page donne **l'idée à retenir**, ce que demande le **niveau renforcé** quand le guide en précise un, et les **recoupements** avec les autres référentiels de WerbReferentiels (recommandations du guide industriel ANSSI « R… », exigences IEC 62443, objectifs ReCyF).

:::debutant En termes simples

Le guide distingue **standard** (à atteindre par toute entité) et **renforcé** (pour les entités plus exposées ou plus matures). Si vous partez de zéro, appliquez d'abord les mesures **standard** des thèmes III (comptes), VI (administration), VIII (mises à jour) et IX (sauvegarde, journaux), qui font le plus de différence face aux attaques courantes.

:::

> Les recoupements de la dernière colonne sont des **rapprochements indicatifs de l'auteur**, pas des équivalences officielles. Les **R…** sont les recommandations du guide industriel de l'ANSSI (voir la [liste de contrôle](6-checklist_par_classe.md)) ; les objectifs ReCyF sont ceux du [référentiel NIS 2](../1-NIS2/2-ReCyF_referentiel_cyber_France.md).

## I. Sensibiliser et former

| Mesure | À retenir | Renforcé | Recoupements |
|---|---|---|---|
| **1** Former les équipes opérationnelles | Les équipes qui administrent et exploitent le système doivent connaître la sécurité des systèmes d'information | — | R15, R19 ; ReCyF 4 |
| **2** Sensibiliser les utilisateurs aux bonnes pratiques élémentaires | Les utilisateurs sont la première porte d'entrée : leur apprendre les gestes de base | — | R18 ; ReCyF 4 ; WerbAcademie, WerbCyberArcade |
| **3** Maîtriser les risques de l'infogérance | Un prestataire qui administre votre système doit être encadré par des exigences contractuelles | — | R16, R27 à R31 ; ReCyF 3 ; WerbPresta |

## II. Connaître le système d'information

| Mesure | À retenir | Renforcé | Recoupements |
|---|---|---|---|
| **4** Identifier les informations et serveurs sensibles, maintenir un schéma du réseau | On ne protège que ce que l'on connaît : établir et tenir à jour la liste des ressources sensibles et le schéma | — | R4 à R6 ; ReCyF 1 ; WerbMap, WerbCartoSI |
| **5** Inventaire exhaustif des comptes privilégiés | Les comptes à droits étendus sont les cibles privilégiées : les recenser, avec leurs titulaires et leur usage, et les tenir à jour | — | R89, R90 ; WerbExploitation (comptes à privilège) |
| **6** Procédures d'arrivée, de départ et de changement de fonction | Révoquer **tous** les droits d'une personne à son départ ou en cas de changement de fonction, en lien avec les ressources humaines | Procédures **formalisées** et mises à jour selon le contexte | R16, R17, R86 ; ReCyF 4 et 10 |
| **7** Autoriser la connexion au réseau aux seuls équipements maîtrisés | Chaque équipement connecté est un point d'entrée : exclure les équipements personnels et ceux des visiteurs du réseau interne | Authentification des postes sur le réseau (802.1X ou équivalent) | R181 à R184, R188 ; SR 2.3 |

## III. Authentifier et contrôler les accès

| Mesure | À retenir | Renforcé | Recoupements |
|---|---|---|---|
| **8** Identifier nommément chaque personne et distinguer les rôles utilisateur et administrateur | Comptes **nominatifs** ; comptes génériques marginaux ; un compte d'administration **distinct** du compte utilisateur, utilisé depuis des environnements dédiés | **Journaliser** les connexions réussies et échouées | R83, R84 ; SR 1.3, 1.4 ; ReCyF 10 |
| **9** Attribuer les bons droits sur les ressources sensibles | Établir la liste des ressources sensibles et pour chacune qui peut y accéder ; contrôler strictement | — | R85 ; SR 2.1 |
| **10** Règles de choix et de dimensionnement des mots de passe | Sensibiliser (mots de passe trop faciles, réutilisation entre messagerie personnelle et professionnelle) et **vérifier** les règles | — | R93 à R100 ; SR 1.7 |
| **11** Protéger les mots de passe stockés | Pas de mémo papier, de fichier de mots de passe ni de bouton « se souvenir » : utiliser un coffre-fort | — | R95, R96 ; SR 1.5 |
| **12** Changer les authentifiants par défaut | Les configurations par défaut sont connues des attaquants | **Renouveler** régulièrement après le changement | R87 ; SR 1.5 |
| **13** Privilégier une authentification forte | Deux facteurs différents parmi connaissance, possession, inhérent | Privilégier les **cartes à puce**, sinon des mots de passe à usage unique avec jeton physique | R99 ; SR 1.1 (RE 2, RE 3) ; ReCyF 8 et 10 |

## IV. Sécuriser les postes

| Mesure | À retenir | Renforcé | Recoupements |
|---|---|---|---|
| **14** Niveau de sécurité minimal sur l'ensemble du parc | Limiter les applications et modules, durcir, mettre à jour ; couvre postes, serveurs, imprimantes, téléphones, périphériques USB | **Sauvegardes régulières** sur supports déconnectés, restauration vérifiée | R156 à R160 ; SR 7.7 ; ReCyF 18 |
| **15** Se protéger des supports amovibles | Ne pas les interdire absolument, mais maîtriser leur usage | **Interdire l'exécution** de programmes depuis les supports amovibles (Applocker, option noexec) | R174 à R180 ; SR 2.3 |
| **16** Outil de gestion centralisée | Homogénéiser les politiques de sécurité sur le parc : mots de passe, restrictions de connexion, navigateurs | — | R159 ; ReCyF 5 et 18 |
| **17** Pare-feu local des postes | Gêner le déplacement latéral d'un attaquant d'un poste à l'autre | Bloquer les **ports d'administration** par défaut (TCP 135, 445, 3389 sous Windows ; 22 sous Unix) sauf depuis des ressources identifiées | SR 5.2 ; ReCyF 7 |
| **18** Chiffrer les données sensibles transmises par Internet | Courriel et hébergement en ligne : les données voyagent sur un réseau non maîtrisé | — | R124, R134 ; SR 3.1, 4.1 |

## V. Sécuriser le réseau

| Mesure | À retenir | Renforcé | Recoupements |
|---|---|---|---|
| **19** Segmenter le réseau et cloisonner les zones | Un réseau « à plat » permet le rebond d'un poste vers les serveurs critiques : raisonner par zones dès la conception | — | R101, R102 ; SR 5.1, 5.2 ; ReCyF 7 ; fiche *Architectures sécurisées* |
| **20** Sécurité des réseaux Wi-Fi et séparation des usages | Pas de maîtrise de la zone de couverture, configuration par défaut peu sûre : segmenter les usages | — | R142 à R152 ; SR 1.6, 2.2 |
| **21** Protocoles sécurisés dès qu'ils existent | Sur le réseau public comme sur le réseau interne | — | R153 à R155 |
| **22** Passerelle d'accès sécurisé à Internet | Aucun accès direct des terminaux à Internet : un **serveur mandataire** (proxy) | Antivirus du contenu, filtrage par catégories d'adresses | R122 ; ReCyF 7 |
| **23** Cloisonner les services visibles depuis Internet | Un service exposé exige des administrateurs compétents et disponibles ; sinon, l'isoler ou l'héberger | — | R123 ; ReCyF 7 |
| **24** Protéger la messagerie professionnelle | La messagerie est le premier vecteur d'infection : sensibiliser (expéditeur connu, lien cohérent) | **Ne pas exposer** directement les serveurs de messagerie : un relais dédié en coupure d'Internet | ReCyF 9 |
| **25** Sécuriser les interconnexions avec les partenaires | Lien privé ou tunnel site à site (de préférence IPsec) | **Filtrage dédié** aux connexions partenaires ; détection d'intrusion | R116 à R118, R124 à R128 ; ReCyF 3 et 7 |
| **26** Contrôler l'accès aux salles serveurs et locaux techniques | La sécurité physique fait partie de la sécurité des systèmes d'information | — | R60 à R72 ; ReCyF 6 |

## VI. Sécuriser l'administration

| Mesure | À retenir | Renforcé | Recoupements |
|---|---|---|---|
| **27** Interdire l'accès à Internet depuis les postes d'administration | Navigation et messagerie menacent l'intégrité d'un poste d'administration | Mises à jour récupérées depuis une source sûre, contrôlées puis transférées | R105, R110 ; ReCyF 11 et 19 |
| **28** Réseau dédié et cloisonné pour l'administration | Cloisonner le réseau d'administration, notamment vis-à-vis du réseau bureautique | À défaut de cloisonnement physique, **cloisonnement logique cryptographique** (tunnels IPsec) | R104, R108 ; ReCyF 11 et 19 |
| **29** Limiter les droits d'administration sur les postes de travail | Par défaut, aucun utilisateur, quelle que soit sa position, n'a ces droits | — | R160 ; SR 2.1 |

## VII. Gérer le nomadisme

| Mesure | À retenir | Renforcé | Recoupements |
|---|---|---|---|
| **30** Sécurisation physique des terminaux nomades | Perte et vol sont probables : mesures spécifiques en plus de la politique de l'entité | Support externe (carte à puce, jeton USB) pour conserver les secrets, rendant le poste seul inutilisable | R185 à R189 |
| **31** Chiffrer les données sensibles sur le matériel perdable | Ne stocker que des données **préalablement chiffrées** sur ordinateurs portables, ordiphones, clés et disques externes | — | R185 ; SR 4.1 |
| **32** Sécuriser la connexion des postes nomades | Préférer un tunnel **VPN IPsec** vers une passerelle maîtrisée | **Authentification forte** pour éviter la réutilisation d'authentifiants depuis un poste volé | R134 ; ReCyF 8 |
| **33** Politiques dédiées aux terminaux mobiles | Ne pas mêler usages personnel et professionnel ; équipements fournis par l'entité | Déconseille les assistants vocaux intégrés | R186, R187 |

## VIII. Maintenir à jour le système d'information

| Mesure | À retenir | Renforcé | Recoupements |
|---|---|---|---|
| **34** Politique de mise à jour des composants | Se tenir informé des vulnérabilités (CERT-FR) et appliquer les correctifs de sécurité **dans le mois** qui suit leur publication | — | R168 à R173 ; IEC TR 62443-2-3 ; WerbExploitation |
| **35** Anticiper la fin de maintenance et limiter les adhérences | Un système obsolète est vulnérable sans correctif possible : planifier le renouvellement | — | R58, R59 ; WerbExploitation (références hors support) |

## IX. Superviser, auditer, réagir

| Mesure | À retenir | Renforcé | Recoupements |
|---|---|---|---|
| **36** Journaux des composants les plus importants | Déterminer les composants critiques (réseau, sécurité, serveurs critiques, postes sensibles) et activer leur journalisation | **Centraliser** les journaux sur un dispositif dédié | R203 à R207 ; SR 2.8 ; ReCyF 20 ; [guide journalisation](9-journalisation.md) |
| **37** Politique de sauvegarde des composants critiques | Politique formalisée et mise à jour : indispensable pour poursuivre l'activité après un incident | **Exercice de restauration** au moins une fois par an, avec trace des résultats | R8 à R11 ; SR 7.3, 7.4 ; ReCyF 13 ; [guide sauvegarde](8-sauvegarde_fondamentaux.md) |
| **38** Contrôles et audits de sécurité réguliers | Contrôler puis **appliquer les actions correctives** | — | R43 à R47 ; ReCyF 17 |
| **39** Désigner un référent en sécurité et le faire connaître | Premier contact pour toutes les questions de sécurité, soutenu par la direction | — | R1, R2 ; ReCyF 2 ; WerbGouvernance |
| **40** Procédure de gestion des incidents de sécurité | Une mauvaise réaction peut aggraver la situation : définir qui fait quoi à l'avance | — | R79 à R82 ; ReCyF 12 et 14 ; [fiches réflexes CERT-FR](11-fiches_reflexes_CERT-FR.md) |

## X. Pour aller plus loin

| Mesure | À retenir | Recoupements |
|---|---|---|
| **41** Mener une analyse de risques formelle | Méthode EBIOS Risk Manager | R7 ; ReCyF 16 ; WerbEBIOS |
| **42** Privilégier les produits et services qualifiés par l'ANSSI | Produits qualifiés ; prestataires d'audit (PASSI), de réponse aux incidents (PRIS), de détection (PDIS), d'accompagnement (PACS) et d'informatique en nuage (SecNumCloud) | R21, R126, R128 ; ReCyF (qualifications invocables) |

> Pour les mesures 1 à 4, 38, 41 et 42, le guide officiel contient un développement dont cette page ne donne que l'idée générale : voir le document de l'ANSSI.

*Source : ANSSI, **Guide d'hygiène informatique : renforcer la sécurité de son système d'information en 42 mesures**, version 2.0, septembre 2017 (Licence ouverte / Open Licence, Étalab v1). Synthèse et reformulation de l'auteur. Retour à la [carte ANSSI](0-carte.md).*
