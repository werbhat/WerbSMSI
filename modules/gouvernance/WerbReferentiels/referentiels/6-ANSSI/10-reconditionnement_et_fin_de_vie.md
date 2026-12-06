<!-- WerbReferentiels – Développé par @WerbHat -->
# Ordinateurs reconditionnés et fin de vie des postes (ANSSI)

Synthèse du guide *Recommandations relatives au reconditionnement des ordinateurs de bureau ou portables* (ANSSI-PA-097, version 1.0, 30 juin 2023, 30 pages), publié sous Licence ouverte v2. Il couvre **les deux bouts de la vie d'un poste** : en **acquérir** un reconditionné, et **céder** un poste sans livrer ses données. Il traite le cas des postes de bureau et portables ; les principes valent pour tout équipement réemployé.

:::debutant En termes simples

Un ordinateur d'occasion a eu des propriétaires précédents : on ne sait pas ce qu'on a laissé dedans. À l'inverse, un ordinateur qu'on **cède ou met au rebut** emporte vos données si on ne les a pas **vraiment** effacées. Reformater un disque ne suffit pas : il faut un effacement **sécurisé**, ou mieux, un effacement **cryptographique**.

:::

## Sommaire

1. Les risques
2. Déployer des ordinateurs reconditionnés
3. Céder des ordinateurs
4. Les liens avec l'industrie et avec WerbSMSI

## 1. Les risques

Le guide distingue trois voies d'acquisition : s'adresser à un **prestataire de reconditionnement**, à l'**équipementier d'origine** (OEM, dont la capacité de remise en état « sortie d'usine » est supérieure à celle de n'importe quel autre acteur), ou **reconditionner soi-même**. Le terme « reconditionneur » les désigne tous. Le recours à un reconditionneur externe **ajoute un risque de chaîne d'approvisionnement** : la compromission du prestataire touche tous ses clients.

Les risques décrits :

- **persistance dans les ports et bus** : les connecteurs USB et les microcontrôleurs des chargeurs, câbles et stations d'accueil peuvent être reprogrammés (par exemple pour simuler un clavier qui injecte des commandes) ;
- **persistance dans le micrologiciel** (UEFI), qui survit à la réinstallation du système et au remplacement du disque ;
- **pièces de rechange** compromises ;
- **commande publique** repérable par un acteur malveillant, et donc cible privilégiée.

## 2. Déployer des ordinateurs reconditionnés

| Thème | Recommandations (références du guide) |
|---|---|
| **Gouvernance** | Gérer les **risques résiduels** dans l'analyse de risques (R1) ; élaborer une **stratégie d'utilisation** (R2) ; **réduire le nombre de modèles** déployés (R3) ; ne pas affaiblir le niveau de sécurité global du SI (R4) ; **restreindre les cas d'usage** (R5) |
| **Procédure** | Élaborer et **auditer** la procédure de reconditionnement (R6) ; **signaler** tout manquement (R7) |
| **Choix du matériel** | Garantie d'au moins **un an** (R8) ; liste des systèmes d'exploitation compatibles (R9) ; garanties de l'équipementier pour les mises à jour de micrologiciels (R10) ; **fonctionnalités de sécurité équivalentes** à celles du matériel neuf (R11) |
| **Exploitation** | **Inventorier et suivre** les ordinateurs reconditionnés (R12) ; **veille** de sécurité (R13) ; procédure de gestion des incidents (R14) |
| **Remise en état technique** | Retirer tout matériel additionnel indésirable, comme une carte SIM ou une carte mémoire (R15) ; **réinitialiser** les composants disposant de mémoire (R16) ; **mettre à jour les micrologiciels** depuis les sources officielles (R17) ; vérifier l'intégrité des ports USB et des micrologiciels associés (R18+) ; **effacer** les supports de stockage (R19) ; lister les spécifications techniques de chaque lot (R20) ; contrôler l'origine des **pièces de rechange** (R21) ; assurer la **traçabilité** (R22) |
| **Installation** | **Installer soi-même** le système d'exploitation (R23) ; **chiffrer** les disques dès l'installation (R24) ; stocker les clés dans un composant de sécurité comme le TPM (R25) |

## 3. Céder des ordinateurs

Lorsqu'un poste quitte l'entité (don, revente, retour de leasing), il faut **rendre les données inaccessibles** et **dépersonnaliser** :

- **Effacement cryptographique** avant cession (R26), ou, à défaut, effacement du disque adapté à la **sensibilité des données** (R26−) ;
- **effacer tous les composants qui ont de la mémoire** (R27) ;
- **retirer les supports amovibles** (cartes SIM et SD) (R28) ;
- **gérer le parc** : décommissionner l'ordinateur et **révoquer ses droits** sur le système d'information (R29).

:::plus Pourquoi l'effacement cryptographique ?

Si le disque est **chiffré dès l'installation** avec une clé conservée dans un composant de sécurité, **détruire la clé** rend instantanément les données illisibles. C'est plus rapide et plus sûr qu'écraser des téraoctets, et c'est la raison pour laquelle le guide demande de chiffrer les disques **dès le départ** (R24) : cela prépare la cession (R26).

:::

## 4. Les liens avec l'industrie et avec WerbSMSI

| Référentiel | Équivalent |
|---|---|
| IEC 62443-3-3 | SR 4.2 (persistance des informations : purger les informations des composants retirés du service) ; SR 7.8 (inventaire des composants) |
| ANSSI hygiène | Mesure 7 (autoriser au réseau les seuls équipements maîtrisés) ; mesure 14 (niveau de sécurité minimal sur l'ensemble du parc) ; mesure 31 (chiffrer les données sensibles) |
| ANSSI systèmes industriels | R58 et R59 (obsolescence), R188 et R189 (équipements mobiles) |
| WerbSMSI | **WerbAssets** (parc, inventaire, cycle de vie), **WerbExploitation** (références matériel, fin de support) |

*Source : ANSSI, **Recommandations relatives au reconditionnement des ordinateurs de bureau ou portables**, ANSSI-PA-097, version 1.0, 30/06/2023 (Licence ouverte v2). Synthèse et reformulation de l'auteur ; se reporter au guide officiel pour le détail technique de chaque recommandation.*
