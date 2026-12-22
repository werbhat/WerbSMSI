/*! WerbSMSI – Développé par @WerbHat */
/* Dossier d'audit (portail 1.33.0, 📊 Pilotage et audit › Préparer un audit) : moteur sans état, utilisé par app.js.
   - Générateur PDF A4 intégré (sans bibliothèque, hors ligne) : polices standard du PDF (Helvetica, encodage WinAnsi), titres,
     paragraphes, tableaux à colonnes (en-tête répété à chaque page), encadrés, en-tête et pied de page.
   - En-tête et pied de page repris du modèle Word du groupe (charte §7.2, modeles/Modele_entete.docx) : paragraphes, tableau,
     logo (converti en JPEG par le navigateur), balises {{TITRE}}, {{REFERENCE}}… remplacées (même coupées par Word), numéros de page
     (champs PAGE et NUMPAGES), marges du modèle. Sans modèle : en-tête simple.
   - Familles de preuves (objets publiés de la charte §5.4) et correspondance exigences → familles pour les profils NIS2 et
     hygiène ANSSI : données de portail/src/audit_correspondances.json et lignes des référentiels (charte/exigences/referentiels.json),
     intégrées à l'assemblage (window.WERB_AUDIT).
   Le dossier est écrit par app.js dans le dossier choisi par l'utilisateur, hors de l'espace (charte §5.6). */
