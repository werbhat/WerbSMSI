<!-- WerbPresta – Développé par @WerbHat -->
# Établir le cahier d'exigences cyber d'un prestataire

Exiger une bonne hygiène de vos équipes sans l'exiger de vos prestataires laisse une porte ouverte. Ces exigences s'écrivent **avant** de signer : dans le cahier des charges d'un projet, le contrat de maintenance ou un **plan d'assurance sécurité** annexé au contrat. WerbPresta prépare ce document pour chaque prestataire, à partir d'un **modèle de questionnaire** commun.

---

:::debutant En une phrase

Les exigences de cybersécurité envers un prestataire s'écrivent **avant de signer** : dans le cahier des charges, le contrat ou un plan d'assurance sécurité. WerbPresta fournit un questionnaire et suit les réponses.

:::

## 1. Le modèle de questionnaire

*📋 Exigences › Modèle de questionnaire* regroupe les exigences en **13 domaines**, inspirés de la norme **IEC 62443-2-4** (exigences envers les prestataires d'intégration et de maintenance des systèmes industriels, domaines SP.01 à SP.12), de **NIS2** (articles 21 et 23) et de l'**ISO 27001** (relations avec les fournisseurs) :

organisation et personnel · assurance et documentation · architecture et accès à distance · liaisons sans fil · systèmes instrumentés de sécurité · gestion de configuration · journalisation · comptes et mots de passe · logiciels malveillants et supports amovibles · correctifs · sauvegarde et restauration · incidents · sous-traitance et fin de contrat.

Chaque exigence porte :

- un **code** (`CPT-01`…) et un **texte**, rédigé pour le prestataire (« Le prestataire… ») ;
- un **niveau** : **essentiel** (tout prestataire) ou **renforcé** (accès à distance ou périmètre critique) ;
- une **condition** éventuelle : elle ne s'applique que si le prestataire a un accès à distance, utilise des supports amovibles, a des privilèges d'administration ou traite des données personnelles ;
- ses **références**.

> Les exigences sont **reformulées** : le texte des normes, protégé, n'est pas recopié. Vérifiez les références sur les textes dont vous disposez.

Le modèle se modifie : texte, niveau, condition, références ; **➕ Exigence** dans un domaine ; suppression ; ordre. **↺ Ajouter les exigences proposées manquantes** rétablit une exigence supprimée par erreur. Changez la **version du modèle** quand vous le révisez : elle figure sur chaque document.

---

## 2. Le cahier d'un prestataire

Dans la fiche du prestataire, la carte **Cahier d'exigences cyber** :

1. **Niveau** : *automatique* par défaut — **renforcé** si la criticité du prestataire est élevée ou très élevée, ou s'il a un accès à distance ; **essentiel** sinon. Vous pouvez imposer l'un ou l'autre.
2. **Exigences proposées** : les essentielles, et les renforcées si le niveau est renforcé, **dont la condition correspond à la situation** décrite dans la fiche. Un mainteneur qui n'intervient que sur site ne reçoit pas les exigences d'accès à distance ; un intégrateur qui traite des données personnelles reçoit l'exigence RGPD.
3. **Ajustement** : décochez une exigence qui ne s'applique pas (« retirée ») ou cochez-en une hors proposition (« ajoutée »). **↺ Revenir à la proposition** annule les ajustements.

Gardez la fiche à jour : si le prestataire obtient un accès à distance, les exigences correspondantes sont proposées d'elles-mêmes.

**Consignes particulières.** Le cahier fixe des exigences communes ; certaines règles dépendent des systèmes auxquels le prestataire accède. Le chapitre **Consignes particulières liées aux SI accessibles** de la fiche (juste avant le suivi) les recueille : pour chaque consigne, le SI concerné (ou tous ceux du périmètre), la **nature** (interdit, obligatoire, recommandé, information), la catégorie, la règle, et le registre, la procédure ou le document de référence, en texte ou en lien vers un fichier. Exemples : interdit d'utiliser le poste du prestataire pour configurer un automate ; obligation d'utiliser le logiciel fourni par le client dans la version précisée ; obligation de remplir un registre pour tracer chaque intervention. Des **modèles** de consignes sont proposés. Les **modalités d'organisation** (rendez-vous, accompagnement, horaires) et **d'échange** (contact, canal, délais) se précisent au même endroit. Tout cela est repris dans une section du cahier remis au prestataire, et dans l'export Excel ; rien n'est publié vers les autres modules.

**Consignes issues des politiques du groupe.** Quand la gouvernance du groupe publie ses politiques thématiques (WerbGouvernance, objet `groupe:politiques`), le panneau **Règles des politiques du groupe** les propose : reprenez une règle précise, ou toutes celles qui visent les prestataires. La consigne garde l'identifiant de la règle (`POL-FOU-01`) et sa version ; son texte et sa nature sont verrouillés, car ils appartiennent à la politique. Vous précisez le **SI concerné** et le **registre ou document de référence**. Si la politique évolue, la consigne passe à « règle modifiée » (bouton **Mettre à jour**) ou « règle retirée ou non publiée », et le tableau de bord le signale. **Détacher** rend la consigne libre quand vous devez la préciser davantage.

---

:::plus Les documents

## 3. Les documents

- **📄 Cahier d'exigences (Word)** : objet, périmètre de la prestation (SI, zones, actifs, accès, données), niveau d'exigence et sa justification, exigences retenues par domaine, modalités (réponse au questionnaire, écarts, vérification, échange des secrets). À annexer au contrat.
- **📘 Guide du prestataire (Word)** : le guide « Répondre aux exigences de cybersécurité du client », à son nom, avec les exigences de son cahier surlignées : à remettre avec le questionnaire.
- **📝 Questionnaire à remettre (Word)** : les mêmes exigences, avec pour chacune une réponse à cocher (**oui, partiel, non, sans objet**) et une colonne **commentaire et preuve** ; un engagement signé en fin de document.
- **Langue** : pour un prestataire étranger, choisissez **English** avant de générer : le cahier, le questionnaire et le guide sont produits en anglais. Le texte anglais des exigences se tient dans *Modèle de questionnaire* (colonne « Exigence en anglais ») ; une exigence que vous avez modifiée ou ajoutée sans traduction est reprise en français et signalée.

Les deux documents s'habillent du **modèle Word de l'entreprise** (*📋 Exigences › Modèle Word* : modèle commun du dossier `modeles/` de l'espace, ou fichier chargé).

Le cahier de WerbPresta traite de l'**organisation et des pratiques** du prestataire. Les **exigences techniques d'un projet** (exigences IEC 62443-3-3 allouées aux composants et aux zones) font l'objet du cahier distinct de **WerbIEC62443** : les deux se complètent.

---


:::

## 4. Évaluer le prestataire

**Suivre l'avancement.** La colonne *Évaluation* de la liste et l'encadré *Avancement* de la fiche montrent où en est chaque évaluation :

| État | Quand |
|---|---|
| À préparer | ni questionnaire envoyé, ni réponse |
| Envoyé | vous indiquez la date d'envoi du questionnaire ; la réponse est attendue 30 jours plus tard (modifiable) |
| Envoyé — à relancer | la date de réponse attendue est passée : point d'attention, et lien vers l'adresse e-mail du prestataire |
| Répondu | dès la première réponse saisie |
| Validé | **✔ Valider**, ou signature de l'évaluateur (date et auteur gardés) |
| En révision | une réponse a changé depuis la validation, ou l'évaluation a été **↺ Rouverte** : validez de nouveau |

**Signaler l'envoi du questionnaire.** Après avoir remis le questionnaire au prestataire (*📝 Questionnaire à remettre (Word)*, envoyé par courriel ou remis en main propre) : fiche du prestataire › carte **Évaluation** › encadré **Avancement** › **📤 Marquer envoyé aujourd'hui** (ou saisissez une autre date dans **« Questionnaire envoyé le »**). La **« Réponse attendue le »** se remplit à 30 jours ; ajustez-la si vous avez convenu d'un autre délai. Passé cette date sans réponse, l'évaluation passe « à relancer ».

L'**adresse e-mail** du prestataire se saisit dans l'identité de sa fiche (lien ✉ pour lui écrire). Elle sert à l'envoi et aux relances : elle n'apparaît ni dans les documents Word ni dans ce qui est publié.


Quand le prestataire vous retourne le questionnaire complété, saisissez ses réponses dans la carte **Évaluation** de sa fiche :

- pour chaque exigence retenue : **oui**, **partiel**, **non** ou **sans objet**, et le commentaire ou la preuve fournie (la date de l'évaluation se pose à la première réponse) ;
- le **score** se calcule par domaine et au total : oui = 1 point, partiel = ½, non = 0 ; « sans objet » est exclu. Repères : 80 % et plus satisfaisant, 50 à 79 % à améliorer, moins de 50 % insuffisant ;
- chaque **partiel** ou **non** est un **écart** : notez l'**action demandée**, son **échéance**, puis passez-le à **clos** quand elle est faite. Un écart dont l'échéance est dépassée est signalé.

*🤝 Prestataires › Écarts* rassemble les écarts de tous les prestataires, les ouverts d'abord, par échéance.

**📄 Rapport d'évaluation (Word)** présente la synthèse, le score par domaine, les écarts et les réponses détaillées : à transmettre au prestataire avec les actions attendues.

**✍ Signer l'évaluation.** Sous les réponses, le bloc *Signatures de l'évaluation* recueille une **signature électronique simple** :

- **✍ Signer (évaluateur)** : votre identité vient de votre compte de l'espace (ou du nom saisi, hors espace) ; indiquez votre fonction, cochez « Lu et approuvé » et signez dans le cadre (souris, stylet ou doigt) ;
- **✍ Signature du prestataire** : son représentant signe sur votre poste (nom, fonction, organisation, tracé), ou vous joignez le **questionnaire qu'il a déjà signé** (PDF ou image) : WerbPresta en relève l'empreinte SHA-256, rangez le fichier avec son dossier.

Chaque signature garde la date, l'heure et l'**empreinte du contenu signé** (réponses et commentaires). Si une réponse change ensuite, la signature passe à « contenu modifié depuis la signature » : faites signer de nouveau. Le suivi des écarts (action, échéance, statut) ne remet pas en cause la signature. Le rapport d'évaluation Word reprend les signatures (tracés compris) et l'empreinte.

> C'est une signature **simple** (règlement eIDAS) : elle prouve qui a validé quoi et quand, sans certificat. Pour une valeur juridique plus forte (signature avancée ou qualifiée), passez par le service de signature de votre entreprise avec le rapport Word.

**🗄 Archiver et commencer une nouvelle évaluation** garde la synthèse dans l'**historique** (date, score, nombre d'écarts, version du modèle), efface les réponses pour la prochaine campagne et fixe la **prochaine revue** à 12 mois si elle n'est pas déjà planifiée. Reprenez les écarts encore ouverts dans la nouvelle évaluation.

## 5. Suivre dans la durée

La carte **Suivi** de la fiche garde la trace des **documents reçus** (plan d'assurance sécurité, attestation de certification, rapport d'audit…, avec leur date de validité : un document expiré est signalé) et des **incidents** liés au prestataire et de leur suite.

Le tableau de bord signale : un prestataire critique jamais évalué, une évaluation de plus de 12 mois, des écarts en retard, un score faible, un document expiré.

:::plus Partager avec les autres modules

## 6. Partager avec les autres modules

*⚙️ Administration › Intégration WerbSMSI › 📤 Publier* (base enregistrée) met à disposition du site la **synthèse** de chaque prestataire : périmètre, criticité, accès à distance, niveau d'exigence, score par domaine, nombre d'écarts. **Ni contact, ni compte, ni commentaire, ni réponse détaillée** : les détails restent dans WerbPresta.

- **WerbEBIOS** (atelier 3) propose la **maturité cyber** et la **confiance** de la partie prenante correspondante, à partir du score et des écarts : vous validez ou non.
- **WerbMap** affiche, dans la fiche de chaque système d'information, les **prestataires qui y interviennent**.
- **WerbPCR** propose les prestataires comme **dépendances externes** du plan de reprise (PRI).

Republiez après chaque évaluation ou changement de périmètre.


:::
