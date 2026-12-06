<!-- WerbReferentiels – Développé par @WerbHat -->
# Carte ANSSI — repères et guides de l'Agence nationale de la sécurité des systèmes d'information

L'ANSSI est l'autorité nationale française de cybersécurité : elle publie des guides de recommandations, qualifie des produits et des prestataires, et supervise les obligations réglementaires (LPM, NIS2).

- Gouvernance et risques
  - Méthode EBIOS Risk Manager (module WerbEBIOS)
  - Homologation de sécurité : décider en connaissance des risques résiduels
  - Politique de sécurité des SI (PSSI)
- Hygiène informatique
  - [42 mesures en 10 thèmes](1-hygiene_informatique.md)
  - [Les 42 mesures, une par une (standard, renforcé, recoupements)](1b-hygiene_mesure_par_mesure.md)
  - Deux niveaux : standard et renforcé
  - Outil de suivi pour l'autodiagnostic
- Systèmes industriels (guides version 2.0, 2025)
  - [Panorama : quel guide lire pour quoi](1c-panorama_publications_systemes_industriels.md)
  - [Classification en 4 classes](2-systemes_industriels.md)
  - [Les faiblesses courantes d'une installation](3-faiblesses_installations_industrielles.md)
  - [Mesures organisationnelles](4-mesures_organisationnelles.md) et [mesures techniques](5-mesures_techniques.md)
  - [Liste de contrôle par classe (C1 à C4)](6-checklist_par_classe.md)
  - [Correspondance avec l'IEC 62443](7-correspondance_ANSSI_IEC62443.md)
  - [Doctrine de détection](7b-detection_systemes_industriels.md)
  - [Internet industriel des objets (IIoT)](7c-iiot_approche_ssi.md)
  - [Prestataires d'intégration et de maintenance](7d-prestataires_integration_maintenance.md)
  - Articulation avec IEC 62443 (module WerbIEC62443)
- Produits et prestataires qualifiés
  - PASSI : audit de sécurité
  - PRIS : réponse aux incidents
  - PDIS : détection des incidents
  - PACS : accompagnement et conseil
  - SecNumCloud : informatique en nuage
- Réglementation
  - LPM : opérateurs d'importance vitale (OIV) et leurs SIIV
  - [NIS2 : entités essentielles et importantes](../1-NIS2/0-carte.md)
- Bases de l'informatique
  - [Sauvegarde : les fondamentaux](8-sauvegarde_fondamentaux.md)
  - [Journalisation : architecture d'un système de journalisation](9-journalisation.md)
  - [Ordinateurs reconditionnés et fin de vie des postes](10-reconditionnement_et_fin_de_vie.md)
- Crise et incidents
  - CERT-FR : alertes et avis de sécurité
  - [Fiches réflexes : quelle fiche pour quel incident ?](11-fiches_reflexes_CERT-FR.md)
- NIS 2
  - [ReCyF : le référentiel cyber France](../1-NIS2/2-ReCyF_referentiel_cyber_France.md) et [ReCyF en pratique](../1-NIS2/3-ReCyF_en_pratique.md)
- [Sources officielles](sources.md)

## Comment s'en servir dans le SMSI

| Besoin | Point d'entrée ANSSI | Où le suivre dans WerbSMSI |
|---|---|---|
| Socle minimal de mesures | Guide d'hygiène (42 mesures) | WerbGouvernance › socle de mesures |
| Analyse de risques | EBIOS Risk Manager | WerbEBIOS |
| Systèmes industriels | Classification et mesures (classes 1 à 3) | WerbIEC62443, WerbMap (zones et conduits) |
| Choix d'un prestataire | Catalogue des qualifications | WerbGouvernance › prestataires |
| Obligations réglementaires | LPM, NIS2 | [Tableau de correspondances](../correspondances.md) |

> Les guides de l'ANSSI sont publiés pour la plupart sous **Licence Ouverte** (Etalab) : ils peuvent être repris et résumés avec mention de la source et de la date de version.
