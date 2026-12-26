/*! WerbSavoir – Développé par @WerbHat */
/* Suivi de lecture du lecteur autonome : favoris et fiches lues. savoir.js (composant commun avec le portail WerbSMSI) n'est pas modifié :
   boutons, repères et filtre sont ajoutés après chaque dessin.
   Le suivi est personnel : gardé dans ce navigateur (localStorage), jamais écrit dans les fiches. Il est rangé par nom de fichier,
   unique dans le recueil : une fiche déplacée dans un autre dossier garde son repère. */
const WerbSuivi = (() => {
  const LISTES = { favoris: {}, lus: {} };
  const charger = k => { try { const v = JSON.parse(localStorage.getItem("werbsavoir." + k)); LISTES[k] = v && typeof v === "object" && !Array.isArray(v) ? v : {}; } catch (e) { LISTES[k] = {}; } };
  const garder = k => { try { localStorage.setItem("werbsavoir." + k, JSON.stringify(LISTES[k])); } catch (e) { /* stockage refusé : valable pour la session */ } };
  const cle = chemin => chemin.split("/").pop().replace(/\.md$/i, "");
  const dans = (k, c) => Object.hasOwn(LISTES[k], c);
  const elt = (nom, props, ...enfants) => { const e = Object.assign(document.createElement(nom), props); e.append(...enfants); return e; };
  const FILTRES = { "": () => true, favoris: c => dans("favoris", c), lus: c => dans("lus", c), nonlus: c => !dans("lus", c) };
  let racine, filtre = "";

  function basculer(k, c) {
    charger(k);                                     // reprend les changements faits dans un autre onglet
    if (dans(k, c)) delete LISTES[k][c]; else LISTES[k][c] = new Date().toLocaleDateString("sv-SE");
    garder(k); dessiner();
  }

  function boutons() {
    const f = racine.querySelector(".sv-fiche[data-sv-lecture]"); if (!f) return;
    const c = cle(f.querySelector(".sv-lien").textContent.trim()), barre = f.querySelector(".sv-barre");
    barre.querySelectorAll("[data-suivi]").forEach(b => b.remove());
    const bouton = (k, oui, non, titre) => {
      const actif = dans(k, c), b = elt("button", { type: "button", textContent: actif ? oui : non, title: actif ? `${titre[0]} le ${LISTES[k][c]}. Cliquer pour retirer.` : titre[1] });
      b.dataset.suivi = k; b.dataset.cle = c; b.setAttribute("aria-pressed", String(actif)); return b;
    };
    barre.querySelector(".sv-esp").after(bouton("favoris", "★ Favori", "☆ Favori", ["Mise en favori", "Mettre en favori"]), bouton("lus", "✓ Lue", "○ Marquer comme lue", ["Lue", "Marquer cette fiche comme lue"]));
  }

  function menu() {
    const nav = racine.querySelector(".sv-nav"), arbre = nav && nav.querySelector("[data-sv-arbre]"); if (!arbre) return;
    const haut = nav.scrollTop, liens = [...arbre.querySelectorAll("a[data-sv-fiche]")];
    nav.querySelectorAll(".ws-suivi, .ws-favoris, .ws-repere, .ws-avance").forEach(e => e.remove());
    // filtre
    const choix = elt("select", { className: "ws-suivi" }, ...[["", "Suivi : tout"], ["favoris", "★ Favoris"], ["nonlus", "Non lues"], ["lus", "✓ Lues"]].map(([v, t]) => new Option(t, v)));
    choix.setAttribute("aria-label", "Suivi de lecture"); choix.value = filtre; nav.querySelector(".sv-filtres").append(choix);
    // repères
    let lues = 0, vus = 0; const favoris = [];
    liens.forEach(a => {
      const c = cle(a.dataset.svFiche), titre = a.firstChild.textContent.trim();
      if (dans("lus", c)) lues++;
      if (dans("favoris", c)) favoris.push([a.dataset.svFiche, titre, a.classList.contains("on")]);
      const r = [dans("favoris", c) && ["★", "Favori"], dans("lus", c) && ["✓", "Lue"]].filter(Boolean);
      if (r.length) a.append(elt("span", { className: "ws-repere", textContent: " " + r.map(x => x[0]).join(" "), title: r.map(x => x[1]).join(", ") }));
      a.hidden = !FILTRES[filtre](c); if (!a.hidden) vus++;
    });
    // dossiers : sans fiche visible, ils disparaissent ; le nombre affiché suit le filtre
    arbre.querySelectorAll("details").forEach(d => {
      if (filtre && !d.dataset.ouvert) { d.dataset.ouvert = String(d.open); d.open = true; }                    // dépliés pendant le filtre,
      else if (!filtre && d.dataset.ouvert) { d.open = d.dataset.ouvert === "true"; delete d.dataset.ouvert; }  // puis remis comme avant
      const n = d.querySelectorAll("a[data-sv-fiche]:not([hidden])").length;
      d.hidden = !n;
      const nb = d.querySelector(":scope > summary .sv-muted"); if (nb) nb.textContent = `(${n})`;
    });
    arbre.before(elt("div", { className: "sv-muted ws-avance", textContent: filtre && !vus ? "Aucune fiche pour ce suivi." : `${lues} lue(s) sur ${liens.length}` }));
    if (favoris.length && !filtre) {
      const d = elt("details", { className: "ws-favoris", open: true }, elt("summary", { textContent: `★ Favoris (${favoris.length})` }));
      favoris.sort((a, b) => a[1].localeCompare(b[1], "fr", { numeric: true })).forEach(([chemin, titre, on]) => { const a = elt("a", { className: "sv-f" + (on ? " on" : ""), textContent: titre }); a.dataset.svFiche = chemin; d.append(a); });
      arbre.before(d);
    }
    nav.scrollTop = haut;
  }
  function dessiner() { boutons(); menu(); }

  function installer(r) {
    racine = r; charger("favoris"); charger("lus");
    racine.addEventListener("click", e => { const b = e.target.closest("[data-suivi]"); if (b) { const k = b.dataset.suivi; basculer(k, b.dataset.cle); racine.querySelector(`[data-suivi="${k}"]`)?.focus(); } });
    racine.addEventListener("change", e => { if (e.target.matches(".ws-suivi")) { filtre = e.target.value; menu(); racine.querySelector(".ws-suivi").focus(); } });
    addEventListener("storage", e => { const k = String(e.key).replace("werbsavoir.", ""); if (k in LISTES) { charger(k); dessiner(); } });
    new MutationObserver(dessiner).observe(racine, { childList: true });
    dessiner();
  }
  return Object.freeze({ installer });
})();
