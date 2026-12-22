<!-- WerbCyberDoc – Développé par @WerbHat -->
# Reprendre les documents existants

## Pourquoi une reprise ?
Avant WerbCyberDoc, les documents étaient décrits à plusieurs endroits : politiques et procédures dans WerbGouvernance, modes opératoires dans WerbExploitation. La reprise les inscrit au registre **sans perte ni doublon**, et **sans rien modifier** dans les modules d'origine.

## Ce qui est lu
La reprise lit les **publications** de l'espace (jamais les bases des autres modules) :
- **politiques thématiques** de WerbGouvernance (`groupe:politiques`) : une ligne par politique, ses règles regroupées ; la politique de configuration devient un *standard de durcissement* (niveau 4) ;
- **procédures** de WerbGouvernance (`groupe:procedures`) : niveau 3, type proposé d'après le titre et le domaine ;
- **modes opératoires** de chaque site (WerbExploitation, `site:documents`) : niveau 4, document du site, « en revue » (en usage sur le site, à approuver dans le registre).

Ne sont pas repris : la politique générale et la PSSI rédigées dans WerbGouvernance (elles ne sont pas publiées : créez-les au niveau 1), les fiches réflexes de sauvegarde et autres contenus opérationnels.

## Les étapes
1. Ouvrez l'espace (*Intégration WerbSMSI*), puis **Reprise › Reprise des documents existants** et **🔎 Lire les publications de l'espace**. Rien n'est encore écrit.
2. Chaque ligne a un **état** :
   - 🆕 **nouveau** : cochée d'office, un document sera créé ;
   - ⚠️ **doublon probable** : un document du même porteur a déjà ce titre ; décochée d'office, l'action proposée est **Rattacher** (la correspondance est notée, aucun document créé) ; vous pouvez choisir *Créer un document* ;
   - ✅ **déjà repris** : la ligne a déjà son identifiant WerbCyberDoc ; rien à faire.
3. Ajustez le **niveau** proposé si besoin, cochez ou décochez, puis **📥 Reprendre la sélection**.
4. **Enregistrez** la base : les documents repris (hors brouillons) sont publiés pour les sites.

:::plus Table de correspondance
Pour chaque ligne reprise, la base garde la correspondance *source → identifiant* (par exemple `werbgouvernance:procedures:PRO-GOV-001 → DOC-3-0001`). Une reprise relancée plus tard ne recrée donc jamais un document déjà repris : seules les nouveautés publiées depuis par les modules apparaissent comme « nouveau ». Un document repris porte sa source dans son historique.
:::

:::expert Et ensuite ?
Les modules citent maintenant les documents du registre par leur identifiant : WerbExploitation (procédures de mise à jour, des applicatifs et des sauvegardes, modes opératoires, documentation de gestion du site), WerbNIS2 (preuves d'une mesure), WerbIEC62443 (fiche d'une exigence), WerbGouvernance (pièces jointes des revues ; identifiant WerbCyberDoc des procédures et politiques reprises). Le portail résume le registre dans *Référentiel documentaire* et le joint au dossier d'audit. Les modules d'origine continuent de publier leurs propres objets (règles des politiques, étapes des procédures, fiches opérationnelles), qui restent utiles pour d'autres usages.
:::