"use strict";
const WerbAudit = (() => {
  const DONNEES = window.WERB_AUDIT || { referentiels: {}, correspondances: {} };

  /* ===================================================== familles de preuves
     Chaque famille regroupe des objets publiés (charte §5.4) ; le numéro fixe le rang du dossier (01_…, 02_…). */
  const FAMILLES = Object.freeze([
    { code: "gouvernance", n: 1, titre: "Gouvernance, politiques et procédures", dossier: "Gouvernance", objets: { groupe: ["roles", "documents", "politiques", "procedures", "mesuresSocle"], site: ["deploiementPolitiques"] } },
    { code: "cartographie", n: 2, titre: "Cartographie et inventaires", dossier: "Cartographie", objets: { groupe: [], site: ["si", "actifs", "zones", "conduits", "vlans", "flux", "echanges", "pointsEntree", "coffrets", "cartographies", "inventaires"] } },
    { code: "risques", n: 3, titre: "Analyse de risques", dossier: "Risques", objets: { groupe: ["echelles", "valeursMetier", "evenementsRedoutes", "sourcesRisque"], site: ["valeursMetier", "biensSupports", "evenementsRedoutes", "syntheseRisques"] } },
    { code: "conformite", n: 4, titre: "Conformité et durcissement", dossier: "Conformite", objets: { groupe: ["nis2"], site: ["syntheseNis2", "syntheseConformite", "durcissement"] } },
    { code: "acces", n: 5, titre: "Identités et accès", dossier: "Acces", objets: { groupe: ["annuaire", "profils"], site: ["profils", "comptesAcces"] } },
    { code: "exploitation", n: 6, titre: "Exploitation, mises à jour et sauvegardes", dossier: "Exploitation", objets: { groupe: ["catalogue"], site: ["sauvegardes", "versionsMaj", "difficultesMaj", "plm", "fluxRealises", "documents", "fichesDepannage"] } },
    { code: "continuite", n: 7, titre: "Incidents, continuité et reprise", dossier: "Continuite", objets: { groupe: [], site: ["reflexes", "reprise"] } },
    { code: "fournisseurs", n: 8, titre: "Prestataires et fournisseurs", dossier: "Fournisseurs", objets: { groupe: ["prestataires", "modeleQuestionnaire"], site: ["prestataires", "evaluationsPrestataires"] } },
    { code: "controle", n: 9, titre: "Contrôles, audits et vulnérabilités", dossier: "Controles", objets: { groupe: ["sourcesPubliques"], site: ["remediations", "veille"] } },
    { code: "sensibilisation", n: 10, titre: "Formation et sensibilisation", dossier: "Sensibilisation", objets: { groupe: ["formations", "defisCyber"], site: [] } },
  ].map(f => Object.freeze(f)));
  const LIB_OBJETS = {
    roles: "Rôles et responsabilités", politiques: "Règles des politiques", procedures: "Procédures", mesuresSocle: "Mesures du socle", deploiementPolitiques: "Application des politiques",
    si: "Systèmes d'information", actifs: "Actifs", zones: "Zones", conduits: "Conduits", vlans: "Réseaux (VLAN)", flux: "Flux", echanges: "Échanges", pointsEntree: "Points d'entrée",
    coffrets: "Coffrets et baies", cartographies: "Cartographies", inventaires: "Inventaires", echelles: "Échelles", valeursMetier: "Valeurs métier", evenementsRedoutes: "Événements redoutés",
    sourcesRisque: "Sources de risque", biensSupports: "Biens supports", syntheseRisques: "Synthèse des risques", nis2: "Suivi NIS2", syntheseNis2: "Synthèse NIS2",
    syntheseConformite: "Synthèse de conformité", durcissement: "Durcissement", annuaire: "Annuaire", profils: "Profils d'accès", comptesAcces: "Comptes d'accès",
    catalogue: "Catalogue des produits", sauvegardes: "Sauvegardes", versionsMaj: "Versions et mises à jour", difficultesMaj: "Difficultés de mise à jour", plm: "Cycle de vie (PLM)",
    fluxRealises: "Flux réalisés", documents: "Documents d'exploitation", fichesDepannage: "Fiches de dépannage", reflexes: "Fiches réflexes", reprise: "Plans de reprise",
    prestataires: "Prestataires", modeleQuestionnaire: "Questionnaire prestataires", evaluationsPrestataires: "Évaluations des prestataires", sourcesPubliques: "Sources publiques",
    remediations: "Remédiations", veille: "Veille et vulnérabilités", formations: "Formations", defisCyber: "Défis cyber",
  };
  // Même nom à deux niveaux : groupe:documents (registre WerbCyberDoc, portail 1.34.0) et site:documents (documents d'exploitation)
  const LIB_GROUPE = { documents: "Registre des documents du SMSI (WerbCyberDoc)" };
  const libObjet = (k, groupe = false) => (groupe && LIB_GROUPE[k]) || LIB_OBJETS[k] || humain(k);
  function humain(k) { const t = String(k).replace(/_/g, " ").replace(/([a-zà-ÿ0-9])([A-Z])/g, "$1 $2").toLowerCase().trim(); return t.charAt(0).toUpperCase() + t.slice(1); }

  /* ===================================================== profils d'audit */
  const PROFILS = Object.freeze([
    { id: "nis2", libelle: "NIS2 (référentiel ANSSI)", court: "NIS2", referentiel: "nis2", parRubrique: true },
    { id: "anssi", libelle: "ANSSI – hygiène informatique (42 mesures)", court: "ANSSI-HYGIENE", referentiel: "anssi-hygiene", parRubrique: false },
  ]);
  const profil = id => PROFILS.find(p => p.id === id) || PROFILS[0];
  // Lignes de correspondance d'un profil : { cle, groupe, titre, ids, familles }
  function correspondance(idProfil, entite = "ee") {
    const p = profil(idProfil), r = (DONNEES.referentiels || {})[p.referentiel] || { lignes: [] }, map = (DONNEES.correspondances || {})[p.referentiel] || {};
    if (p.parRubrique) {
      const lignes = r.lignes.filter(l => entite === "ei" ? l.ei : l.ee), par = new Map();
      for (const l of lignes) {
        if (!par.has(l.rubrique)) par.set(l.rubrique, { cle: l.rubrique, groupe: l.groupe, titre: l.titre, ids: [], familles: map[l.rubrique] || [] });
        par.get(l.rubrique).ids.push(l.id);
      }
      return [...par.values()];
    }
    return r.lignes.map(l => ({ cle: l.id, groupe: l.groupe, titre: l.titre, ids: [l.id], familles: map[l.id] || [] }));
  }
  const referentiel = idProfil => (DONNEES.referentiels || {})[profil(idProfil).referentiel] || null;
  // Familles utiles au profil (citées par au moins une ligne de correspondance)
  const famillesDuProfil = (idProfil, entite) => { const s = new Set(correspondance(idProfil, entite).flatMap(l => l.familles)); return FAMILLES.filter(f => s.has(f.code)).map(f => f.code); };

  /* ===================================================== objets publiés → tableaux */
  const SENSIBLE = /(mot.?de.?passe|passw|mdp|secret|hash|token|jeton|empreinteMdp|^sel$|privee|private)/i;
  const IGNORES = new Set(["source", "majLe"]);
  const PRIORITE = ["id", "code", "tag", "nom", "libelle", "titre", "intitule", "si", "site", "type", "categorie", "statut", "etat", "niveau", "version", "proprietaire", "responsable", "date", "echeance"];
  function valeur(v) {
    if (v === null || v === undefined) return "";
    if (Array.isArray(v)) return v.every(x => x === null || typeof x !== "object") ? v.filter(x => x !== null && x !== "").join(", ") : `${v.length} élément(s)`;
    if (typeof v === "object") return Object.entries(v).filter(([k, x]) => !SENSIBLE.test(k) && x !== null && typeof x !== "object" && x !== "").slice(0, 4).map(([k, x]) => `${humain(k)} : ${x}`).join(" ; ");
    if (typeof v === "boolean") return v ? "oui" : "non";
    return String(v);
  }
  const couper = (t, n = 350) => (t.length > n ? t.slice(0, n - 1) + "…" : t);
  // Éléments d'un objet → { colonnes: [{ k, t, w }], lignes: [[…]], omis } (6 colonnes au plus, champs sensibles exclus)
  function tableObjet(elements, max = 6) {
    const cles = new Map();
    for (const e of elements) for (const [k, v] of Object.entries(e || {})) {
      if (IGNORES.has(k) || k.startsWith("_") || SENSIBLE.test(k)) continue;
      const t = valeur(v); if (!t) continue;
      const c = cles.get(k) || { k, n: 0, l: 0, rang: cles.size }; c.n++; c.l += Math.min(t.length, 120); cles.set(k, c);
    }
    const toutes = [...cles.values()];
    const pr = c => { const i = PRIORITE.indexOf(c.k); return i < 0 ? 100 + c.rang : i; };
    const garde = toutes.slice().sort((a, b) => (pr(a) < 100 || pr(b) < 100 ? pr(a) - pr(b) : b.n - a.n || a.rang - b.rang)).slice(0, max);
    const colonnes = garde.map(c => ({ k: c.k, t: humain(c.k), w: Math.max(6, Math.min(40, c.l / Math.max(1, c.n))) }));
    return { colonnes, lignes: elements.map(e => colonnes.map(c => couper(valeur((e || {})[c.k])))), omis: Math.max(0, toutes.length - garde.length) };
  }
  // Date de mise à jour la plus récente d'une liste d'éléments publiés (majLe, AAAA-MM-JJ)
  const derniereMaj = l => (Array.isArray(l) ? l : l ? [l] : []).map(e => (e && e.majLe) || "").filter(Boolean).sort().pop() || "";
  const compter = v => Array.isArray(v) ? v.length : v && typeof v === "object" ? 1 : 0;

  /* ===================================================== PDF : polices standard, mesure du texte */
  const RG = [278,278,355,556,556,889,667,191,333,333,389,584,278,333,278,278,556,556,556,556,556,556,556,556,556,556,278,278,584,584,584,556,1015,667,667,722,722,667,611,778,722,278,500,667,556,833,722,778,667,778,722,667,611,722,667,944,667,667,611,278,278,278,469,556,333,556,556,500,556,556,278,556,556,222,222,500,222,833,556,556,556,556,333,500,278,556,500,722,500,500,500,334,260,334,584];
  const BD = [278,333,474,556,556,889,722,238,333,333,389,584,278,333,278,278,556,556,556,556,556,556,556,556,556,556,333,333,584,584,584,611,975,722,722,722,722,667,611,778,722,278,556,722,611,833,722,778,667,778,722,667,611,722,667,944,667,667,611,333,278,333,584,556,333,556,611,556,611,556,333,611,611,278,278,556,278,889,611,611,611,611,389,556,333,611,556,778,556,556,500,389,280,389,584];
  const SPE = { "€": 556, "…": 1000, "–": 556, "—": 1000, "‘": 278, "’": 278, "“": 500, "”": 500, "«": 556, "»": 556, "•": 350, "°": 400, "·": 278, "œ": 944, "Œ": 1000, "©": 737, "®": 737, "×": 584, "²": 333, "³": 333, "§": 556, " ": 278, "æ": 889, "Æ": 1000, "ß": 611, "™": 1000, "‰": 1000 };
  const CP = { "€": 0x80, "‚": 0x82, "ƒ": 0x83, "„": 0x84, "…": 0x85, "†": 0x86, "‡": 0x87, "ˆ": 0x88, "‰": 0x89, "Š": 0x8A, "‹": 0x8B, "Œ": 0x8C, "Ž": 0x8E, "‘": 0x91, "’": 0x92, "“": 0x93, "”": 0x94, "•": 0x95, "–": 0x96, "—": 0x97, "˜": 0x98, "™": 0x99, "š": 0x9A, "›": 0x9B, "œ": 0x9C, "ž": 0x9E, "Ÿ": 0x9F };
  const REMP = { " ": " ", " ": " ", " ": " ", " ": " ", " ": " ", "​": "", "→": "->", "←": "<-", "⇒": "=>", "≥": ">=", "≤": "<=", "≠": "!=", "✓": "v", "✔": "v", "✗": "x", "✘": "x", "−": "-", "‑": "-", "‐": "-", "″": "\"", "′": "'" };
  function texte(v) {
    let o = "";
    for (const ch of String(v ?? "").normalize("NFC")) {
      const c = ch.codePointAt(0);
      if (c === 9) o += " ";
      else if (c < 32) continue;
      else if (c < 127 || (c >= 0xA0 && c <= 0xFF) || CP[ch]) o += ch;
      else if (ch in REMP) o += REMP[ch];
      else if (/\p{Extended_Pictographic}|[︀-️‍⃣]|\p{M}/u.test(ch)) continue;
      else { const b = ch.normalize("NFD")[0]; o += b.charCodeAt(0) < 127 ? b : "?"; }
    }
    return o;
  }
  const larg = (ch, gras) => { const c = ch.charCodeAt(0); if (c >= 32 && c < 127) return (gras ? BD : RG)[c - 32]; if (SPE[ch]) return SPE[ch];
    const b = ch.normalize("NFD").charCodeAt(0); return b >= 32 && b < 127 ? (gras ? BD : RG)[b - 32] : 600; };
  const mesure = (t, f, z) => { let w = 0; for (const ch of t) w += larg(ch, f === "B"); return w * z / 1000; };
  const lit = t => { let o = "("; for (const ch of t) { const c = CP[ch] || ch.charCodeAt(0); if (ch === "\\" || ch === "(" || ch === ")") o += "\\" + ch; else if (c < 32 || c > 126) o += "\\" + c.toString(8).padStart(3, "0"); else o += ch; } return o + ")"; };
  const coul = c => c.map(v => (+v).toFixed(3)).join(" "), n2 = v => (+v).toFixed(2);
  const NAVY = [0.12, 0.22, 0.39], ENCRE = [0.1, 0.12, 0.15], GRIS = [0.42, 0.45, 0.5], BLANC = [1, 1, 1], ROUGE = [0.75, 0, 0];
  const hex = h => /^#?[0-9a-f]{6}$/i.test(h || "") ? [0, 2, 4].map(i => parseInt(h.replace("#", "").slice(i, i + 2), 16) / 255) : null;
  // Morceau de texte : { t, f (R gras B italique I), s (taille), c (couleur) } ; { br } : retour à la ligne
  const m = (t, f = "R", s = 9, c = ENCRE) => ({ t: String(t ?? ""), f, s, c });

  // Découpe en lignes d'une largeur donnée (mots trop longs coupés) ; [{ m: [segments], h, w }]
  function lignes(ms, largeur, base) {
    const out = []; let l = [], x = 0, esp = null;
    const fin = () => { out.push({ m: l, w: x }); l = []; x = 0; esp = null; };
    for (const r of ms) {
      if (r.br) { fin(); continue; }
      if (r.img) { if (l.length) fin(); const k = r.w > largeur ? largeur / r.w : 1, im = { ...r, w: r.w * k, h: r.h * k }; out.push({ m: [im], w: im.w, img: true }); continue; }
      for (const p of texte(r.t).split(/( +)/)) {
        if (!p) continue;
        if (/^ +$/.test(p)) { if (l.length) esp = { t: " ", f: r.f, s: r.s, c: r.c, w: mesure(" ", r.f, r.s) }; continue; }
        let mot = p, w = mesure(mot, r.f, r.s);
        if (l.length && x + (esp ? esp.w : 0) + w > largeur) fin();
        while (w > largeur - x && mot.length > 1) {
          let k = 1; while (k < mot.length - 1 && mesure(mot.slice(0, k + 1), r.f, r.s) <= largeur - x) k++;
          const a = mot.slice(0, k); if (esp && l.length) { l.push(esp); x += esp.w; } esp = null; l.push({ t: a, f: r.f, s: r.s, c: r.c, w: mesure(a, r.f, r.s) }); x += mesure(a, r.f, r.s); fin();
          mot = mot.slice(k); w = mesure(mot, r.f, r.s);
        }
        if (esp && l.length) { l.push(esp); x += esp.w; } esp = null;
        l.push({ t: mot, f: r.f, s: r.s, c: r.c, w }); x += w;
      }
    }
    if (l.length || !out.length) out.push({ m: l, w: x });
    return out.map(o => ({ ...o, h: o.img ? o.m[0].h + 2 : Math.max(base, ...o.m.map(e => e.s || 0)) * 1.25 }));
  }
  const hauteur = ls => ls.reduce((a, b) => a + b.h, 0);

  /* ===================================================== PDF : document
     creer({ titre, gabarit, valeurs }) : gabarit = modèle Word lu par lireModele(), sinon en-tête simple.
     Méthodes : h1, h2, h3, p, kv, table, alerte, saut ; blob() rend le PDF (en-tête et pied posés page par page, total connu). */
  function creer({ titre = "", gabarit = null, valeurs = {}, defaut = {} } = {}) {
    const W = 595.28, H = 841.89, pages = [];
    const g = gabarit;
    const tw = v => v / 20;                                   // twips → points
    const M = g ? tw(g.marges.left) : 48, MD = g ? tw(g.marges.right) : 48, LARG = W - M - MD;
    // Blocs d'en-tête et de pied de page, balises remplacées ; la hauteur de l'en-tête (page 1) fixe le haut du texte
    const valeursPage = (p, n) => ({ ...valeurs, __PAGE: String(p), __PAGES: String(n) });
    const tete = (p, n) => g ? zone(g.entete, valeursPage(p, n)) : zoneDefaut(true, p, n);
    const pied = (p, n) => g ? zone(g.pied, valeursPage(p, n)) : zoneDefaut(false, p, n);
    function zoneDefaut(haut, p, n) {
      const z = 8;
      if (haut) return [{ tbl: { bord: false, rangs: [[{ w: LARG * 0.6, paras: [{ align: "left", segs: [m(defaut.gauche || "", "B", z, GRIS)] }] }, { w: LARG * 0.4, paras: [{ align: "right", segs: [m(defaut.droite || "", "R", z, GRIS)] }] }]] }, filet: true }];
      return [{ p: { align: "center", segs: [m(valeurs.CLASSIFICATION || "", "B", z, ROUGE)] } }, { p: { align: "right", segs: [m(`Page ${p} sur ${n}`, "R", z, GRIS)] } }];
    }
    const hTete = hauteurZone(tete(1, 1)), hPied = hauteurZone(pied(1, 1));
    const yTete = g ? H - tw(g.marges.header) : H - 30;
    const HAUT = Math.min(g ? H - tw(g.marges.top) : H - 64, yTete - hTete - 10);
    const yPied = g ? tw(g.marges.footer) : 26;
    const BAS = Math.max(g ? tw(g.marges.bottom) : 56, yPied + hPied + 10);
    let ops = null, y = 0;
    const page = () => { ops = []; pages.push(ops); y = HAUT; };
    const garder = h => { if (!ops) page(); else if (y - h < BAS && y < HAUT) page(); };
    const ecrire = (o, x, yy, t, f, z, c) => { if (t) o.push(`BT /F${{ R: 1, B: 2, I: 3 }[f] || 1} ${n2(z)} Tf ${coul(c || ENCRE)} rg ${n2(x)} ${n2(yy)} Td ${lit(texte(t))} Tj ET`); };
    function ligne(o, l, x, yHaut, largeur = 0, align = "left") {
      const dx = align === "center" ? (largeur - l.w) / 2 : align === "right" ? largeur - l.w : 0;
      if (l.img) { const im = l.m[0]; o.push(`q ${n2(im.w)} 0 0 ${n2(im.h)} ${n2(x + Math.max(0, dx))} ${n2(yHaut - im.h - 1)} cm /${im.img} Do Q`); return; }
      let xx = x + Math.max(0, dx); const yb = yHaut - l.h + l.h * 0.24;
      // Morceaux contigus de même style regroupés : une chaîne par groupe (texte copiable, fichier plus léger)
      let g = null;
      for (const e of l.m) {
        if (g && g.f === e.f && g.s === e.s && g.c === e.c) { g.t += e.t; g.w += e.w; continue; }
        if (g) { ecrire(o, xx, yb, g.t, g.f, g.s, g.c); xx += g.w; }
        g = { ...e };
      }
      if (g) ecrire(o, xx, yb, g.t, g.f, g.s, g.c);
    }
    // Zones (en-tête, pied) : paragraphes et tableaux du modèle
    function zone(blocs, val) {
      const sub = t => String(t).replace(/\{\{\s*([A-Z_]+)\s*\}\}/g, (x, k) => String(val[k] ?? ""));
      return blocs.map(b => b.p ? { p: para(b.p, val, sub) } : { tbl: { bord: b.tbl.bord, rangs: b.tbl.rangs.map(r => r.map(c => ({ w: c.w, paras: c.paras.map(p => para(p, val, sub)) }))) } });
    }
    function para(p, val, sub) {
      return { align: p.align, segs: p.segs.map(s => s.img || s.br ? s : s.champ ? m(s.champ === "page" ? val.__PAGE : val.__PAGES, "R", s.s || 8, s.c || ENCRE) : m(sub(s.t), s.f, s.s, s.c)) };
    }
    function hauteurBlocs(paras, largeur) { return paras.reduce((a, p) => a + hauteur(lignes(p.segs, largeur, 8)), 0); }
    function largeursTbl(rangs) {
      const total = Math.max(...rangs.map(r => r.reduce((a, c) => a + (c.w || 0), 0)), 0);
      const n = Math.max(...rangs.map(r => r.length), 1);
      return r => r.map(c => total > 0 ? (c.w || 0) * (total > LARG ? LARG / total : 1) : LARG / n);
    }
    function hauteurZone(blocs) {
      let h = 0;
      for (const b of blocs) {
        if (b.p) h += hauteur(lignes(b.p.segs, LARG, 8));
        else { const lw = largeursTbl(b.tbl.rangs); for (const r of b.tbl.rangs) { const ws = lw(r); h += Math.max(...r.map((c, i) => hauteurBlocs(c.paras, ws[i] - 8)), 0) + 6; } }
        if (b.filet) h += 4;
      }
      return h;
    }
    function poserZone(o, blocs, yHaut) {
      let yy = yHaut;
      for (const b of blocs) {
        if (b.p) { for (const l of lignes(b.p.segs, LARG, 8)) { ligne(o, l, M, yy, LARG, b.p.align); yy -= l.h; } }
        else {
          const lw = largeursTbl(b.tbl.rangs);
          for (const r of b.tbl.rangs) {
            const ws = lw(r), h = Math.max(...r.map((c, i) => hauteurBlocs(c.paras, ws[i] - 8)), 0) + 6;
            let x = M;
            r.forEach((c, i) => {
              if (b.tbl.bord) o.push(`0 0 0 RG 0.5 w ${n2(x)} ${n2(yy - h)} ${n2(ws[i])} ${n2(h)} re S`);
              let yc = yy - 3 - (h - 6 - hauteurBlocs(c.paras, ws[i] - 8)) / 2;   // centré verticalement, comme le modèle
              for (const p of c.paras) for (const l of lignes(p.segs, ws[i] - 8, 8)) { ligne(o, l, x + 4, yc, ws[i] - 8, p.align); yc -= l.h; }
              x += ws[i];
            });
            yy -= h;
          }
        }
        if (b.filet) { yy -= 2; o.push(`0.75 0.75 0.75 RG 0.5 w ${n2(M)} ${n2(yy)} m ${n2(M + LARG)} ${n2(yy)} l S`); yy -= 2; }
      }
    }
    function paragraphe(ms, base, { avant = 0, apres = 4, align = "left" } = {}) {
      if (!ops) page(); y -= avant;
      for (const l of lignes(ms, LARG, base)) { garder(l.h); ligne(ops, l, M, y, LARG, align); y -= l.h; }
      y -= apres;
    }
    const api = {
      h1(t) { paragraphe([m(t, "B", 16, NAVY)], 16, { apres: 8 }); },
      h2(t) { garder(90); paragraphe([m(t, "B", 12, NAVY)], 12, { avant: 8, apres: 2 }); ops.push(`${coul(NAVY)} RG 0.6 w ${n2(M)} ${n2(y)} m ${n2(M + LARG)} ${n2(y)} l S`); y -= 6; },
      h3(t) { garder(70); paragraphe([m(t, "B", 10, NAVY)], 10, { avant: 5, apres: 2 }); },
      p(t, { s = 9, f = "R", c = ENCRE, align = "left" } = {}) { paragraphe(Array.isArray(t) ? t : [m(t, f, s, c)], s, { align }); },
      saut() { page(); },
      alerte(t) {
        const P = 8, ls = lignes(Array.isArray(t) ? t : [m(t, "R", 9)], LARG - 2 * P, 9), h = hauteur(ls) + 2 * P;
        garder(h + 6); y -= 3;
        ops.push(`1 0.93 0.93 rg 0.75 0 0 RG 0.9 w ${n2(M)} ${n2(y - h)} ${n2(LARG)} ${n2(h)} re B`);
        let yy = y - P; for (const l of ls) { ligne(ops, l, M + P, yy); yy -= l.h; }
        y -= h + 8;
      },
      kv(rangs) {
        const K = 150, P = 4; if (!ops) page(); y -= 2;
        for (const [k, v] of rangs) {
          const lk = lignes([m(k, "B", 9)], K - 2 * P, 9), lv = lignes(Array.isArray(v) ? v : [m(v, "R", 9)], LARG - K - 2 * P, 9), h = Math.max(hauteur(lk), hauteur(lv)) + 2 * P;
          garder(h);
          ops.push(`0.87 0.92 0.97 rg ${n2(M)} ${n2(y - h)} ${n2(K)} ${n2(h)} re f`);
          ops.push(`0.6 0.62 0.66 RG 0.5 w ${n2(M)} ${n2(y - h)} ${n2(LARG)} ${n2(h)} re S ${n2(M + K)} ${n2(y - h)} m ${n2(M + K)} ${n2(y)} l S`);
          let yk = y - P; for (const l of lk) { ligne(ops, l, M + P, yk); yk -= l.h; }
          let yv = y - P; for (const l of lv) { ligne(ops, l, M + K + P, yv); yv -= l.h; }
          y -= h;
        }
        y -= 8;
      },
      // Tableau : colonnes [{ t, w (poids) }], lignes [[texte | morceaux]] ; en-tête répété après chaque saut de page
      table(colonnes, rangs, { z = 8 } = {}) {
        if (!ops) page();
        const tot = colonnes.reduce((a, c) => a + (c.w || 1), 0), ws = colonnes.map(c => LARG * (c.w || 1) / tot), P = 3;
        const cellule = (v, i, f, c) => lignes(Array.isArray(v) ? v : [m(v, f, z, c)], ws[i] - 2 * P, z);
        const entete = () => {
          const ls = colonnes.map((c, i) => cellule(c.t, i, "B", BLANC)), h = Math.max(...ls.map(hauteur)) + 2 * P;
          garder(h + 14);
          ops.push(`${coul(NAVY)} rg ${n2(M)} ${n2(y - h)} ${n2(LARG)} ${n2(h)} re f`);
          let x = M; ls.forEach((l, i) => { let yy = y - P; for (const q of l) { ligne(ops, q, x + P, yy); yy -= q.h; } x += ws[i]; });
          y -= h;
        };
        entete();
        rangs.forEach((r, k) => {
          const ls = r.map((v, i) => cellule(v, i, "R", ENCRE)), h = Math.max(...ls.map(hauteur)) + 2 * P;
          if (y - h < BAS) { page(); entete(); }
          if (k % 2) ops.push(`0.96 0.97 0.98 rg ${n2(M)} ${n2(y - h)} ${n2(LARG)} ${n2(h)} re f`);
          ops.push(`0.7 0.72 0.76 RG 0.4 w ${n2(M)} ${n2(y - h)} ${n2(LARG)} ${n2(h)} re S`);
          let x = M; ls.forEach((l, i) => { if (i) ops.push(`${n2(x)} ${n2(y - h)} m ${n2(x)} ${n2(y)} l S`); let yy = y - P; for (const q of l) { ligne(ops, q, x + P, yy); yy -= q.h; } x += ws[i]; });
          y -= h;
        });
        y -= 8;
      },
      get pages() { return pages.length; },
      // Rendu : en-tête et pied de chaque page (numéros connus), images du modèle, polices standard
      blob() {
        if (!pages.length) page();
        const n = pages.length, objs = [], enc = new TextEncoder();
        const images = g ? g.images : {};
        const nomsImg = Object.keys(images);
        // 1 catalogue, 2 pages, 3-5 polices, 6 infos, puis images, puis contenus et pages
        const bin = [];   // [index, octets] pour les flux d'images (binaire)
        objs[1] = "<< /Type /Catalog /Pages 2 0 R >>";
        objs[3] = "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>";
        objs[4] = "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>";
        objs[5] = "<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Oblique /Encoding /WinAnsiEncoding >>";
        const d = new Date(), p2 = v => String(v).padStart(2, "0");
        objs[6] = `<< /Title ${lit(texte(titre))} /Producer ${lit("WerbSMSI")} /CreationDate (D:${d.getFullYear()}${p2(d.getMonth() + 1)}${p2(d.getDate())}${p2(d.getHours())}${p2(d.getMinutes())}${p2(d.getSeconds())}) >>`;
        let k = 7;
        const refImg = {};
        for (const nom of nomsImg) { const im = images[nom]; refImg[nom] = k; bin.push([k, im.jpeg]); objs[k++] = `<< /Type /XObject /Subtype /Image /Width ${im.px} /Height ${im.py} /ColorSpace /DeviceRGB /BitsPerComponent 8 /Filter /DCTDecode /Length ${im.jpeg.length} >>`; }
        const xo = nomsImg.length ? ` /XObject << ${nomsImg.map(x => `/${x} ${refImg[x]} 0 R`).join(" ")} >>` : "";
        const kids = [];
        pages.forEach((o, i) => {
          const z = [];
          poserZone(z, tete(i + 1, n), yTete);
          const pz = pied(i + 1, n); poserZone(z, pz, yPied + hauteurZone(pz));
          const flux = enc.encode([...z, ...o].join("\n"));
          const ic = k++; objs[ic] = { flux }; const ip = k++;
          objs[ip] = `<< /Type /Page /Parent 2 0 R /MediaBox [0 0 ${W} ${H}] /Resources << /Font << /F1 3 0 R /F2 4 0 R /F3 5 0 R >>${xo} >> /Contents ${ic} 0 R >>`;
          kids.push(ip);
        });
        objs[2] = `<< /Type /Pages /Kids [${kids.map(x => x + " 0 R").join(" ")}] /Count ${kids.length} >>`;
        const parts = [], offs = []; let pos = 0;
        const push = u => { parts.push(u); pos += u.length; };
        push(enc.encode("%PDF-1.4\n%âãÏÓ\n"));
        const binMap = new Map(bin);
        for (let i = 1; i < objs.length; i++) {
          offs[i] = pos;
          const o = objs[i];
          if (binMap.has(i)) { push(enc.encode(`${i} 0 obj\n${o}\nstream\n`)); push(binMap.get(i)); push(enc.encode("\nendstream\nendobj\n")); }
          else if (o && o.flux) { push(enc.encode(`${i} 0 obj\n<< /Length ${o.flux.length} >>\nstream\n`)); push(o.flux); push(enc.encode("\nendstream\nendobj\n")); }
          else push(enc.encode(`${i} 0 obj\n${o}\nendobj\n`));
        }
        const xref = pos;
        let t = `xref\n0 ${objs.length}\n0000000000 65535 f \n`;
        for (let i = 1; i < objs.length; i++) t += String(offs[i]).padStart(10, "0") + " 00000 n \n";
        t += `trailer\n<< /Size ${objs.length} /Root 1 0 R /Info 6 0 R >>\nstartxref\n${xref}\n%%EOF\n`;
        push(enc.encode(t));
        return new Blob(parts, { type: "application/pdf" });
      },
    };
    return api;
  }

  /* ===================================================== modèle Word (.docx / .dotx) → en-tête et pied de page */
  const WNS = "http://schemas.openxmlformats.org/wordprocessingml/2006/main";
  const RNS = "http://schemas.openxmlformats.org/officeDocument/2006/relationships";
  async function inflate(data) {
    const f = new Blob([data]).stream().pipeThrough(new DecompressionStream("deflate-raw"));
    return new Uint8Array(await new Response(f).arrayBuffer());
  }
  async function lireZip(buf) {
    const u = new Uint8Array(buf), v = new DataView(u.buffer, u.byteOffset, u.byteLength), td = new TextDecoder();
    let e = -1;
    for (let i = u.length - 22; i >= Math.max(0, u.length - 65557); i--) if (v.getUint32(i, true) === 0x06054b50) { e = i; break; }
    if (e < 0) throw new Error("Ce fichier n'est pas un document Word (.docx ou .dotx).");
    const n = v.getUint16(e + 10, true); let p = v.getUint32(e + 16, true);
    const fichiers = new Map();
    for (let k = 0; k < n; k++) {
      if (v.getUint32(p, true) !== 0x02014b50) throw new Error("Archive du modèle illisible.");
      const methode = v.getUint16(p + 10, true), taille = v.getUint32(p + 20, true), ln = v.getUint16(p + 28, true), lx = v.getUint16(p + 30, true), lc = v.getUint16(p + 32, true);
      const local = v.getUint32(p + 42, true), nom = td.decode(u.subarray(p + 46, p + 46 + ln));
      const debut = local + 30 + v.getUint16(local + 26, true) + v.getUint16(local + 28, true);
      fichiers.set(nom, { methode, data: u.subarray(debut, debut + taille) });
      p += 46 + ln + lx + lc;
    }
    return {
      noms: [...fichiers.keys()],
      async octets(nom) { const f = fichiers.get(nom); if (!f) return null; if (f.methode === 0) return f.data; if (f.methode === 8) return inflate(f.data); throw new Error("Compression du modèle non prise en charge."); },
      async texte(nom) { const b = await this.octets(nom); return b ? td.decode(b) : null; },
    };
  }
  const xml = t => new DOMParser().parseFromString(t, "application/xml");
  const enfants = (el, nom) => el ? [...el.childNodes].filter(c => c.nodeType === 1 && c.localName === nom) : [];
  const enfant = (el, nom) => enfants(el, nom)[0] || null;
  const attr = (el, a, ns = WNS) => el ? el.getAttributeNS(ns, a) ?? el.getAttribute((ns === WNS ? "w:" : "r:") + a) : null;
  const chemin = (base, cible) => { const p = (base + cible).split("/"), o = []; p.forEach(x => { if (x === "..") o.pop(); else if (x && x !== ".") o.push(x); }); return o.join("/"); };
  async function relations(zip, nom) {
    const t = await zip.texte(nom), r = {}; if (!t) return r;
    [...xml(t).getElementsByTagName("Relationship")].forEach(x => { r[x.getAttribute("Id")] = x.getAttribute("Target"); });
    return r;
  }
  // Image du modèle → JPEG (fond blanc : le PDF ne garde pas la transparence) ; null si illisible
  async function versJpeg(octets, mime) {
    try {
      const bmp = await createImageBitmap(new Blob([octets], { type: mime }));
      const c = document.createElement("canvas"); c.width = bmp.width; c.height = bmp.height;
      const x = c.getContext("2d"); x.fillStyle = "#fff"; x.fillRect(0, 0, c.width, c.height); x.drawImage(bmp, 0, 0);
      const b = await new Promise(r => c.toBlob(r, "image/jpeg", 0.92));
      return b ? { jpeg: new Uint8Array(await b.arrayBuffer()), px: c.width, py: c.height } : null;
    } catch (e) { return null; }
  }
  function styleRun(rPr) {
    const s = { f: "R", s: 8, c: ENCRE };
    if (!rPr) return s;
    if (enfant(rPr, "b") && attr(enfant(rPr, "b"), "val") !== "0") s.f = "B";
    else if (enfant(rPr, "i") && attr(enfant(rPr, "i"), "val") !== "0") s.f = "I";
    const c = hex(attr(enfant(rPr, "color"), "val")); if (c) s.c = c;
    const z = Number(attr(enfant(rPr, "sz"), "val")); if (z) s.s = z / 2;
    return s;
  }
  async function paragrapheWord(p, ctx) {
    const segs = []; let dansChamp = false, instr = "", st = { f: "R", s: 8, c: ENCRE };
    const champ = i => /\bNUMPAGES\b/.test(i) ? "pages" : /\bPAGE\b/.test(i) ? "page" : null;
    const parcourir = async (el, s) => {
      for (const n of [...el.childNodes].filter(c => c.nodeType === 1)) {
        if (n.localName === "r") { await parcourir(n, styleRun(enfant(n, "rPr"))); continue; }
        if (n.localName === "fldSimple") { const c = champ(attr(n, "instr") || ""); if (c) segs.push({ champ: c, ...s }); continue; }
        if (["hyperlink", "smartTag", "ins", "sdt", "sdtContent"].includes(n.localName)) { await parcourir(n, s); continue; }
        if (n.localName === "fldChar") { const t = attr(n, "fldCharType"); if (t === "begin") { dansChamp = true; instr = ""; } else if (t === "separate") { const c = champ(instr); if (c) segs.push({ champ: c, ...s }); } else if (t === "end") dansChamp = false; continue; }
        if (n.localName === "instrText") { instr += n.textContent; continue; }
        if (dansChamp) continue;
        if (n.localName === "t") segs.push({ t: n.textContent, ...s });
        else if (n.localName === "tab") segs.push({ t: " ", ...s });
        else if (n.localName === "br") segs.push({ br: true });
        else if (n.localName === "drawing") {
          const blip = n.getElementsByTagNameNS("http://schemas.openxmlformats.org/drawingml/2006/main", "blip")[0], ext = n.getElementsByTagNameNS("http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing", "extent")[0];
          const id = blip && (blip.getAttributeNS(RNS, "embed") || blip.getAttribute("r:embed")), cible = id && ctx.rels[id];
          if (cible) {
            const nom = chemin(ctx.base, cible), mime = /\.png$/i.test(nom) ? "image/png" : /\.jpe?g$/i.test(nom) ? "image/jpeg" : /\.gif$/i.test(nom) ? "image/gif" : null;
            if (mime) {
              if (!ctx.images[nom]) { const o = await ctx.zip.octets(nom); const j = o && await versJpeg(o, mime); if (j) ctx.images[nom] = { ...j, cle: "Im" + (Object.keys(ctx.images).length + 1) }; }
              const im = ctx.images[nom];
              if (im) { const w = ext ? Number(ext.getAttribute("cx")) / 12700 : im.px * 0.75, h = ext ? Number(ext.getAttribute("cy")) / 12700 : im.py * 0.75; segs.push({ img: im.cle, w, h }); }
            }
          }
        }
      }
    };
    await parcourir(p, st);
    // Word coupe souvent « {{PROJET}} » en plusieurs morceaux : textes contigus regroupés avant le remplacement des balises
    const out = [];
    for (const x of segs) { const d = out[out.length - 1]; if (x.t !== undefined && d && d.t !== undefined && (d.t + x.t).includes("{{") && !/\}\}\s*$/.test(d.t)) d.t += x.t; else out.push(Object.assign({}, x)); }
    const jc = attr(enfant(enfant(p, "pPr"), "jc"), "val");
    return { align: jc === "center" ? "center" : jc === "right" || jc === "end" ? "right" : "left", segs: out };
  }
  const visible = p => p.segs.some(x => x.img || x.champ || (x.t || "").trim());
  async function blocsWord(el, ctx) {
    const out = [];
    for (const n of [...el.childNodes].filter(c => c.nodeType === 1)) {
      if (n.localName === "p") { const p = await paragrapheWord(n, ctx); if (visible(p)) out.push({ p }); }
      else if (n.localName === "tbl") {
        const bord = [...n.getElementsByTagNameNS(WNS, "tblBorders")].some(b => [...b.childNodes].some(c => c.nodeType === 1 && !["none", "nil", null].includes(attr(c, "val"))))
          || /TableGrid/i.test(attr(enfant(enfant(n, "tblPr"), "tblStyle"), "val") || "");
        const rangs = [];
        for (const tr of enfants(n, "tr")) {
          const r = [];
          for (const tc of enfants(tr, "tc")) {
            const paras = [];
            for (const q of enfants(tc, "p")) { const p = await paragrapheWord(q, ctx); if (visible(p)) paras.push(p); }
            r.push({ w: (Number(attr(enfant(enfant(tc, "tcPr"), "tcW"), "w")) || 0) / 20, paras });
          }
          rangs.push(r);
        }
        out.push({ tbl: { bord, rangs } });
      }
    }
    return out;
  }
  /* Modèle Word → { marges (twips), entete, pied, images, balises }. Seuls l'en-tête et le pied de page courants sont repris. */
  async function lireModele(octets) {
    const zip = await lireZip(octets);
    const doc = await zip.texte("word/document.xml");
    if (!doc) throw new Error("Ce fichier n'est pas un document Word valide.");
    const d = xml(doc), sect = [...d.getElementsByTagNameNS(WNS, "sectPr")].pop() || null;
    const rels = await relations(zip, "word/_rels/document.xml.rels");
    const pgMar = enfant(sect, "pgMar"), g = (a, def) => Number(attr(pgMar, a)) || def;
    const marges = { top: g("top", 1417), bottom: g("bottom", 1417), left: g("left", 1134), right: g("right", 1134), header: g("header", 708), footer: g("footer", 708) };
    const images = {}, res = { marges, entete: [], pied: [], images: {}, balises: [] };
    for (const tag of ["headerReference", "footerReference"]) {
      const r = enfants(sect, tag).find(x => (attr(x, "type") || "default") === "default"); if (!r) continue;
      const path = rels[attr(r, "id", RNS)]; if (!path) continue;
      const full = chemin("word/", path), t = await zip.texte(full); if (!t) continue;
      const base = full.replace(/[^/]+$/, "");
      const ctx = { zip, base, rels: await relations(zip, base + "_rels/" + full.split("/").pop() + ".rels"), images };
      res[tag === "headerReference" ? "entete" : "pied"] = await blocsWord(xml(t).documentElement, ctx);
      (t.replace(/<[^>]+>/g, "").match(/\{\{\s*[A-Z_]+\s*\}\}/g) || []).forEach(x => { const k = x.replace(/[{}\s]/g, ""); if (!res.balises.includes(k)) res.balises.push(k); });
    }
    for (const im of Object.values(images)) res.images[im.cle] = im;
    return res;
  }
  // Le modèle doit porter la mention de diffusion : sinon elle est ajoutée au pied de page
  function avecClassification(gabarit) {
    if (!gabarit || gabarit.balises.includes("CLASSIFICATION")) return gabarit;
    return { ...gabarit, pied: [{ p: { align: "center", segs: [{ t: "{{CLASSIFICATION}}", f: "B", s: 8, c: ROUGE }] } }, ...gabarit.pied] };
  }
  // Numéro de page toujours présent : ajouté si le modèle n'en a pas
  function avecPagination(gabarit) {
    if (!gabarit) return gabarit;
    const a = JSON.stringify(gabarit.pied).includes('"champ"') || JSON.stringify(gabarit.entete).includes('"champ"');
    return a ? gabarit : { ...gabarit, pied: [...gabarit.pied, { p: { align: "right", segs: [{ t: "Page ", f: "R", s: 8, c: GRIS }, { champ: "page", s: 8, c: GRIS }, { t: " sur ", f: "R", s: 8, c: GRIS }, { champ: "pages", s: 8, c: GRIS }] } }] };
  }
  const preparer = g => avecPagination(avecClassification(g));

  /* ===================================================== détail d'une base (annexe Excel automatique)
     Le portail lit la base dans l'espace (droits du dossier) et en tire des feuilles, sans connaître le module : tableau d'éléments
     (liste d'objets), fiches par identifiant (objet dont les valeurs sont des objets), rubrique de champs (objet de valeurs simples),
     jusqu'à deux niveaux. Jamais repris : journal, verrou, intégrité, comptes, modèles et pièces embarqués, champs sensibles (mots de passe,
     empreintes, jetons), contenus binaires ; textes coupés à 1 000 caractères, 5 000 lignes par feuille. */
  const FAMILLE_MODULE = { werbgouvernance: "gouvernance", werbmap: "cartographie", werbcartosi: "cartographie", werbassets: "conformite", werbebios: "risques",
    werbnis2: "conformite", werbiec62443: "conformite", werbpresta: "fournisseurs", werbexploitation: "exploitation", werbexploitad: "acces", werbrecette: "controle",
    werbpentest: "controle", werbveille: "controle", werbpcr: "continuite", werbacademie: "sensibilisation", werbcyberarcade: "sensibilisation", werbdoctech: "exploitation", werbrgpd: "conformite" };
  const BASE_EXCLUS = new Set(["format", "schema", "famille", "meta", "verrou", "journal", "integrite", "signature", "comptes", "modeles", "pieces", "fichiers", "medias", "images", "logo", "versions", "brouillon"]);
  const cellule = v => {
    if (v === null || v === undefined) return "";
    if (typeof v === "string") return /^data:[^;]+;base64,/.test(v) || (v.length > 2000 && /^[A-Za-z0-9+/=\s]+$/.test(v)) ? "[contenu binaire non repris]" : (v.length > 1000 ? v.slice(0, 999) + "…" : v);
    if (typeof v === "number" || typeof v === "boolean") return typeof v === "boolean" ? (v ? "oui" : "non") : v;
    return couper(valeur(v), 1000);
  };
  const objet = v => v && typeof v === "object" && !Array.isArray(v);
  // Base JSON → [{ nom, type: "table" | "champs", colonnes, lignes }] (lignes : tableaux de cellules)
  function feuillesBase(json) {
    const racine = objet(json && json.data) ? json.data : json, out = [];
    const table = (nom, elements, cle = null) => {
      const cols = [];
      elements.slice(0, 5000).forEach(([, e]) => Object.keys(e).forEach(k => { if (!cols.includes(k) && !k.startsWith("_") && !SENSIBLE.test(k) && !BASE_EXCLUS.has(k)) cols.push(k); }));
      if (!cols.length) return;
      out.push({ nom, type: "table", colonnes: [...(cle ? [cle] : []), ...cols.map(humain)],
        lignes: elements.slice(0, 5000).map(([id, e]) => [...(cle ? [id] : []), ...cols.map(k => cellule(e[k]))]), tronque: elements.length > 5000 ? elements.length : 0 });
    };
    const parcourir = (o, chemin, niveau) => {
      const champs = [];
      for (const [k, v] of Object.entries(o)) {
        if (k.startsWith("_") || SENSIBLE.test(k) || (niveau === 0 && BASE_EXCLUS.has(k))) continue;
        const nom = chemin ? `${chemin} › ${humain(k)}` : humain(k);
        if (Array.isArray(v)) {
          if (v.length && v.every(objet)) table(nom, v.map((e, i) => [i + 1, e]));
          else if (v.length) champs.push([humain(k), couper(valeur(v), 1000)]);
        } else if (objet(v)) {
          const vals = Object.values(v);
          if (vals.length && vals.every(objet)) table(nom, Object.entries(v), "Identifiant");
          else if (niveau < 2) parcourir(v, nom, niveau + 1);
        } else if (v !== null && v !== "" && v !== undefined) champs.push([humain(k), cellule(v)]);
      }
      if (champs.length) out.push({ nom: chemin || "Champs", type: "champs", colonnes: ["Champ", "Valeur"], lignes: champs });
    };
    if (objet(racine)) parcourir(racine, "", 0);
    return out;
  }

  /* ===================================================== noms de fichiers et de dossiers (sans accents ni caractères réservés) */
  const nomSur = (t, n = 60) => String(t || "").normalize("NFD").replace(/[̀-ͯ]/g, "").replace(/[^A-Za-z0-9._-]+/g, "-").replace(/-+/g, "-").replace(/^[-.]+|[-.]+$/g, "").slice(0, n) || "SANS-NOM";
  const n2c = n => String(n).padStart(2, "0");

  return Object.freeze({ FAMILLES, PROFILS, profil, referentiel, correspondance, famillesDuProfil, libObjet, tableObjet, derniereMaj, compter,
    creer, m, couleurs: { NAVY, GRIS, ROUGE, ENCRE }, lireModele, lireZip, preparer, nomSur, n2c, humain, feuillesBase, FAMILLE_MODULE });
})();
window.WerbAudit = WerbAudit;
