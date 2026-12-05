/*! WerbGouvernance – Développé par @WerbHat */
/* Questionnaire « Lancer la gouvernance » (1.25.0) : catalogue des questions, déclaré en données.
   Chaque question porte son texte, une aide, un exemple de bonne réponse, le niveau de lecture à partir duquel elle apparaît
   (decouverte : toujours ; pratique : à partir du niveau Pratique ; expert : seulement en Expert) et les zones de la base qu'elle
   alimente (cibles). Les cibles sont décrites dans app.js (CIBLES) : ajouter ou corriger une question ne demande pas de toucher au code.
   Type : « texte » (réponse écrite, plusieurs lignes), « court » (une ligne), « lignes » (une ligne par élément), « choix » (liste). */
window.WERB_LANCEMENT = (() => {
  const NIVEAUX = ["decouverte", "pratique", "expert"];
  const BLOCS = [
    { id: "contexte", icone: "🏭", titre: "Votre organisation et ce qui compte", intro: "On commence par l'essentiel : qui vous êtes, et ce qui coûterait le plus cher s'il s'arrêtait. Écrivez comme vous parleriez à un collègue : pas besoin de vocabulaire technique.",
      questions: [
        { id: "nom", min: "decouverte", type: "court", q: "Quel est le nom de l'organisation (ou du groupe) concernée ?", aide: "Le nom qui figurera sur la politique de sécurité.", exemple: "Groupe Démo Industrie", cibles: ["org.nom"] },
        { id: "activite", min: "decouverte", type: "texte", lignes: 3, q: "En deux ou trois phrases : que fait votre organisation, et pour qui ?", aide: "Activité, clients, taille approximative. Cela situe toute la démarche.", exemple: "Nous fabriquons et conditionnons des pièces mécaniques pour l'automobile. Environ 320 personnes sur deux usines, des clients industriels en France et en Europe.", cibles: ["org.perimetre"] },
        { id: "enjeux", min: "decouverte", type: "texte", lignes: 4, q: "Qu'est-ce qui coûterait le plus cher à votre organisation si cela s'arrêtait ou fuitait pendant une semaine ?", aide: "Pensez production, livraisons, données clients, plans de fabrication, image. C'est la question la plus importante : la direction est la seule à pouvoir y répondre.", exemple: "L'arrêt d'une ligne de production, la fuite de nos plans de fabrication, la perte de la traçabilité des lots livrés.", cibles: ["pssi.strategie.enjeux", "politique.resume"] },
        { id: "incident", min: "pratique", type: "texte", lignes: 3, q: "Avez-vous déjà subi un incident (panne longue, cyberattaque, fuite, arrêt de production) ? Que s'est-il passé ?", aide: "Un incident passé est souvent le meilleur point de départ. Dites ce qui s'est passé et ce que cela a coûté, même approximativement.", exemple: "En 2024, un poste de bureau a été chiffré par un rançongiciel : trois jours de perturbation, sans arrêt de la production.", cibles: ["pssi.cadrage.declencheurs"] },
      ] },
    { id: "direction", icone: "🧭", titre: "L'engagement de la direction", intro: "Une politique de sécurité n'a de poids que si la direction la porte. Ces questions fixent le pourquoi, le quoi et les moyens.",
      questions: [
        { id: "pourquoi", min: "decouverte", type: "texte", lignes: 3, q: "Pourquoi lancer cette démarche maintenant ?", aide: "Une exigence d'un client, la directive NIS2, un audit à venir, un incident, ou simplement la volonté d'être mieux protégé.", exemple: "Un client majeur nous demande une preuve de maturité en cybersécurité avant la fin de l'année, et la directive NIS2 nous concerne probablement.", cibles: ["pssi.cadrage.declencheurs", "politique.resume"] },
        { id: "objectifs", min: "decouverte", type: "texte", lignes: 3, q: "Qu'attendez-vous concrètement dans douze mois ?", aide: "Des résultats observables : une politique approuvée, des rôles tenus, un plan d'actions engagé, un audit passé avec succès.", exemple: "Une politique approuvée par la direction, un responsable désigné, les sauvegardes testées, et les accès des prestataires maîtrisés.", cibles: ["pssi.cadrage.objectifs", "politique.resume"] },
        { id: "moyens", min: "pratique", type: "texte", lignes: 2, q: "Quel temps et quel budget pouvez-vous y consacrer ?", aide: "Ordre de grandeur suffisant : une demi-journée par semaine, un budget annuel, des compétences internes ou externes.", exemple: "Une journée par semaine du responsable informatique, 15 000 euros la première année, un appui externe ponctuel.", cibles: ["pssi.cadrage.moyens"] },
        { id: "echeance", min: "pratique", type: "texte", lignes: 2, q: "Y a-t-il une échéance imposée (audit, client, certification, loi) ?", aide: "Les dates qui structurent le calendrier de la démarche.", exemple: "Audit client en septembre ; transposition de NIS2 à anticiper dès le premier semestre.", cibles: ["pssi.cadrage.calendrier"] },
      ] },
    { id: "perimetre", icone: "🗺️", titre: "Le périmètre", intro: "Ce que la politique couvre, et ce qu'elle ne couvre pas. Un périmètre clair évite les promesses que l'on ne tiendra pas.",
      questions: [
        { id: "sites", min: "decouverte", type: "texte", lignes: 3, q: "Quels sites et quels types de systèmes sont concernés (bureautique, production, systèmes industriels) ?", aide: "Listez les sites et, pour chacun, les grandes familles de systèmes.", exemple: "Les usines de Lyon et de Nantes : bureautique, supervision et automates de production, serveurs de sauvegarde.", cibles: ["org.perimetre", "pssi.cadrage.perimetre"] },
        { id: "exclusions", min: "pratique", type: "texte", lignes: 2, q: "Qu'excluez-vous du périmètre, et pourquoi ?", aide: "Une exclusion assumée vaut mieux qu'un oubli. Dites pourquoi, et jusqu'à quand.", exemple: "Le site commercial de Paris, traité dans un second temps, une fois le premier périmètre maîtrisé.", cibles: ["org.perimetre", "pssi.cadrage.perimetre"] },
        { id: "ot", min: "expert", type: "choix", options: ["Oui, avec des règles adaptées", "Non (justifier)"], q: "Les systèmes industriels (automates, supervision) sont-ils dans le périmètre ?", aide: "Ils demandent des règles adaptées : on ne met pas à jour un automate comme un poste de bureau.", exemple: "Oui, avec des règles adaptées", cibles: ["pssi.strategie.ot"] },
        { id: "connexions", min: "pratique", type: "texte", lignes: 3, q: "Qui est connecté de l'extérieur à vos systèmes (prestataires, clients, maison mère, services en ligne) ?", aide: "Maintenance à distance, portails clients, échanges avec la maison mère, services hébergés chez un tiers.", exemple: "L'intégrateur de la supervision par accès distant, la maison mère par un lien dédié, la messagerie hébergée.", cibles: ["pssi.strategie.interfaces"] },
      ] },
    { id: "roles", icone: "👥", titre: "Qui décide, qui pilote", intro: "La sécurité repose sur des personnes nommées, avec un remplaçant. Indiquez un nom et une fonction : « Prénom Nom, fonction ».",
      questions: [
        { id: "decideur", min: "decouverte", type: "court", q: "Qui, à la direction, porte le sujet et prend les décisions ?", aide: "Une personne, avec sa fonction. Elle signera la politique.", exemple: "Marie Dupont, directrice générale", cibles: ["role.direction", "pssi.cadrage.commanditaire"] },
        { id: "pilote", min: "decouverte", type: "court", q: "Qui pilotera la démarche au quotidien (responsable sécurité, informatique, qualité) ?", aide: "Le chef d'orchestre : il anime, rédige, prépare les décisions.", exemple: "Paul Martin, responsable informatique", cibles: ["role.rssi", "pssi.cadrage.chefProjet"] },
        { id: "suppleant", min: "pratique", type: "court", q: "Qui le remplace en son absence ?", aide: "Une démarche qui dépend d'une seule personne s'arrête avec ses congés.", exemple: "Julie Bernard, responsable qualité", cibles: ["role.rssi.suppleant"] },
        { id: "comite", min: "pratique", type: "texte", lignes: 2, q: "Qui doit siéger au comité de pilotage ?", aide: "Direction, informatique, production, ressources humaines, juridique, achats : tous ceux sans qui une décision ne tient pas.", exemple: "Direction générale, responsable informatique, directeurs d'usine, responsable des ressources humaines, juridique.", cibles: ["pssi.cadrage.comite"] },
      ] },
    { id: "exigences", icone: "📜", titre: "Ce qui vous est imposé", intro: "Lois, normes, clients et assurance : ce qui vous oblige déjà. Cela oriente le socle de mesures.",
      questions: [
        { id: "exigences", min: "decouverte", type: "texte", lignes: 3, q: "Quelles règles, quels clients ou quel assureur vous imposent des exigences de sécurité ?", aide: "Citez ce que vous connaissez : NIS2, RGPD, ISO 27001, IEC 62443, cahier des charges d'un client, contrat d'assurance cyber. En cas de doute, écrivez « à vérifier ».", exemple: "NIS2 (probablement), RGPD, un client automobile qui exige l'IEC 62443, notre assurance cyber.", cibles: ["pssi.strategie.obligations"] },
      ] },
    { id: "prestataires", icone: "🤝", titre: "Vos prestataires", intro: "Un prestataire qui a accès à vos systèmes fait partie de votre sécurité, qu'on le veuille ou non.",
      questions: [
        { id: "prestataires", min: "decouverte", type: "lignes", lignes: 4, q: "Quels prestataires ont accès à vos systèmes ou les maintiennent ? Une ligne par prestataire.", aide: "Format : « Nom, ce qu'il fait ». Intégrateur, mainteneur, infogérant, éditeur, hébergeur.", exemple: "Intégrateur Alpha, intégration de la supervision\nMainteneur Beta, maintenance des automates\nInfogérant Gamma, administration de l'annuaire", cibles: ["prestataires"] },
      ] },
    { id: "existant", icone: "🔎", titre: "Votre point de départ", intro: "Ce qui existe déjà et ce qui vous inquiète. C'est le plan d'actions de départ.",
      questions: [
        { id: "inquietudes", min: "decouverte", type: "lignes", lignes: 5, q: "Quels sujets vous inquiètent le plus aujourd'hui ? Une ligne par sujet.", aide: "Sauvegardes, comptes partagés, mises à jour, accès des prestataires, sensibilisation, absence de procédure. Un sujet par ligne ; chacun devient une action à lancer.", exemple: "Les sauvegardes ne sont jamais testées\nUn compte partagé sur le poste d'ingénierie\nPas de procédure d'incident écrite", cibles: ["actions"] },
        { id: "existant", min: "expert", type: "texte", lignes: 3, q: "Que possédez-vous déjà : politique, charte, procédures, sauvegardes testées, sensibilisation ?", aide: "Cela évite de refaire ce qui existe. Citez les documents et leur date.", exemple: "Une charte informatique de 2022, une procédure de sauvegarde non testée, pas de sensibilisation régulière.", cibles: ["pssi.strategie.enjeux"] },
      ] },
    { id: "pilotage", icone: "📅", titre: "Le pilotage dans le temps", intro: "Une politique vit : elle se relit, se corrige, s'améliore. À quel rythme la direction veut-elle faire le point ?",
      questions: [
        { id: "rythme", min: "decouverte", type: "choix", options: ["Annuelle", "Semestrielle", "Trimestrielle"], q: "À quel rythme la direction veut-elle faire le point sur la sécurité ?", aide: "Une revue de direction par an est un minimum ; deux ou quatre sont plus réalistes pour une démarche qui démarre.", exemple: "Semestrielle", cibles: ["proc.revue"] },
      ] },
  ];
  const questions = () => BLOCS.flatMap(b => b.questions);
  // Question préparée pour l'assistant IA local (facultatif) : reformuler UNE proposition, rien d'autre ne lui est transmis.
  // Plafond de 2 000 caractères : celui du champ de question de l'assistant.
  const reformuler = (zone, texte) => {
    const tete = `Reformule en un texte clair et sobre, pour la section « ${zone} » d'une politique de sécurité. Garde tous les faits, n'invente rien, cinq lignes au plus. Texte à reformuler :\n`;
    return (tete + String(texte || "").trim()).slice(0, 2000);
  };
  return Object.freeze({ VERSION: "1.1", NIVEAUX, BLOCS, questions, reformuler });
})();
