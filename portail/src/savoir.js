/*! WerbSavoir – Développé par @WerbHat */
/* Lecteur-éditeur du recueil WerbSavoir (composant commun) : le même code sert à la page « WerbSavoir » du portail WerbSMSI et au fichier
   autonome WerbSavoir.html du dépôt. Prérequis : WerbSocle (esc, markdown) et WerbGuides (rendu Markdown).
   - Le dossier du recueil se choisit une fois par poste (showDirectoryPicker) ; la poignée est gardée dans IndexedDB du navigateur.
     Rien n'est écrit ailleurs : aucun lien avec l'espace WerbSMSI.
   - Navigateur : arborescence repliable, recherche plein texte, filtres (niveau, public, statut, « À VÉRIFIER »), fiches récentes.
   - Lecture : en-tête YAML en pastilles, liens Obsidian [[fiche]] et [[fiche|libellé]] cliquables (fiche absente signalée), rétroliens.
   - Édition explicite : ✏️ Modifier ouvre l'éditeur commun du socle ; enregistrement dans le fichier, conflit signalé si le fichier a changé. */
const WerbSavoirApp = (() => {
  const esc = t => (typeof WerbSocle !== "undefined" && WerbSocle.esc ? WerbSocle.esc(t) : String(t ?? "").replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]));
  const norm = s => String(s ?? "").normalize("NFD").replace(/\p{M}/gu, "").toLowerCase().replace(/[\s_-]+/g, "_").trim();
  const IGNORES = new Set(["outils", "assets", "node_modules"]), FICHES_NON = /^(readme|changelog|license|licence)\.md$/i;
  const STYLE = `
.sv{display:grid;grid-template-columns:minmax(260px,340px) 1fr;gap:14px;align-items:start;color:var(--ink,#1d2330)}
.sv-nav,.sv-fiche{background:var(--card,#fff);border:1px solid var(--line,#dfe3ea);border-radius:8px;padding:12px}
.sv-nav{position:sticky;top:8px;max-height:calc(100vh - 90px);overflow:auto}
.sv h2{margin:0 0 6px;font-size:16px}.sv .sv-muted{color:var(--muted,#5d6676);font-size:12px}
.sv-nav input[type=search],.sv-nav select{width:100%;box-sizing:border-box;margin:3px 0}
.sv-filtres{display:grid;grid-template-columns:1fr 1fr;gap:4px}.sv-filtres label{font-size:12px}
.sv details{margin:2px 0}.sv summary{cursor:pointer;font-weight:600;font-size:13px}.sv details details{margin-left:10px}.sv details a{display:block;margin-left:12px}
.sv a.sv-f{display:block;padding:2px 6px;border-radius:5px;text-decoration:none;color:inherit;font-size:13px;cursor:pointer}.sv a.sv-f:hover{background:var(--info-bg,#e8eef9)}
.sv a.sv-f.on{background:var(--info-bg,#e8eef9);font-weight:700;box-shadow:inset 3px 0 0 var(--navy-2,#2e5090)}
.sv-pastille{display:inline-block;font-size:11px;padding:0 7px;border-radius:9px;background:var(--na-bg,#eceff3);margin:0 3px 3px 0;white-space:nowrap}
.sv-pastille.E{background:#e3f3e5;color:#1d6631}.sv-pastille.R{background:#fff4d6;color:#7f5300}.sv-pastille.U{background:#fde7e5;color:#b3261e}.sv-pastille.v{background:#fde7e5;color:#b3261e;font-weight:700}
.sv-barre{display:flex;gap:6px;flex-wrap:wrap;align-items:center;margin:6px 0}.sv-barre .sv-esp{flex:1}
.sv-retro{margin-top:14px;padding-top:8px;border-top:1px solid var(--line,#dfe3ea)}.sv-vide{padding:30px;text-align:center;color:var(--muted,#5d6676)}
.sv-lien{font-size:12px;color:var(--muted,#5d6676);margin:4px 0}.sv .wg-absent{color:var(--ko,#b3261e);border-bottom:1px dashed}
@media (max-width:900px){.sv{grid-template-columns:1fr}.sv-nav{position:static;max-height:none}}`;
  const IDB = { base: "werbsavoir", table: "acces", cle: "dossier" };
  const idb = () => new Promise((ok, ko) => { const r = indexedDB.open(IDB.base, 1); r.onupgradeneeded = () => r.result.createObjectStore(IDB.table); r.onsuccess = () => ok(r.result); r.onerror = () => ko(r.error); });
  const idbLire = async () => { try { const d = await idb(); return await new Promise(ok => { const q = d.transaction(IDB.table).objectStore(IDB.table).get(IDB.cle); q.onsuccess = () => ok(q.result || null); q.onerror = () => ok(null); }); } catch (e) { return null; } };
  const idbEcrire = async v => { try { const d = await idb(); await new Promise(ok => { const t = d.transaction(IDB.table, "readwrite"); v ? t.objectStore(IDB.table).put(v, IDB.cle) : t.objectStore(IDB.table).delete(IDB.cle); t.oncomplete = ok; t.onerror = ok; }); } catch (e) { /* stockage refusé : le choix sera redemandé */ } };

  // En-tête YAML simple (clé: valeur ; les listes imbriquées, comme « sources », ne sont pas lues ici)
  function decouper(texte) {
    const t = String(texte).replace(/\r\n/g, "\n"), m = /^---\n([\s\S]*?)\n---\n?/.exec(t), meta = {};
    if (m) m[1].split("\n").forEach(l => { const k = /^([a-z_]+):\s*(.*)$/.exec(l); if (k) meta[k[1]] = k[2].replace(/^["']|["']$/g, "").trim(); });
    return { meta, corps: m ? t.slice(m[0].length) : t };
  }
  const liens = t => [...String(t).matchAll(/\[\[([^\]|#\n]+)(?:#[^\]|]*)?(?:\|[^\]]*)?\]\]/g)].map(x => norm(x[1].split("/").pop().replace(/\.md$/i, "")));
  // [[fiche]] et [[fiche|libellé]] → lien relatif traité par le moteur des guides (a.wg-int)
  const wikiVersMd = t => t.replace(/\[\[([^\]|#\n]+)(?:#[^\]|]*)?(?:\|([^\]\n]*))?\]\]/g, (m, nom, lib) => `[${(lib || nom).trim()}](<${nom.trim().replace(/\.md$/i, "")}.md>)`);

  function monter(racine, opts = {}) {
    if (!document.getElementById("sv-style")) document.head.appendChild(Object.assign(document.createElement("style"), { id: "sv-style", textContent: STYLE }));
    const E = { handle: null, fiches: [], info: null, cle: null, courante: null, edition: false, historique: [], q: "", niveau: "", public: "", statut: "", verifier: false, msg: "", attente: false, nonLu: [] };
    const dispo = typeof window.showDirectoryPicker === "function";

    async function lireDossier(dir, base, sortie, nonLus) {
      for await (const [nom, h] of dir.entries()) {
        if (nom.startsWith(".")) continue;
        if (h.kind === "directory") { if (!IGNORES.has(nom)) await lireDossier(h, base ? base + "/" + nom : nom, sortie, nonLus); continue; }
        if (!/\.md$/i.test(nom) || FICHES_NON.test(nom) && base.split("/").length <= 1) continue;
        try {
          const f = await h.getFile(), texte = await f.text(), d = decouper(texte), chemin = base ? base + "/" + nom : nom;
          sortie.push({ chemin, nom, cle: norm(nom.replace(/\.md$/i, "")), handle: h, texte, meta: d.meta, titre: d.meta.titre || nom.replace(/\.md$/i, "").replace(/_/g, " "), modif: f.lastModified, liens: liens(texte),
            verifier: /À VÉRIFIER/.test(texte), plat: norm(d.meta.titre || "") + " " + norm(d.corps) });
        } catch (e) { nonLus.push(base ? base + "/" + nom : nom); }
      }
    }
    async function analyser() {
      E.msg = "Lecture du dossier…"; dessiner();
      const sortie = [], nonLus = [];
      await lireDossier(E.handle, "", sortie, nonLus);
      sortie.sort((a, b) => a.chemin.localeCompare(b.chemin, "fr", { numeric: true }));
      E.fiches = sortie; E.nonLu = nonLus; E.info = null;
      try { E.info = JSON.parse(await (await (await E.handle.getFileHandle("savoir.json")).getFile()).text()); } catch (e) { /* recueil sans savoir.json */ }
      E.msg = ""; E.attente = false;
      if (!E.courante || !sortie.some(f => f.chemin === E.courante)) E.courante = (sortie.find(f => /(^|\/)Index\.md$/i.test(f.chemin)) || sortie[0] || {}).chemin || null;
      dessiner();
    }
    async function choisir() {
      try {
        const h = await window.showDirectoryPicker({ id: "werbsavoir", mode: "readwrite" });
        E.handle = h; await idbEcrire(h); await analyser();
      } catch (e) { if (e.name !== "AbortError") { E.msg = "Dossier inaccessible : " + e.message; dessiner(); } }
    }
    async function reprendre() {
      const h = await idbLire(); if (!h) { dessiner(); return; }
      E.handle = h;
      try {
        const p = await h.queryPermission({ mode: "readwrite" });
        if (p === "granted") { await analyser(); return; }
        E.attente = true;
      } catch (e) { E.handle = null; }
      dessiner();
    }
    async function autoriser() {
      try { if ((await E.handle.requestPermission({ mode: "readwrite" })) === "granted") { await analyser(); return; } } catch (e) { /* refus */ }
      E.msg = "Accès refusé : choisissez de nouveau le dossier."; dessiner();
    }
    async function oublier() { E.handle = null; E.fiches = []; E.info = null; E.courante = null; E.attente = false; await idbEcrire(null); dessiner(); }

    const trouver = c => E.fiches.find(f => f.chemin === c) || null;
    const parNom = cle => E.fiches.find(f => f.cle === cle) || E.fiches.find(f => norm(f.titre) === cle) || null;
    const retro = f => E.fiches.filter(x => x !== f && x.liens.includes(f.cle));
    const pastilles = m => [m.niveau && `<span class="sv-pastille ${m.niveau === "Essentiel" ? "E" : m.niveau === "Renforcé" ? "R" : "U"}" title="Niveau d'exigence">${esc(m.niveau)}</span>`,
      m.public && `<span class="sv-pastille" title="Public">${esc(m.public)}</span>`, m.statut && `<span class="sv-pastille" title="Statut">${esc(m.statut)}</span>`,
      m.date_verification && `<span class="sv-pastille" title="Date de vérification">vérifiée le ${esc(m.date_verification)}</span>`, m.version && `<span class="sv-pastille">v${esc(m.version)}</span>`].filter(Boolean).join("");
    const visibles = () => {
      const q = norm(E.q).replace(/_/g, " ").trim(), mots = q ? q.split(" ") : [];
      return E.fiches.filter(f => (!E.niveau || f.meta.niveau === E.niveau) && (!E.public || f.meta.public === E.public) && (!E.statut || f.meta.statut === E.statut) && (!E.verifier || f.verifier)
        && mots.every(m => f.plat.replace(/_/g, " ").includes(m) || norm(f.chemin).replace(/_/g, " ").includes(m)));
    };
    const filtre = () => E.q || E.niveau || E.public || E.statut || E.verifier;
    const titreDossier = d => { const x = ((E.info || {}).domaines || []).find(y => y.dossier === d); return x ? x.titre : d.replace(/^\d+_/, "").replace(/_/g, " "); };
    function arbre(liste) {
      const racineN = { d: {}, f: [] };
      liste.forEach(f => { let n = racineN; const parts = f.chemin.split("/").slice(0, -1); parts.forEach(p => { n = n.d[p] = n.d[p] || { d: {}, f: [] }; }); n.f.push(f); });
      const ouvert = c => !!E.courante && (E.courante === c || E.courante.startsWith(c + "/"));
      const rendu = (n, chemin, niv) => Object.keys(n.d).sort((a, b) => a.localeCompare(b, "fr", { numeric: true })).map(k => { const c = chemin ? chemin + "/" + k : k, nb = (function compte(x) { return x.f.length + Object.values(x.d).reduce((s, y) => s + compte(y), 0); })(n.d[k]);
        return `<details${ouvert(c) || niv === 0 && !E.courante ? " open" : ""}><summary>${esc(niv === 0 ? titreDossier(k) : k.replace(/_/g, " "))} <span class="sv-muted">(${nb})</span></summary>${rendu(n.d[k], c, niv + 1)}</details>`; }).join("")
        + n.f.map(f => `<a class="sv-f${f.chemin === E.courante ? " on" : ""}" data-sv-fiche="${esc(f.chemin)}">${esc(f.titre)}${f.verifier ? ' <span class="sv-pastille v" title="À VÉRIFIER">!</span>' : ""}</a>`).join("");
      return rendu(racineN, "", 0);
    }
    function nav() {
      const L = visibles(), opts = (champ, v) => [...new Set(E.fiches.map(f => f.meta[champ]).filter(Boolean))].sort((a, b) => a.localeCompare(b, "fr")).map(x => `<option${x === v ? " selected" : ""}>${esc(x)}</option>`).join("");
      return `<div class="sv-nav"><h2>📚 ${esc((E.info && E.info.produit) || "WerbSavoir")}</h2>
        <div class="sv-muted">${E.fiches.length} fiche(s)${E.info && E.info.version ? ` · recueil v${esc(E.info.version)}` : ""} · 📁 ${esc(E.handle.name)}</div>
        <div class="sv-barre"><button data-sv="choisir" title="Choisir un autre dossier">📂 Changer</button><button data-sv="relire" title="Relire le dossier">⟳</button><button data-sv="oublier" title="Oublier ce dossier sur ce poste">✕</button></div>
        <input type="search" data-sv-q placeholder="🔍 Rechercher (titre, contenu)" value="${esc(E.q)}" aria-label="Rechercher">
        <div class="sv-filtres"><select data-sv-f="niveau" aria-label="Niveau"><option value="">Niveau : tous</option>${opts("niveau", E.niveau)}</select>
          <select data-sv-f="public" aria-label="Public"><option value="">Public : tous</option>${opts("public", E.public)}</select>
          <select data-sv-f="statut" aria-label="Statut"><option value="">Statut : tous</option>${opts("statut", E.statut)}</select>
          <label><input type="checkbox" data-sv-verif${E.verifier ? " checked" : ""}> À VÉRIFIER</label></div>
        <div style="margin-top:8px" data-sv-arbre>${filtre() ? `<div class="sv-muted">${L.length} résultat(s)</div>${L.map(f => `<a class="sv-f${f.chemin === E.courante ? " on" : ""}" data-sv-fiche="${esc(f.chemin)}">${esc(f.titre)} <span class="sv-muted">${esc(f.chemin.split("/")[0].replace(/^\d+_/, "").replace(/_/g, " "))}</span></a>`).join("") || '<div class="sv-vide">Aucune fiche.</div>'}` : arbre(L)}</div>
        ${E.nonLu.length ? `<p class="sv-muted">⚠ Fichier(s) illisible(s) : ${esc(E.nonLu.join(", "))}</p>` : ""}</div>`;
    }
    function fiche() {
      const f = trouver(E.courante);
      if (!f) return `<div class="sv-fiche"><div class="sv-vide">${E.fiches.length ? "Choisissez une fiche dans la liste." : "Aucune fiche Markdown dans ce dossier."}</div></div>`;
      const d = decouper(f.texte), r = retro(f), i = E.historique.indexOf(f.chemin);
      const haut = `<div class="sv-barre"><button data-sv="retour"${E.historique.length > 1 ? "" : " disabled"} title="Fiche précédente">←</button><span class="sv-esp"></span>
        ${E.edition ? `<button class="primary" data-sv="enregistrer">💾 Enregistrer</button><button data-sv="annuler">Annuler</button>` : `<button data-sv="modifier">✏️ Modifier</button>`}</div>`;
      if (E.edition) return `<div class="sv-fiche" data-sv-edition>${haut}<div class="sv-lien">${esc(f.chemin)} — l'en-tête YAML est modifiable ; la date de vérification n'est pas changée automatiquement.</div>${WerbSocle.markdown.editeur({ texte: f.texte, id: "svTexte", idApercu: "svApercu" })}<p class="sv-muted" data-sv-msg>${esc(E.msg)}</p></div>`;
      return `<div class="sv-fiche" data-sv-lecture>${haut}<div>${pastilles(f.meta)}${f.verifier ? '<span class="sv-pastille v">À VÉRIFIER</span>' : ""}</div><div class="sv-lien">${esc(f.chemin)}</div>
        <div class="wg"><div class="wg-doc sv-corps" style="border:0;max-width:none">${WerbSocle.markdown.rendre(wikiVersMd(d.corps))}</div></div>
        <div class="sv-retro"><b>Fiches qui citent celle-ci</b> (${r.length}) ${r.map(x => `<a class="sv-f" data-sv-fiche="${esc(x.chemin)}">${esc(x.titre)}</a>`).join("") || '<span class="sv-muted">aucune</span>'}</div><p class="sv-muted" data-sv-msg>${esc(E.msg)}</p></div>`;
    }
    function accueil() {
      return `<div class="sv"><div class="sv-fiche" style="grid-column:1/-1"><h2>📚 WerbSavoir</h2>
        <p>Recueil de connaissances en cybersécurité : fondamentaux, techniques de mise en sécurité, niveaux d'exigence (Essentiel, Renforcé, Élevé). Il est <b>optionnel</b> et se garde dans un dossier de votre choix, en dehors de l'espace WerbSMSI.</p>
        ${opts.lien ? `<p>Téléchargement : <a href="${esc(opts.lien)}" target="_blank" rel="noopener noreferrer">${esc(opts.lien)}</a></p>` : ""}
        ${E.attente ? `<p>Dossier mémorisé : <b>${esc(E.handle.name)}</b>. Le navigateur demande de confirmer l'accès à chaque nouvelle session.</p><div class="sv-barre"><button class="primary" data-sv="autoriser">🔓 Autoriser l'accès</button><button data-sv="choisir">📂 Choisir un autre dossier</button></div>`
          : dispo ? `<ol><li>Téléchargez le dépôt (ZIP ou clone) dans le dossier de votre choix : disque local ou partage réseau.</li><li>Cliquez sur <b>📂 Sélectionner l'emplacement</b> et choisissez ce dossier.</li><li>Le choix est gardé dans <b>ce navigateur</b> : rien n'est copié ni écrit dans l'espace WerbSMSI.</li></ol><div class="sv-barre"><button class="primary" data-sv="choisir">📂 Sélectionner l'emplacement</button></div>`
            : `<p class="sv-vide">Ce navigateur ne permet pas d'ouvrir un dossier : utilisez Microsoft Edge ou Chrome.</p>`}
        <p class="sv-muted" data-sv-msg>${esc(E.msg)}</p></div></div>`;
    }
    function dessiner() {
      if (!E.handle || E.attente) { racine.innerHTML = accueil(); return; }
      const sel = racine.querySelector("[data-sv-q]"), focus = document.activeElement === sel, pos = sel ? sel.selectionStart : 0, navTop = (racine.querySelector(".sv-nav") || {}).scrollTop || 0;
      racine.innerHTML = `<div class="sv">${nav()}${fiche()}</div>`;
      const n = racine.querySelector(".sv-nav"); if (n) n.scrollTop = navTop;
      if (focus) { const s = racine.querySelector("[data-sv-q]"); if (s) { s.focus(); s.setSelectionRange(pos, pos); } }
    }
    function ouvrirFiche(c, historiser = true) {
      if (!trouver(c)) return;
      if (historiser) { E.historique = E.historique.filter(x => x !== c); E.historique.unshift(c); E.historique = E.historique.slice(0, 30); }
      E.courante = c; E.edition = false; E.msg = ""; dessiner();
      const z = racine.querySelector(".sv-fiche"); if (z) z.scrollIntoView({ block: "start" });
    }
    async function enregistrer() {
      const f = trouver(E.courante), texte = WerbSocle.markdown.texte("svTexte");
      if (!f) return;
      try {
        if ((await f.handle.requestPermission({ mode: "readwrite" })) !== "granted") throw new Error("accès en écriture refusé");
        const act = await f.handle.getFile();
        if (act.lastModified !== f.modif && !window.confirm("Ce fichier a été modifié sur le disque depuis son ouverture. Écraser ces modifications ?")) return;
        const w = await f.handle.createWritable(); await w.write(texte); await w.close();
        const nf = await f.handle.getFile(), d = decouper(texte);
        Object.assign(f, { texte, meta: d.meta, titre: d.meta.titre || f.titre, modif: nf.lastModified, liens: liens(texte), verifier: /À VÉRIFIER/.test(texte), plat: norm(d.meta.titre || "") + " " + norm(d.corps) });
        E.edition = false; E.msg = "Fiche enregistrée."; dessiner();
      } catch (e) { E.msg = "Enregistrement impossible : " + e.message; const m = racine.querySelector("[data-sv-msg]"); if (m) m.textContent = E.msg; }
    }

    racine.addEventListener("click", async e => {
      const f = e.target.closest("[data-sv-fiche]"); if (f) { e.preventDefault(); ouvrirFiche(f.dataset.svFiche); return; }
      const l = e.target.closest("a.wg-int");
      if (l && racine.contains(l)) { e.preventDefault(); const cible = parNom(norm(decodeURIComponent(String(l.dataset.werbPage || "")).split("/").pop().replace(/\.md$/i, ""))); if (cible) ouvrirFiche(cible.chemin); return; }
      const b = e.target.closest("[data-sv]"); if (!b) return;
      const a = b.dataset.sv;
      if (a === "choisir") await choisir();
      else if (a === "autoriser") await autoriser();
      else if (a === "relire") await analyser();
      else if (a === "oublier") { if (window.confirm("Oublier ce dossier sur ce poste ? Les fiches ne sont pas supprimées.")) await oublier(); }
      else if (a === "retour") { E.historique.shift(); const c = E.historique[0]; if (c) ouvrirFiche(c, false); }
      else if (a === "modifier") { E.edition = true; E.msg = ""; dessiner(); }
      else if (a === "annuler") { E.edition = false; E.msg = ""; dessiner(); }
      else if (a === "enregistrer") await enregistrer();
    });
    racine.addEventListener("input", e => { if (e.target.matches("[data-sv-q]")) { E.q = e.target.value; dessiner(); } });
    racine.addEventListener("change", e => {
      if (e.target.dataset.svF) { E[e.target.dataset.svF] = e.target.value; dessiner(); }
      else if (e.target.matches("[data-sv-verif]")) { E.verifier = e.target.checked; dessiner(); }
    });
    // Liens [[ ]] vers une fiche absente : signalés (le moteur des guides ne connaît que les fiches du module)
    new MutationObserver(() => racine.querySelectorAll(".sv-corps a.wg-int").forEach(a => {
      if (!parNom(norm(decodeURIComponent(String(a.dataset.werbPage || "")).split("/").pop().replace(/\.md$/i, "")))) a.replaceWith(Object.assign(document.createElement("span"), { className: "wg-absent", title: "Fiche absente du recueil", textContent: a.textContent }));
    })).observe(racine, { childList: true, subtree: true });

    reprendre();
    return { choisir, relire: analyser, etat: E, ouvrirFiche };
  }
  return Object.freeze({ monter, decouper, wikiVersMd, norm });
})();
window.WerbSavoirApp = WerbSavoirApp;
