<!-- WerbReferentiels – Développé par @WerbHat -->
# Prestataires d'intégration et de maintenance — systèmes industriels (ANSSI)

Synthèse du référentiel *Cybersécurité des systèmes industriels : exigences pour les prestataires d'intégration et de maintenance de systèmes industriels* (ANSSI, version 1.0, 10 mars 2016, 21 pages). C'est un document de l'époque de la **première** classification (trois classes) : il s'appuie sur les mesures définies pour les **systèmes de classe 2**. Il reste utile comme **modèle de clauses de sécurité** à reprendre dans un cahier des charges, mais il faut le lire avec les guides plus récents (version 2.0 des mesures, [IEC 62443-2-4](../5-IEC_62443/6-Approfondi_2_Programme_de_securite_et_prestataires.md)).

:::debutant En termes simples

Les intégrateurs et mainteneurs sont **partout** dans la vie d'une installation : ils conçoivent, programment, mettent en service, dépannent à distance. Si l'un d'eux est mal protégé, c'est **votre** installation qui est exposée. Ce document dit ce qu'on peut **exiger** d'eux : comment ils gèrent leurs compétences, leurs outils, leur propre système d'information, et comment ils se comportent **chez vous**.

:::

## Sommaire

1. À quoi sert ce référentiel
2. Les activités concernées
3. Les exigences, par famille
4. Comment l'utiliser aujourd'hui
5. Les liens avec les autres référentiels et WerbSMSI

## 1. À quoi sert ce référentiel

- Définir les **exigences de cybersécurité** pour les prestataires d'intégration et de maintenance de systèmes industriels : sur le prestataire lui-même, ses intervenants, son **système d'information** et le **déroulement des interventions**.
- Aider les **commanditaires** (donneurs d'ordre) à intégrer des **clauses de cybersécurité** dans leurs cahiers des charges, et à demander à leurs prestataires d'être conformes.
- Préparer une **évolution possible** vers un référentiel de **qualification** des prestataires d'intégration et de maintenance.

Le groupe de travail piloté par l'ANSSI a retenu ces prestataires comme **famille stratégique**, parce qu'ils interviennent **tout au long du cycle de vie** des systèmes industriels.

## 2. Les activités concernées

| Activité | Exemples |
|---|---|
| **Spécification** | Rédiger les exigences fonctionnelles et de sécurité |
| **Conception** | Concevoir l'architecture |
| **Développement** | Programmer automates, supervision |
| **Intégration** | Assembler et configurer |
| **Mise en service** | Déployer sur le site |
| **Test, qualification, recette, livraison** | Essais en usine, essais sur site |
| **Maintenance** | Dépannage, évolutions, correctifs, télémaintenance |

## 3. Les exigences, par famille

| Famille | Contenu |
|---|---|
| **Exigences générales** | Organisation et contrat ; éthique ; propriété intellectuelle |
| **Exigences liées aux activités** | **Compétence** des intervenants ; **documentation** ; **méthodes et outils** ; **développement et intégration** ; **traçabilité et livraison** ; **veille** |
| **Protection du système d'information du prestataire** | Exigences générales ; outils et **environnement de développement** ; **plateformes de tests et d'intégration** ; **outils de maintenance** ; **outils de télémaintenance** ; usage de plateformes de **travail collaboratif** |
| **Interventions chez le commanditaire** | **Protocole d'intervention** ; **bons comportements** ; **moyens utilisés** lors de l'intervention ; **rapport d'intervention** |

Le document comporte aussi en annexe la liste des **documents types** utilisés lors des prestations.

## 4. Comment l'utiliser aujourd'hui

1. **Dans un appel d'offres** : reprendre les familles ci-dessus comme grille de questions au prestataire.
2. **Dans le contrat** : ajouter les obligations d'intervention (protocole, rapport, moyens) et de protection de son propre système d'information.
3. **Avec les guides plus récents** : les recommandations de la version 2.0 du guide de mesures détaillées traitent aussi des prestataires :
   - R16 à R26 : gestion des intervenants (procédures, revue des comptes, sensibilisation, encadrement des outils personnels) ;
   - R27 à R35 : exigences dans les contrats et cahiers des charges (point de contact cybersécurité, liste des documents à fournir, **plan d'assurance sécurité**, tests de cybersécurité, environnement de développement sécurisé, produits exigeant un visa de sécurité, visibilité sur le contrôle qualité) ;
   - R129 à R133 : **télémaintenance** ([mesures techniques](5-mesures_techniques.md)).
4. **Pour mesurer une maturité** : l'IEC 62443-2-4 fournit un cadre d'évaluation des prestataires par domaines (SP.01 à SP.12) et niveaux de maturité.

## 5. Les liens avec les autres référentiels et WerbSMSI

| Référentiel | Équivalent |
|---|---|
| ANSSI systèmes industriels v2.0 | R16 à R35, R129 à R133 ([mesures organisationnelles](4-mesures_organisationnelles.md)) |
| IEC 62443-2-4 | Domaines SP.01 (personnel), SP.07 (accès distants), SP.09 (comptes), SP.10 (logiciels malveillants), SP.11 (correctifs), SP.12 (sauvegarde) |
| ReCyF | Objectif 3 : maîtrise de l'écosystème |
| WerbSMSI | **WerbPresta** (cahier d'exigences cyber, fiches prestataires, consignes aux prestataires), **WerbIEC62443** (prestataires) |

*Source : ANSSI, **Cybersécurité des systèmes industriels : exigences pour les prestataires d'intégration et de maintenance**, version 1.0, 10/03/2016 (public). La licence n'est pas précisée dans le texte consulté ; cette page ne reprend que la structure du document et des synthèses de l'auteur.*
