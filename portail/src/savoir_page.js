/*! WerbSMSI – Développé par @WerbHat */
/* Page WerbSavoir du portail (1.41.0) : confort de lecture repris du lecteur autonome du dépôt WerbSavoir (sources/affichage.js et style.css).
   - menu du recueil réductible, largeur adaptée à la fenêtre (code et tableaux larges défilent dans leur cadre), impression de la fiche seule ;
   - thèmes de lecture, appliqués à la seule zone du recueil (.ws) : par défaut, celui du portail ; le reste du portail ne change pas ;
   - favoris et fiches lues : savoir_suivi.js (copie de sources/suivi.js).
   Ces choix personnels sont gardés dans ce navigateur (clés « werbsavoir. », exception de la charte §5.6) : rien du SMSI, rien dans les fiches. */
const WerbSavoirPage = (() => {
  const THEMES = [["Thèmes clairs", [["sepia", "Sépia"], ["solar-light", "Solarized clair"], ["sakura", "Sakura"]]],
    ["Thèmes sombres", [["obsidian", "Obsidian"], ["minuit", "Minuit (noir pur)"], ["nord", "Nord"], ["dracula", "Dracula"], ["gruvbox", "Gruvbox"], ["solar-dark", "Solarized sombre"], ["foret", "Forêt"]]]];
  const STYLE = `
.ws .sv>.sv-nav,.ws .sv>.sv-fiche{min-width:0}.ws .sv{grid-template-columns:minmax(230px,320px) minmax(0,1fr)}.ws .sv [hidden]{display:none!important}
.ws .sv-corps{overflow-wrap:anywhere}.ws .sv-corps :is(td,th){overflow-wrap:break-word}.ws .sv-corps :is(img,svg){max-width:100%}.ws .sv-nav{overflow-anchor:none}
.ws-outils{display:flex;justify-content:flex-end;align-items:center;gap:6px;margin-bottom:8px;font-size:13px}
.ws-tete{display:flex;justify-content:flex-end;float:right}.ws-reduire{font-size:16px;line-height:1;padding:5px 10px}
.ws.menu-reduit .sv{grid-template-columns:58px minmax(0,1fr)}.ws.menu-reduit .sv-nav{padding:8px 6px}.ws.menu-reduit .sv-nav>:not(.ws-tete){display:none}.ws.menu-reduit .ws-tete{float:none;justify-content:center}
@media (max-width:900px){.ws .sv,.ws.menu-reduit .sv{grid-template-columns:minmax(0,1fr)}}
.ws-favoris{margin:8px 0 4px;padding-bottom:6px;border-bottom:1px solid var(--line)}.ws-avance{margin-top:8px}.ws-repere{font-size:12px;white-space:nowrap}.ws [data-suivi][aria-pressed="true"]{font-weight:700}
@media print{.ws .sv-nav,.ws .sv-barre,.ws-outils{display:none!important}.ws .sv{display:block!important}.ws .sv-fiche{border:0;padding:0}}
@media screen{
.ws[data-lecture=sepia]{--bg:#efe4cf;--panneau:#e6d9bf;--card:#f6ecd8;--ink:#433422;--muted:#6b5a41;--line:#d6c6a4;--navy:#9a5b1e;--sur-accent:#ffffff;--code:#ebdfc5;--citation:#cfb68a;--titre:#6b3e12;color-scheme:light;--ok:#256b2a;--ko:#a32017;--warn:#7a5300}
.ws[data-lecture=solar-light]{--bg:#eee8d5;--panneau:#e7e0cb;--card:#fdf6e3;--ink:#3d4f56;--muted:#55666b;--line:#d8d0b8;--navy:#1b6fa8;--sur-accent:#ffffff;--code:#eee8d5;--citation:#93a1a1;--titre:#7a5900;color-scheme:light;--ok:#256b2a;--ko:#a32017;--warn:#7a5300}
.ws[data-lecture=sakura]{--bg:#fbf1f3;--panneau:#f5e3e7;--card:#fffafb;--ink:#3a2a30;--muted:#75585f;--line:#ecd3da;--navy:#be3a62;--sur-accent:#ffffff;--code:#f7e8ec;--citation:#e8b4c3;--titre:#9d2a4d;color-scheme:light;--ok:#256b2a;--ko:#a32017;--warn:#7a5300}
.ws[data-lecture=obsidian]{--bg:#1a1a1d;--panneau:#232326;--card:#1e1e1e;--ink:#dadada;--muted:#9a9aa5;--line:#363639;--navy:#a78bfa;--sur-accent:#1a1030;--code:#2a2a2e;--citation:#5b4a8f;--titre:#c4b5fd;color-scheme:dark;--ok:#8bd396;--ko:#ff9d94;--warn:#ffcf70}
.ws[data-lecture=minuit]{--bg:#000000;--panneau:#0b0b0d;--card:#000000;--ink:#e4e4e7;--muted:#8b8b94;--line:#26262b;--navy:#60a5fa;--sur-accent:#00101f;--code:#131316;--citation:#1e3a5f;--titre:#93c5fd;color-scheme:dark;--ok:#8bd396;--ko:#ff9d94;--warn:#ffcf70}
.ws[data-lecture=nord]{--bg:#292e39;--panneau:#3b4252;--card:#2e3440;--ink:#d8dee9;--muted:#9aa5b8;--line:#434c5e;--navy:#88c0d0;--sur-accent:#1d2630;--code:#3b4252;--citation:#5e81ac;--titre:#8fbcbb;color-scheme:dark;--ok:#8bd396;--ko:#ff9d94;--warn:#ffcf70}
.ws[data-lecture=dracula]{--bg:#1c1d26;--panneau:#21222c;--card:#282a36;--ink:#f8f8f2;--muted:#a3a9c9;--line:#44475a;--navy:#bd93f9;--sur-accent:#1d1530;--code:#343746;--citation:#6272a4;--titre:#ff79c6;color-scheme:dark;--ok:#8bd396;--ko:#ff9d94;--warn:#ffcf70}
.ws[data-lecture=gruvbox]{--bg:#1d2021;--panneau:#32302f;--card:#282828;--ink:#ebdbb2;--muted:#a89984;--line:#504945;--navy:#fabd2f;--sur-accent:#1d2021;--code:#3c3836;--citation:#7c6f64;--titre:#fe8019;color-scheme:dark;--ok:#8bd396;--ko:#ff9d94;--warn:#ffcf70}
.ws[data-lecture=solar-dark]{--bg:#00212b;--panneau:#073642;--card:#002b36;--ink:#93a1a1;--muted:#7d9094;--line:#0f4a57;--navy:#2aa198;--sur-accent:#002b36;--code:#073642;--citation:#268bd2;--titre:#b58900;color-scheme:dark;--ok:#8bd396;--ko:#ff9d94;--warn:#ffcf70}
.ws[data-lecture=foret]{--bg:#101a14;--panneau:#1a2b21;--card:#14211a;--ink:#d6e5da;--muted:#8fa89a;--line:#26402f;--navy:#7bd389;--sur-accent:#08170e;--code:#1d3326;--citation:#3f7a54;--titre:#a8e6b4;color-scheme:dark;--ok:#8bd396;--ko:#ff9d94;--warn:#ffcf70}
.ws[data-lecture]{--navy-2:var(--navy);--navy-fond:var(--navy);--champ:var(--card);--th:var(--panneau);--na-bg:var(--code);--info-bg:var(--code);background:var(--bg);color:var(--ink);padding:12px;border-radius:10px}
.ws[data-lecture] :not(pre)>code{color:var(--ink)}
.ws[data-lecture] button{background:var(--card);color:var(--ink);border-color:var(--line)}.ws[data-lecture] button.primary{background:var(--navy);border-color:var(--navy);color:var(--sur-accent)}
.ws[data-lecture] :is(input:not([type=checkbox]),select,textarea){background:var(--card);color:var(--ink);border-color:var(--line)}
.ws.ws[data-lecture] .wg.wg{--wg-f:var(--panneau);--wg-code:var(--code);--wg-cit:var(--code);--wg-cit-b:var(--citation);--wg-th-b:var(--line);--wg-pre:var(--code);--wg-pre-t:var(--ink)}
.ws.ws[data-lecture] .wg .wg-doc :is(h1,h2,h3,h4,h5,h6){color:var(--titre)}.ws.ws[data-lecture] .wg .wg-doc h2{background:var(--panneau);border-left:4px solid var(--navy)}
.ws.ws[data-lecture] .wg .wg-doc td:first-child{color:inherit}.ws.ws[data-lecture] .wg .wg-doc th{color:var(--ink)}
}`;
  const lire = (k, d) => { try { return localStorage.getItem("werbsavoir." + k) ?? d; } catch (e) { return d; } };
  const ecrire = (k, v) => { try { localStorage.setItem("werbsavoir." + k, v); } catch (e) { /* stockage refusé : valable pour la session */ } };

  function monter(lien) {
    if (!document.getElementById("ws-style")) document.head.appendChild(Object.assign(document.createElement("style"), { id: "ws-style", textContent: STYLE }));
    const boite = document.createElement("div"), racine = document.createElement("div"), outils = document.createElement("label"), choix = document.createElement("select");
    boite.className = "ws"; outils.className = "ws-outils"; outils.append("Thème de lecture ", choix); boite.append(outils, racine);
    choix.dataset.wsTheme = ""; choix.title = "Seulement pour la lecture du recueil ; gardé dans ce navigateur"; choix.append(new Option("Comme le portail", ""));
    THEMES.forEach(([titre, l]) => { const g = Object.assign(document.createElement("optgroup"), { label: titre }); l.forEach(([id, nom]) => g.append(new Option(nom, id))); choix.append(g); });
    const connu = id => THEMES.some(([, l]) => l.some(t => t[0] === id));
    let theme = lire("portail.theme", ""), reduit = lire("portail.menu", "ouvert") === "reduit"; if (!connu(theme)) theme = "";
    const appliquer = () => { if (theme) boite.dataset.lecture = theme; else delete boite.dataset.lecture; choix.value = theme; };
    const menu = () => {
      const nav = racine.querySelector(".sv-nav"); outils.hidden = !nav; outils.style.display = nav ? "" : "none"; boite.classList.toggle("menu-reduit", reduit && !!nav); if (!nav) return;
      let b = nav.querySelector(".ws-reduire");
      if (!b) { const haut = nav.scrollTop, t = document.createElement("div"); t.className = "ws-tete"; b = Object.assign(document.createElement("button"), { type: "button", className: "ws-reduire" }); t.append(b); nav.prepend(t); nav.scrollTop = haut; }
      const texte = reduit ? "Afficher le menu du recueil" : "Réduire le menu du recueil"; b.textContent = reduit ? "»" : "«"; b.title = texte; b.setAttribute("aria-label", texte); b.setAttribute("aria-expanded", String(!reduit));
    };
    choix.addEventListener("change", () => { theme = choix.value; ecrire("portail.theme", theme); appliquer(); });
    racine.addEventListener("click", e => { if (!e.target.closest(".ws-reduire")) return; reduit = !reduit; ecrire("portail.menu", reduit ? "reduit" : "ouvert"); menu(); });
    new MutationObserver(menu).observe(racine, { childList: true });
    WerbSuivi.installer(racine); WerbSavoirApp.monter(racine, { lien }); appliquer(); menu();
    return boite;
  }
  return Object.freeze({ monter });
})();
