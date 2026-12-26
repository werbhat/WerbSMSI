/*! WerbSMSI – Développé par @WerbHat */
/* Dépendances d'un site (portail 1.41.0, 📊 Pilotage et audit › Dépendances ; analyse docs_build/conception/Analyse_graphe_dependances.md).
   Graphe déduit des publications du site, en lecture seule : rien n'est saisi ni enregistré ici.
   - Dépendances (une panne se propage) : processus → bien support → actif (WerbEBIOS) ; SI → actif, machine virtuelle → hyperviseur,
     actif → coffret ou baie (WerbMap).
   - Liens sans effet de panne, en pointillé : redondance (WerbMap), prestataire (WerbPresta). Les flux et les sauvegardes ne sont pas des dépendances.
   Deux vues, jamais mélangées (docs_build/conception/Analyse_graphe_echanges.md) :
   - Dépendances : ce qui s'arrête en cas de panne ;
   - Échanges : ce qui est raccordé (VLAN, passerelles) et ce qui est autorisé (flux déclarés : protocole, port, pare-feu ; partenaires extérieurs).
   Deux dessins au choix, un seul affiché : colonnes (SVG écrit ici) ou exploration libre (Cytoscape.js, src/vendor, licence MIT). */
const WerbDependances = (() => {
  const TYPES = { processus: ["Processus", 0, "Processus"], si: ["Systèmes", 1, "Système"], bien: ["Biens supports", 1, "Bien support"], actif: ["Actifs", 2, "Actif"],
    hote: ["Hyperviseurs", 3, "Hyperviseur"], baie: ["Baies et coffrets", 4, "Baie ou coffret"], presta: ["Prestataires", 5, "Prestataire"] };
  const COLONNES = ["Processus", "Systèmes", "Actifs", "Hébergement", "Baies", "Prestataires"];
  const FORMES = { processus: "round-rectangle", si: "hexagon", bien: "round-rectangle", actif: "ellipse", hote: "round-diamond", baie: "rectangle", presta: "round-triangle", ext: "diamond", fw: "octagon", vlan: "barrel" };
  const TYPES_ECH = { ext: ["Extérieur et autres", 0, "Extérieur"], fw: ["Pare-feu et passerelles", 1, "Pare-feu ou passerelle"], vlan: ["VLAN", 2, "VLAN"], si: ["Systèmes", 3, "Système"], actif: ["Actifs", 4, "Actif"] };
  const COLONNES_ECH = ["Extérieur", "Pare-feu, passerelles", "VLAN", "Systèmes", "Actifs"];
  // Noms courants des ports : le port reste toujours affiché
  const PORTS = Object.fromEntries(`21 FTP,22 SSH,23 Telnet,25 SMTP,53 DNS,67 DHCP,68 DHCP,69 TFTP,80 HTTP,88 Kerberos,102 S7,123 NTP,135 RPC,137 NetBIOS,138 NetBIOS,139 NetBIOS,161 SNMP,162 SNMP,389 LDAP,443 HTTPS,445 SMB,465 SMTPS,500 IPsec,502 Modbus,514 Syslog,587 SMTP,636 LDAPS,1194 OpenVPN,1433 SQL Server,1521 Oracle,1883 MQTT,2049 NFS,2222 EtherNet/IP,2404 IEC 104,3306 MySQL,3389 RDP,4500 IPsec,4840 OPC UA,5432 PostgreSQL,5900 VNC,5985 WinRM,5986 WinRM,8080 HTTP,8443 HTTPS,8530 WSUS,8531 WSUS,8883 MQTTS,20000 DNP3,34962 PROFINET,34963 PROFINET,34964 PROFINET,44818 EtherNet/IP,47808 BACnet`.split(",").map(x => [x.slice(0, x.indexOf(" ")), x.slice(x.indexOf(" ") + 1)]));
  const PAR_NOM = new Set(["processus", "si", "bien", "presta", "ext"]);      // reconnus par leur nom ; les autres par leur TAG
  const TROP = 200;                                                      // au-delà, « Tout afficher » serait illisible
  const STYLE = `.dep{--dh:#b3261e;--dhf:#fde7e5;--db:#1b4b8a;--dbf:#e3edfa;--dl:#a9b3c4;--d4:#5b2a8c;--d3:#9467bd;--d2:#cbb4e0;--d0:#aab2bf;--da:#a65300}
:root[data-theme=sombre] .dep{--dh:#ff8a80;--dhf:#45201f;--db:#8fb8f5;--dbf:#1d3350;--dl:#56637a;--d4:#d3b0f5;--d3:#9a6fc4;--d2:#5f4680;--d0:#5d6880;--da:#ffb266}
.dep .dep-outils{gap:8px 14px}.dep select{max-width:min(100%,420px)}.dep .dep-vues button[aria-pressed=true]{background:var(--navy-fond);border-color:var(--navy-fond);color:#fff}
.dep .dep-depart{position:relative;flex:1 1 300px;max-width:460px}.dep .dep-cb{display:block}.dep .dep-cb input{width:100%;box-sizing:border-box}
.dep .dep-pop{position:absolute;z-index:30;left:0;top:100%;width:100%;min-width:min(300px,100%);margin-top:4px;background:var(--card);border:1px solid var(--line);border-radius:8px;box-shadow:0 8px 24px rgba(0,0,0,.25)}
.dep .dep-fam{display:flex;flex-wrap:wrap;gap:4px;padding:8px;border-bottom:1px solid var(--line)}.dep .dep-fam button{font-size:12px;padding:3px 8px;border-radius:12px}.dep .dep-fam button[aria-pressed=true]{background:var(--navy-fond);border-color:var(--navy-fond);color:#fff}
.dep .dep-opts{max-height:320px;overflow:auto;padding:4px}.dep .dep-gr{font-size:11px;font-weight:700;color:var(--muted);padding:8px 8px 2px;text-transform:uppercase}.dep .dep-op{display:flex;align-items:center;gap:6px;padding:6px 8px;border-radius:6px;cursor:pointer}
.dep .dep-op.actif{background:var(--dbf)}.dep .dep-op b{white-space:nowrap}.dep .dep-op .dep-lib{flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}.dep .dep-op .dep-niv{flex:none}
.dep .dep-detail{min-height:72px}.dep .dep-col{overflow:auto;max-height:68vh}.dep .dep-cy{height:62vh;min-height:380px}.dep svg{display:block}
.dep .et{font-size:11px;fill:var(--muted);font-weight:600;letter-spacing:.05em}.dep .nd{cursor:pointer}.dep .nd rect.f{fill:var(--card);stroke:var(--line);stroke-width:1.2}
.dep .t1{font-size:12px;font-weight:600;fill:var(--ink)}.dep .t2{font-size:11px;fill:var(--muted)}.dep .nd.haut rect.f{fill:var(--dhf);stroke:var(--dh)}.dep .nd.bas rect.f{fill:var(--dbf);stroke:var(--db)}
.dep .nd.sel rect.f{stroke:var(--navy);stroke-width:3}.dep .nd.pale{opacity:.35}.dep .nd:focus-visible{outline:2px solid var(--navy-2);outline-offset:2px}
.dep .li{fill:none;stroke:var(--dl);stroke-width:1.4}.dep .li.nodep{stroke-dasharray:5 4}.dep .li.haut{stroke:var(--dh);stroke-width:2.2}.dep .li.bas{stroke:var(--db);stroke-width:2.2}.dep .li.pale{opacity:.2}
.dep .li.flux{stroke:var(--db);stroke-width:2.2}.dep .li.alerte{stroke:var(--da)}.dep .fle{fill:var(--db)}.dep .fle.alerte{fill:var(--da)}.dep .lf{pointer-events:none}.dep .lf rect{fill:var(--card);stroke:var(--db)}.dep .lf text{font-size:11px;fill:var(--ink);text-anchor:middle}.dep .lf.alerte rect{stroke:var(--da)}.dep .lf.pale{opacity:.2}
.dep .dep-flux{max-height:320px;overflow:auto}.dep .dep-flux table{width:100%}.dep .dep-al{color:var(--da);font-weight:600}
.dep .pl{cursor:pointer}.dep .pl circle{fill:var(--navy)}.dep .pl text{fill:var(--card);font-size:11px;font-weight:700;text-anchor:middle}
.dep .dep-niv{display:inline-block;width:10px;height:10px;border-radius:3px;margin-right:4px}.dep .dep-leg span{margin-right:12px;display:inline-block}`;
  const cleTag = t => "a:" + String(t || "").trim().toUpperCase();

  /* Éléments et liens d'un site, d'après ses publications. Fonction pure. Lien { a, b, r, dep } : a dépend de b quand dep est vrai. */
  function construire(o) {
    const l = k => (Array.isArray(o[k]) ? o[k] : []).filter(x => x && typeof x === "object" && x.id !== undefined), N = new Map(), E = [], vus = new Set();
    const n = (k, id, t, nom = "", niv = 0, info = "") => { if (!N.has(k)) N.set(k, { k, id: String(id), t, nom: String(nom || ""), niv, info: String(info || "") }); return k; };
    const e = (a, b, r, dep) => { const c = a + "|" + b + "|" + r; if (a !== b && !vus.has(c)) { vus.add(c); E.push({ a, b, r, dep }); } };
    const actifs = l("actifs").filter(a => a.statut !== "Mise au rebut"), hotes = new Set(actifs.filter(a => a.hote).map(a => cleTag(a.hote)));
    actifs.forEach(a => n(cleTag(a.id), a.id, hotes.has(cleTag(a.id)) ? "hote" : "actif", a.libelle, 0, a.type));
    const tag = t => n(cleTag(t), t, hotes.has(cleTag(t)) ? "hote" : "actif", "absent de l'inventaire publié");   // cité par un module, mais non publié par WerbMap
    l("valeursMetier").forEach(v => n("p:" + v.id, v.id, "processus", v.nom, 0, v.nature));
    l("si").forEach(s => { const k = n("s:" + s.id, s.id, "si", s.nom, Math.max(+s.d || 0, +s.i || 0, +s.c || 0), ["d", "i", "c"].filter(x => s[x]).map(x => x.toUpperCase() + s[x]).join(" "));
      (s.actifs || []).forEach(a => e(k, tag(a), "s'appuie sur", true)); });
    l("biensSupports").forEach(b => { const k = n("b:" + b.id, b.id, "bien", b.nom, 0, "bien support EBIOS");
      (b.valeursMetier || []).forEach(v => e(n("p:" + v, v, "processus", v), k, "dépend de", true)); (b.actifs || []).forEach(a => e(k, tag(a), "s'appuie sur", true)); });
    const groupes = {};
    actifs.forEach(a => { const k = cleTag(a.id);
      if (a.hote) e(k, tag(a.hote), "hébergée sur", true);
      if (a.coffret) e(k, n("c:" + a.coffret, a.coffret, "baie"), "placé dans", true);
      if (a.redondance && a.redondance.groupe) (groupes[a.redondance.groupe] = groupes[a.redondance.groupe] || []).push(k); });
    Object.values(groupes).forEach(g => g.forEach((x, i) => g.slice(i + 1).forEach(y => e(x, y, "redondé avec", false))));
    l("evaluationsPrestataires").forEach(p => { const k = "f:" + p.id, cibles = [...(p.sis || []).map(s => "s:" + s), ...(p.actifs || []).map(cleTag)].filter(x => N.has(x));
      if (cibles.length) { n(k, p.id, "presta", p.nom, 0, p.type); cibles.forEach(c => e(c, k, "maintenu par", false)); } });
    // Voisins et criticité héritée : plus haut D, I ou C des SI servis ; un processus prend celle des éléments dont il dépend
    N.forEach(x => { x.v = new Set(); x.sup = []; x.sub = []; });
    E.forEach(x => { const a = N.get(x.a), b = N.get(x.b); a.v.add(x.b); b.v.add(x.a); if (x.dep) { a.sup.push(x.b); b.sub.push(x.a); } });
    const suivre = (k, sens) => { const vu = new Set(), f = [k]; while (f.length) N.get(f.pop())[sens].forEach(y => { if (y !== k && !vu.has(y)) { vu.add(y); f.push(y); } }); return vu; };
    const max = s => Math.max(0, ...[...s].map(k => N.get(k).niv));
    N.forEach(x => { x.her = Math.max(x.niv, max(suivre(x.k, "sub"))); });
    N.forEach(x => { if (x.t === "processus" || x.t === "bien") x.her = Math.max(x.her, ...[...suivre(x.k, "sup")].filter(k => N.get(k).t === "actif").map(k => N.get(k).her)); });
    return { N, E, suivre };
  }

  /* Échanges d'un site, d'après WerbMap. Raccordements R { a, b, r } : VLAN, passerelles, actifs d'un SI, points d'entrée.
     Flux F { a, b, labs, pf, juste, alerte } : règles autorisées de la matrice déclarée et échanges avec l'extérieur. Fonction pure ; P = construire(o). */
  function construireEchanges(o, P) {
    const l = k => (Array.isArray(o[k]) ? o[k] : []).filter(x => x && typeof x === "object" && x.id !== undefined), N = new Map(), R = [], F = [], vus = new Set(), haut = t => String(t || "").trim().toUpperCase();
    const n = (k, id, t, nom = "", info = "") => { if (!N.has(k)) N.set(k, { k, id: String(id), t, nom: String(nom || ""), info: String(info || ""), her: P.N.has(k) ? P.N.get(k).her : 0, v: new Set(), sis: new Set(), vl: new Set() }); return k; };
    const r = (a, b, lib) => { const c = a + "|" + b; if (a !== b && !vus.has(c)) { vus.add(c); R.push({ a, b, r: lib }); } };
    const actifs = l("actifs").filter(a => a.statut !== "Mise au rebut"), vlans = l("vlans"), regles = l("flux").filter(f => f.action !== "refus"), points = l("pointsEntree").filter(p => p.tag);
    const filtrants = new Set([...regles.map(f => f.fw), ...vlans.flatMap(v => v.passerelles || []), ...points.map(p => p.tag), ...actifs.filter(a => /pare-?feu|firewall|routeur/i.test(a.type || "")).map(a => a.id)].filter(Boolean).map(cleTag));
    actifs.forEach(a => n(cleTag(a.id), a.id, filtrants.has(cleTag(a.id)) ? "fw" : "actif", a.libelle, a.type));
    const tag = t => n(cleTag(t), t, filtrants.has(cleTag(t)) ? "fw" : "actif", "absent de l'inventaire publié");
    const parNom = new Map();
    vlans.forEach(v => { const k = n("v:" + v.id, "VLAN " + (v.vlan || v.id), "vlan", v.nom || v.reseau, [v.reseau, v.zone, v.couche].filter(Boolean).join(" · ")); [v.nom, v.reseau, "VLAN " + v.id].filter(Boolean).forEach(x => parNom.set(haut(x), k)); });
    const vlan = x => { const v = vlans.find(y => String(y.id) === String(x)) || vlans.find(y => String(y.vlan) === String(x)); return n("v:" + (v ? v.id : x), "VLAN " + x, "vlan"); };
    vlans.forEach(v => (v.passerelles || []).forEach(g => r(tag(g), "v:" + v.id, "passerelle de")));
    l("si").forEach(s => { const k = n("s:" + s.id, s.id, "si", s.nom, s.fonction); [s.nom, s.id].forEach(x => x && parNom.set(haut(x), k)); (s.vlans || []).forEach(v => { r(vlan(v), k, "raccorde"); N.get(k).vl.add(vlan(v)); });
      (s.actifs || []).forEach(a => { const c = tag(a); if (N.get(c).t === "actif") { r(k, c, "comprend"); N.get(c).sis.add(k); } }); });
    actifs.forEach(a => (a.vlans || []).forEach(v => { const c = cleTag(a.id), w = vlan(v); N.get(c).vl.add(w); r(...(N.get(c).t === "fw" ? [c, w, "raccordé à"] : [w, c, "raccorde"])); }));
    points.forEach(p => r(n("x:" + haut(p.point), p.point, "ext", p.point, [p.type, p.role].filter(Boolean).join(" · ")), tag(p.tag), "entre par"));
    // Extrémité d'un flux : actif, VLAN (ou réseau), système ; sinon « Toute adresse » ou extrémité hors inventaire
    const bout = x => { const h = haut(x), c = cleTag(x); return N.has(c) ? c : parNom.get(h) || (!h || h === "ANY" || h === "*" ? n("x:ANY", "Toute adresse", "ext", "Toute adresse", "règle ouverte") : n("x:" + h, x, "ext", x, "hors de l'inventaire publié")); };
    const etiquettes = (proto, port) => { const p = String(port || "").trim(), q = String(proto || "").trim(); if (!p || /^(any|\*|tous)$/i.test(p)) return [/^(any|\*)?$/i.test(q) ? "tout protocole" : q + " tous ports"]; return p.split(/[,;\/\s]+/).filter(Boolean).map(x => PORTS[x] ? `${PORTS[x]} ${x}` : /^\d/.test(x) ? `${/^(any)?$/i.test(q) ? "port" : q} ${x}` : x); };
    regles.forEach(f => { const a = bout(f.src), b = bout(f.dst), labs = etiquettes(f.proto, f.port), al = [];
      if (f.zoneSrc && f.zoneDst && f.zoneSrc !== f.zoneDst && !f.fw) al.push(`passe de ${f.zoneSrc} à ${f.zoneDst} sans pare-feu renseigné`);
      if (/tous ports|tout protocole/.test(labs[0])) al.push("ouvert à tous les ports"); if (a === "x:ANY" || b === "x:ANY") al.push("ouvert à toute adresse");
      F.push({ id: String(f.id), a, b, labs, pf: f.fw ? tag(f.fw) : "", juste: String(f.justification || ""), alerte: al.join(" ; ") }); });
    l("echanges").forEach(x => { if (!x.si) return; const s = parNom.get(haut(x.si)), nom = x.correspondant || x.typeCorrespondant; if (!s || !nom) return; const c = n("x:" + haut(nom), nom, "ext", nom, x.typeCorrespondant), entre = x.sens === "Entrant";
      F.push({ id: String(x.id), a: entre ? c : s, b: entre ? s : c, double: x.sens === "Les deux", labs: [x.protocole || "protocole non précisé"], pf: "", juste: [x.typeDonnees, x.methode, x.chiffre ? "chiffré" : "non chiffré"].filter(Boolean).join(" · "), alerte: "" }); });
    const sis = k => N.get(k).t === "si" ? [k] : [...N.get(k).sis];
    R.forEach(e => { const a = N.get(e.a), b = N.get(e.b); a.v.add(e.b); b.v.add(e.a); });
    F.forEach(f => { const A = sis(f.a), B = sis(f.b), x = N.get(f.a), y = N.get(f.b); x.v.add(f.b); y.v.add(f.a); A.forEach(p => B.forEach(q => { if (p !== q) { N.get(p).v.add(q); N.get(q).v.add(p); } })); A.forEach(p => { if (!B.length && p !== f.a) { N.get(p).v.add(f.b); y.v.add(p); } }); B.forEach(p => { if (!A.length && p !== f.b) { N.get(p).v.add(f.a); x.v.add(p); } }); });
    N.forEach(x => { x.v.delete(x.k); if (x.t === "vlan") x.her = Math.max(0, ...[...x.v].filter(k => N.get(k).t === "si").map(k => N.get(k).her)); });
    const touche = (f, k) => { const x = N.get(k); return f.a === k || f.b === k || f.pf === k || (x.t === "si" && [...sis(f.a), ...sis(f.b)].includes(k)) || (x.t === "vlan" && (N.get(f.a).vl.has(k) || N.get(f.b).vl.has(k))); };
    /* Ce que l'on montre en partant d'un élément : d'un pare-feu, ses VLAN, tous les systèmes raccordés et les bouts de ses flux. Les actifs d'un
       système ne sont détaillés que s'ils échangent entre eux, et peu nombreux. */
    const depart = k => { const x = N.get(k), D = new Set([k]), interne = new Set(), aj = l2 => l2.forEach(y => D.add(y));
      if (x.t === "vlan" || x.t === "actif" || x.t === "ext") aj(x.v); else aj([...x.v].filter(y => N.get(y).t !== "actif"));
      if (x.t !== "ext") [...D].filter(y => N.get(y).t === "vlan" && y !== k).forEach(v => aj([...N.get(v).v].filter(y => N.get(y).t === "fw" || (x.t === "fw" && N.get(y).t === "si"))));
      if (x.t !== "vlan") F.filter(f => touche(f, k)).forEach(f => { const A = sis(f.a), B = sis(f.b); if (A.some(p => B.includes(p))) { interne.add(f.a); interne.add(f.b); } aj(A.length && f.a !== k ? A : [f.a]); aj(B.length && f.b !== k ? B : [f.b]); if (f.pf) D.add(f.pf); });
      if (interne.size <= 12) aj(interne); return D; };
    return { N, E: R, R, F, sis, touche, depart };
  }

  function monter(racine, opts) {
    const esc = opts.esc, S = { vue: "colonnes", site: "", vus: new Set(), sel: "", types: new Set(Object.keys(TYPES)), crit: 0, msg: "", mode: "panne", proto: "" };
    let GP = construire({}), GE = construireEchanges({}, GP), G = GP, T = TYPES, COLS = COLONNES, cy = null, cle = "", sites = [], dates = "", source = null;
    if (!document.getElementById("dep-style")) document.head.appendChild(Object.assign(document.createElement("style"), { id: "dep-style", textContent: STYLE }));
    racine.classList.add("dep");
    const $ = s => racine.querySelector(s), N = k => G.N.get(k), nom = x => (PAR_NOM.has(x.t) ? x.nom || x.id : x.id), coul = x => x.her >= 4 ? "--d4" : x.her === 3 ? "--d3" : x.her ? "--d2" : "--d0";
    const css = v => getComputedStyle(racine).getPropertyValue(v).trim(), passe = x => S.types.has(x.t) && (x.k === S.sel || x.her >= S.crit || x.t === "fw" || x.t === "ext");
    const echanges = () => S.mode === "echanges", depart = k => echanges() ? G.depart(k) : new Set([k, ...N(k).v]);
    const visible = k => S.vus.has(k) && passe(N(k)), caches = x => [...x.v].filter(k => !S.vus.has(k) && passe(N(k))).length;
    const baies = k => N(k).sup.filter(b => N(b).t === "baie");

    function charger(site, listeSites, pub) {
      sites = listeSites;
      if (pub !== source || site !== S.site) {                           // autre site ou publications relues
        const garde = site === S.site ? S.sel : ""; source = pub; GP = construire((pub && pub.objets) || {}); GE = construireEchanges((pub && pub.objets) || {}, GP); S.site = site; S.sel = ""; S.vus = new Set(); S.msg = ""; cle = ""; fam = "";
        const parModule = Object.fromEntries(((pub && pub.fichiers) || []).map(f => [f.module, f.publieLe]));
        dates = [["werbmap", "WerbMap"], ["werbebios", "WerbEBIOS"], ["werbpresta", "WerbPresta"]].map(([m, l]) => `${l} : ${parModule[m] ? opts.date(parModule[m]) : "rien de publié"}`).join(" · ");
        S.proto = ""; regler(garde);
      }
      squelette();
    }

    /* Vue courante (Dépendances ou Échanges) : graphe, familles et colonnes ; l'élément choisi est gardé s'il existe dans l'autre vue. */
    function regler(garde) {
      G = echanges() ? GE : GP; T = echanges() ? TYPES_ECH : TYPES; COLS = echanges() ? COLONNES_ECH : COLONNES; S.types = new Set(Object.keys(T)); fam = ""; cle = "";
      const relies = [...G.N.values()].filter(x => x.v.size).sort((a, b) => b.her - a.her || b.v.size - a.v.size), prefere = echanges() ? relies.filter(x => x.t === "fw").sort((a, b) => b.v.size - a.v.size)[0] : null;
      const d = (garde && G.N.has(garde) && N(garde).v.size && N(garde)) || prefere || relies.find(x => x.t === "si") || relies.sort((a, b) => b.v.size - a.v.size)[0];
      S.sel = d ? d.k : ""; S.vus = d ? depart(d.k) : new Set();
    }

    function squelette() {
      const vues = `<span class="row dep-vues" role="group" aria-label="Vue">${[["panne", "⛓️ Dépendances", "Ce qui s'arrête en cas de panne"], ["echanges", "🔀 Échanges", "VLAN raccordés, flux autorisés et protocoles"]].map(([m, l, t]) => `<button type="button" data-dep-mode="${m}" aria-pressed="${m === S.mode}" title="${esc(t)}">${l}</button>`).join("")}</span>`;
      const chips = `<div class="grc-chips" role="group" aria-label="Site">${sites.map(s => `<button type="button" data-dep-site="${esc(s)}" aria-pressed="${s === S.site}">${esc(s)}</button>`).join("")}</div>`;
      const nbLies = [...G.N.values()].filter(x => x.v.size).length;
      if (!nbLies) { racine.innerHTML = `<div class="card row">${chips}${vues}</div><div class="infobox" data-dep-vide>${echanges() ? "Aucun échange connu" : "Aucune dépendance connue"} pour ${esc(S.site || "ce site")}. Publiez depuis <b>WerbMap</b> (actifs, SI, VLAN, flux, coffrets, hyperviseurs) et <b>WerbEBIOS</b> (biens supports), puis relisez l'espace.<br><span class="small muted">${esc(dates)}</span></div>`; cy = null; return; }
      const types = Object.keys(T).filter(t => [...G.N.values()].some(x => x.t === t));
      racine.innerHTML = `<div class="card"><div class="row dep-outils">${chips}${vues}<span class="row dep-vues" role="group" aria-label="Dessin"><button type="button" data-dep-vue="colonnes">▦ Colonnes</button><button type="button" data-dep-vue="libre">🕸️ Exploration libre</button></span></div>
        <div class="row dep-outils" style="margin-top:8px"><div class="dep-depart"><label class="dep-cb">Partir de <input type="text" data-dep-depart role="combobox" aria-expanded="false" aria-controls="dep-liste" aria-autocomplete="list" autocomplete="off" spellcheck="false" placeholder="🔎 TAG, nom ou type…"></label><div class="dep-pop" hidden></div></div>
          <button type="button" data-dep-tout>Tout afficher</button><label>Criticité <select data-dep-crit>${[[0, "toutes"], [3, "3 et plus"], [4, "4 seulement"]].map(([v, t]) => `<option value="${v}"${v === S.crit ? " selected" : ""}>${t}</option>`).join("")}</select></label>
          ${echanges() ? `<label>Protocole <select data-dep-proto><option value="">tous</option>${G.F.some(f => f.alerte) ? `<option value="!"${S.proto === "!" ? " selected" : ""}>⚠ à vérifier</option>` : ""}${[...new Set(G.F.flatMap(f => f.labs))].sort((a, b) => a.localeCompare(b, "fr", { numeric: true })).map(p => `<option${p === S.proto ? " selected" : ""}>${esc(p)}</option>`).join("")}</select></label>` : ""}
          ${types.map(t => `<label><input type="checkbox" data-dep-type="${t}"${S.types.has(t) ? " checked" : ""}> ${esc(T[t][0])}</label>`).join("")}</div></div>
        <div class="card dep-detail" aria-live="polite"></div><div class="card"><div class="dep-col"></div><div class="dep-cy" hidden></div></div><div class="card dep-tab" hidden></div>
        <p class="small muted dep-leg"><span><i class="dep-niv" style="background:var(--d4)"></i>criticité 4</span><span><i class="dep-niv" style="background:var(--d3)"></i>3</span><span><i class="dep-niv" style="background:var(--d2)"></i>1 ou 2</span><span><i class="dep-niv" style="background:var(--d0)"></i>aucun SI connu</span>${echanges() ? `<span style="color:var(--db)">→ flux autorisé (protocole et port)</span><span style="color:var(--da)">→ flux à vérifier</span><span>gris : raccordement (VLAN, passerelle, actif d'un système)</span></p>
        <p class="small muted" data-dep-limite><b>Flux déclarés dans WerbMap, pas la configuration réelle du pare-feu.</b> Être raccordé au même VLAN ne veut pas dire échanger ; à l'intérieur d'un VLAN, le trafic ne passe pas par le pare-feu. Les règles de refus ne sont pas dessinées. ` : `<span style="color:var(--dh)">■ touché par une panne de l'élément choisi</span><span style="color:var(--db)">■ ce dont il a besoin</span><span>pointillé : lien sans effet de panne (redondance, prestataire)</span></p>
        <p class="small muted">`}Criticité héritée : le plus haut des D, I et C des SI servis. « Aucun élément connu » veut dire qu'aucun lien n'est publié, pas qu'il n'y en a pas. ${esc(dates)}.</p>`;
      if (cy) { cy.destroy(); cy = null; } cle = "";
      dessiner();
    }

    const garde = f => !S.proto || (S.proto === "!" ? !!f.alerte : f.labs.includes(S.proto));
    function classes() {
      if (echanges()) { const D = S.sel ? depart(S.sel) : null; return { n: k => k === S.sel ? "sel" : D && !D.has(k) ? "pale" : "", l: e => D && !(D.has(e.a) && D.has(e.b)) ? "pale" : "" }; }
      const h = S.sel ? G.suivre(S.sel, "sub") : new Set(), b = S.sel ? G.suivre(S.sel, "sup") : new Set();
      return { h, b, n: k => k === S.sel ? "sel" : h.has(k) ? "haut" : b.has(k) ? "bas" : S.sel ? "pale" : "",
        l: e => !S.sel ? "" : e.dep && h.has(e.a) && (e.b === S.sel || h.has(e.b)) ? "haut" : e.dep && b.has(e.b) && (e.a === S.sel || b.has(e.a)) ? "bas" : e.a === S.sel || e.b === S.sel ? "" : "pale" };
    }

    /* Traits à dessiner entre les éléments affichés. Un flux part de l'actif s'il est affiché, sinon de son système ; un seul trait par couple et par sens. */
    function traits(C) {
      const l = G.E.map((e, i) => ({ id: "l" + i, a: e.a, b: e.b, c: `${echanges() || e.dep ? "" : "nodep"} ${echanges() ? "rac" : ""} ${C.l(e)}`, titre: `${nom(N(e.a))} ${e.r} ${nom(N(e.b))}` })).filter(e => visible(e.a) && visible(e.b));
      if (!echanges()) return l;
      const m = new Map(), rep = k => visible(k) ? [k] : G.sis(k).filter(visible);
      G.F.filter(garde).forEach(f => rep(f.a).forEach(a => rep(f.b).forEach(b => { if (a === b || G.N.get(f.a).sis.has(b) || G.N.get(f.b).sis.has(a)) return; const c = a + "|" + b, x = m.get(c) || { id: "f:" + c, a, b, labs: new Set(), al: false, fort: false, double: false }; f.labs.forEach(y => x.labs.add(y)); x.al = x.al || !!f.alerte; x.double = x.double || !!f.double; x.fort = x.fort || !S.sel || G.touche(f, S.sel); m.set(c, x); })));
      return l.filter(e => !(N(e.a).t === "vlan" && N(e.b).t === "actif" && [...N(e.b).sis].some(visible)))      // l'actif d'un système affiché passe par lui
        .concat([...m.values()].map(x => { const y = [...x.labs]; return { id: x.id, a: x.a, b: x.b, flux: true, al: x.al, c: `flux ${x.al ? "alerte" : ""} ${x.fort ? "" : "pale"}`, lib: y.slice(0, 2).join(", ") + (y.length > 2 ? ` +${y.length - 2}` : ""), titre: `${nom(N(x.a))} ${x.double ? "↔" : "→"} ${nom(N(x.b))} : ${y.join(", ")}` }; }));
    }

    function colonnes(C) {
      const L = echanges() ? 134 : 160, H = 42, GY = 14, X0 = 8, Y0 = 34, cs = COLS.map(() => []), pos = new Map();
      G.N.forEach(x => { if (visible(x.k)) cs[T[x.t][1]].push(x); });
      const util = cs.map((c, i) => i).filter(i => cs[i].length), z = $(".dep-col");
      const tr = traits(C), rg = k => util.indexOf(T[N(k).t][1]), plus = util.map((_, c) => tr.some(e => e.flux && Math.min(rg(e.a), rg(e.b)) === c) ? 110 : 0);   // place pour les étiquettes des flux
      const GX = Math.min(74, Math.max(echanges() ? 26 : 34, Math.floor((z.clientWidth - 32 - util.length * L - plus.reduce((a, b) => a + b, 0) - (plus[plus.length - 1] ? 52 : 0)) / Math.max(1, util.length - 1))));   // colonnes resserrées selon la largeur
      const X = util.map((_, c) => X0 + c * (L + GX) + plus.slice(0, c).reduce((a, b) => a + b, 0));
      for (let tour = 0; tour < 4; tour++) util.forEach(i => {           // chaque élément se rapproche de ses voisins : moins de croisements
        const rang = new Map(); util.forEach(j => { if (j !== i) cs[j].forEach((x, k) => rang.set(x.k, k / cs[j].length)); });
        const m = new Map(cs[i].map(x => { const l = [...x.v].filter(k => rang.has(k)).map(k => rang.get(k)); return [x.k, l.length ? l.reduce((a, b) => a + b, 0) / l.length : .5]; }));
        cs[i].sort((a, b) => m.get(a.k) - m.get(b.k)); });
      const haut = Math.max(1, ...util.map(i => cs[i].length)) * (H + GY), court = (t, n) => t.length > n ? t.slice(0, n - 1) + "…" : t;
      util.forEach((i, c) => cs[i].forEach((x, r) => pos.set(x.k, { x: X[c], y: Y0 + (haut - cs[i].length * (H + GY)) / 2 + r * (H + GY) })));
      const W = util.length ? X[X.length - 1] + L + 24 + (plus[plus.length - 1] ? 160 : 0) : 100, HT = Y0 + haut + 4;
      let etiq = "";
      const liens = tr.map(e => {
        if (e.flux) { const p = pos.get(e.a), q = pos.get(e.b), y1 = p.y + H / 2 + 5, y2 = q.y + H / 2 - 5; let d, mx, my = (y1 + y2) / 2;
          if (p.x === q.x) { const g = 48 + Math.min(80, Math.abs(y2 - y1) * .2) + (y1 > y2 ? 40 : 0); d = `M${p.x + L},${y1}C${p.x + L + g},${y1} ${p.x + L + g},${y2} ${q.x + L + 3},${y2}`; mx = p.x + L + g * .75; }
          else { const av = p.x < q.x, u = av ? p.x + L : p.x, w = av ? q.x - 3 : q.x + L + 3, m = (u + w) / 2; d = `M${u},${y1}C${m},${y1} ${m},${y2} ${w},${y2}`; mx = m; }
          const t = court(e.lib, 26), l = t.length * 6 + 12, x = Math.max(mx - l / 2, p.x === q.x ? p.x + L + 12 : 2), al = e.al ? "alerte" : "", pa = e.c.includes("pale") ? "pale" : "";
          etiq += `<g class="lf ${al} ${pa}"><rect x="${x}" y="${my - 9}" width="${l}" height="18" rx="9"/><text x="${x + l / 2}" y="${my + 4}">${esc(t)}</text></g>`;
          return `<path class="li ${e.c}" d="${d}" marker-end="url(#dep-f${e.al ? "a" : ""})"><title>${esc(e.titre)}</title></path>`; }
        let p = pos.get(e.a), q = pos.get(e.b); if (p.x > q.x) [p, q] = [q, p]; const y1 = p.y + H / 2, y2 = q.y + H / 2;
        const d = p.x === q.x ? `M${p.x},${y1}C${p.x - 26},${y1} ${p.x - 26},${y2} ${p.x},${y2}` : `M${p.x + L},${y1}C${p.x + L + GX / 2},${y1} ${q.x - GX / 2},${y2} ${q.x},${y2}`;
        return `<path class="li ${e.c}" d="${d}"><title>${esc(e.titre)}</title></path>`; }).join("");
      const noeuds = [...pos].map(([k, p]) => { const x = N(k), c = caches(x), parNom = PAR_NOM.has(x.t);
        return `<g class="nd ${C.n(k)}" data-dep-n="${esc(k)}" tabindex="0" role="button" aria-label="${esc(nom(x))}" transform="translate(${p.x},${p.y})"><title>${esc(x.id + (x.nom ? " – " + x.nom : ""))}</title><rect class="f" width="${L}" height="${H}" rx="6"/><rect y="6" width="5" height="${H - 12}" rx="2" fill="var(${coul(x)})"/>
          <text class="t1" x="13" y="18">${esc(court(nom(x), echanges() ? 16 : 20))}</text><text class="t2" x="13" y="33">${esc(court(parNom ? T[x.t][2] : x.nom || T[x.t][2], echanges() ? 19 : 24))}</text>${c ? `<g class="pl" data-dep-plus="${esc(k)}" transform="translate(${L - 4},2)"><title>Déplier ${c} voisin(s)</title><circle r="9"/><text y="4">+${c}</text></g>` : ""}</g>`; }).join("");
      const x0 = z.scrollLeft, y0 = z.scrollTop;
      z.innerHTML = `<svg width="${W}" height="${HT}" viewBox="0 0 ${W} ${HT}" role="group" aria-label="${echanges() ? "Échanges" : "Dépendances"} en colonnes"><defs>${["", "a"].map(a => `<marker id="dep-f${a}" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="5" markerHeight="5" orient="auto"><path class="fle ${a ? "alerte" : ""}" d="M0,0L8,4L0,8Z"/></marker>`).join("")}</defs>${util.map((i, c) => `<text class="et" x="${X[c]}" y="18">${COLS[i].toUpperCase()}</text>`).join("")}${liens}${etiq}${noeuds}</svg>`;
      z.scrollLeft = x0; z.scrollTop = y0;                              // l'élément choisi reste visible, sans faire bouger la page
      const p = pos.get(S.sel); if (!p) return;
      if (p.x < z.scrollLeft || p.x + L > z.scrollLeft + z.clientWidth) z.scrollLeft = p.x + L / 2 - z.clientWidth / 2;
      if (p.y < z.scrollTop || p.y + H > z.scrollTop + z.clientHeight) z.scrollTop = p.y + H / 2 - z.clientHeight / 2;
    }

    const style = () => [
      { selector: "node", style: { label: "data(l)", shape: "data(f)", "background-color": "data(c)", color: css("--ink"), "font-size": Math.min(20, 11 / Math.min(1, cy.zoom())), "text-valign": "bottom", "text-margin-y": 4, "text-wrap": "wrap", "text-max-width": 110, width: 30, height: 30, "border-width": 0,
        "text-background-color": css("--card"), "text-background-opacity": .85, "text-background-padding": 2 } },
      { selector: "edge", style: { width: 1.6, "line-color": css("--dl"), "target-arrow-color": css("--dl"), "target-arrow-shape": "triangle", "curve-style": "bezier", "arrow-scale": .9 } },
      { selector: "edge.nodep", style: { "line-style": "dashed", "target-arrow-shape": "none" } }, { selector: ".pale", style: { opacity: .3 } },
      { selector: "node.haut", style: { "border-width": 4, "border-color": css("--dh") } }, { selector: "node.bas", style: { "border-width": 4, "border-color": css("--db") } },
      { selector: "node.sel", style: { "border-width": 6, "border-color": css("--navy"), width: 38, height: 38, "font-weight": 700 } },
      { selector: "edge.haut", style: { "line-color": css("--dh"), "target-arrow-color": css("--dh"), width: 2.6 } }, { selector: "edge.bas", style: { "line-color": css("--db"), "target-arrow-color": css("--db"), width: 2.6 } },
      { selector: "edge.rac", style: { "target-arrow-shape": "none" } },
      { selector: "edge.flux", style: { label: "data(l)", "line-color": css("--db"), "target-arrow-color": css("--db"), width: 2.4, color: css("--ink"), "font-size": Math.min(18, 10 / Math.min(1, cy.zoom())), "text-background-color": css("--card"), "text-background-opacity": .9, "text-background-padding": 2 } },
      { selector: "edge.alerte", style: { "line-color": css("--da"), "target-arrow-color": css("--da") } }];
    function libre(C) {
      if (typeof cytoscape !== "function") { $(".dep-cy").textContent = "Dessin libre indisponible dans cette version du portail."; return; }
      if (!cy) { cy = cytoscape({ container: $(".dep-cy"), minZoom: .2, maxZoom: 2.5 }); cy.on("tap", "node", v => choisir(v.target.id())); cy.on("dbltap", "node", v => deplier(v.target.id())); }
      const L = [...G.N.values()].filter(x => visible(x.k)), ids = new Set(L.map(x => x.k)), c = [...ids].sort().join("|"), refaire = c !== cle; cle = c;
      cy.batch(() => { if (refaire) cy.elements().remove();                 // toujours reconstruit dans le même ordre
       
        L.forEach(x => { const m = caches(x), d = { id: x.k, l: nom(x) + (m ? `  (+${m})` : ""), f: FORMES[x.t], c: css(coul(x)) }, n = cy.getElementById(x.k); if (n.length) n.data(d); else cy.add({ data: d }); cy.getElementById(x.k).classes(C.n(x.k)); });
        cy.edges().remove(); traits(C).forEach(e => cy.add({ data: { id: e.id, source: e.a, target: e.b, l: e.lib || "" }, classes: e.c })); });
      cy.style(style()); cy.resize();
      if (refaire) { const r = {};                                       // départ en colonnes, sans hasard : le même graphe donne toujours le même dessin
        L.forEach(x => { const c = T[x.t][1], i = r[c] = (r[c] || 0) + 1; cy.getElementById(x.k).position({ x: c * 150 + (i % 3) * 17, y: i * 70 + c * 23 }); }); }
      if (refaire) cy.layout({ name: "cose", animate: false, randomize: false, nodeRepulsion: echanges() ? 900000 : 90000, idealEdgeLength: echanges() ? 110 : 80, nodeOverlap: echanges() ? 60 : 20, padding: 24 }).run();
      if (refaire) cy.style(style());                                    // textes lisibles même quand le dessin est réduit
    }

    function detailEchanges(x) {
      const v = t => [...x.v].filter(k => N(k).t === t), noms = (l, m = 15) => { const u = [...new Set(l)].map(k => (N(k).t === "vlan" && N(k).nom ? `${N(k).id} (${N(k).nom})` : nom(N(k)))); return u.slice(0, m).join(", ") + (u.length > m ? `… et ${u.length - m} autre(s)` : ""); };
      const F = G.F.filter(f => G.touche(f, x.k)), vl = v("vlan"), p = [], sv = x.t === "fw" ? [...new Set(vl.flatMap(k => [...N(k).v].filter(y => N(y).t === "si")))] : v("si"), dit = (l, un) => { if (l.length) p.push(`<b>${un}</b> : ${esc(noms(l))}`); };
      dit(vl, `${vl.length} VLAN raccordé(s)`);
      if (x.t === "fw") { dit(sv, `<span data-dep-sis="${sv.length}">${sv.length} système(s) raccordé(s)</span>`); dit(v("ext"), "Accès du site");
        if (!vl.length) p.push("<span class=\"dep-al\">Aucun VLAN raccordé connu</span> : dans le Plan IP de WerbMap, donnez à cet équipement l'adresse de passerelle de ses VLAN (ou cochez « Actif passerelle »), puis republiez (WerbMap 1.56.0 ou plus)"); }
      else if (x.t === "si") { dit(vl.flatMap(k => [...N(k).v].filter(y => N(y).t === "fw")), "Passe par"); dit([...new Set(vl.flatMap(k => [...N(k).v].filter(y => N(y).t === "si" && y !== x.k)))], "Autres systèmes sur les mêmes VLAN"); }
      else if (x.t === "vlan") { dit(v("fw"), "Passerelle ou pare-feu"); dit(sv, `${sv.length} système(s)`); dit(v("actif"), `${v("actif").length} actif(s)`); }
      else if (x.t === "actif") dit([...x.sis], "Système");
      const l = F.filter(garde).sort((a, b) => !!b.alerte - !!a.alerte || nom(N(a.a)).localeCompare(nom(N(b.a)), "fr", { numeric: true })), bout = k => `${esc(nom(N(k)))}${N(k).sis.size ? ` <span class="small muted">${esc(noms([...N(k).sis], 2))}</span>` : ""}`, al = F.filter(f => f.alerte).length, MAX = 100;
      return `<div class="row"><b>${esc(nom(x))}</b><span>${esc([PAR_NOM.has(x.t) ? T[x.t][2] : x.nom || T[x.t][2], x.info].filter(Boolean).join(" · "))}</span>${x.her ? `<span><i class="dep-niv" style="background:var(${coul(x)})"></i>criticité ${x.t === "vlan" ? "des systèmes raccordés" : "héritée"} ${x.her}</span>` : ""}${caches(x) ? `<button type="button" class="small" data-dep-plus="${esc(x.k)}">Déplier ses voisins</button>` : ""}</div>
        <p>${p.join(".<br>")}${p.length ? "." : ""}</p><p data-dep-nbflux="${F.length}">${F.length ? `<b>${F.length} flux autorisé(s)</b> ${x.t === "fw" ? "déclaré(s) sur cet équipement" : "déclaré(s)"}${al ? `, dont <span class="dep-al">${al} à vérifier</span>` : ""}${l.length < F.length ? ` ; ${l.length} après filtre` : ""}.` : "Aucun flux autorisé déclaré."}</p>
        @@TAB${l.length ? `<div class="dep-flux tablewrap"><table class="t"><thead><tr><th>Source</th><th>Destination</th><th>Protocole</th><th>Pare-feu</th><th>Justification</th></tr></thead><tbody>${l.slice(0, MAX).map(f => `<tr data-dep-f="${esc(f.id)}"><td>${bout(f.a)}</td><td>${f.double ? "↔ " : ""}${bout(f.b)}</td><td>${esc(f.labs.join(", "))}</td><td>${f.pf ? esc(N(f.pf).id) : "—"}</td><td>${f.alerte ? `<span class="dep-al">⚠ ${esc(f.alerte)}</span>${f.juste ? "<br>" : ""}` : ""}${esc(f.juste)}</td></tr>`).join("")}</tbody></table>${l.length > MAX ? `<p class="small muted">${l.length - MAX} autre(s) : filtrez par protocole.</p>` : ""}</div>` : ""}`;
    }
    function detail(C) {
      $(".dep-tab").hidden = true;
      const x = G.N.get(S.sel), z = $(".dep-detail"), msg = S.msg ? `<div class="warnbox small">${esc(S.msg)}</div>` : "";
      if (!x) { z.innerHTML = msg + '<p class="muted">Choisissez un élément pour voir ' + (echanges() ? "ses VLAN, les systèmes raccordés et les flux autorisés." : "ce qu'une panne toucherait et ce dont il a besoin.") + '</p>'; return; }
      if (echanges()) { const [d, tab] = detailEchanges(x).split("@@TAB"); z.innerHTML = msg + d; $(".dep-tab").innerHTML = tab; $(".dep-tab").hidden = !tab.trim(); return; }
      const hors = [...C.h].filter(k => !S.vus.has(k)), red = G.E.filter(e => e.r === "redondé avec" && (e.a === x.k || e.b === x.k)).map(e => e.a === x.k ? e.b : e.a), mb = red.length ? baies(x.k).filter(b => red.some(r => baies(r).includes(b))) : [];
      const l = [...C.h].map(k => nom(N(k))), liste = l.slice(0, 25).join(", ") + (l.length > 25 ? `… et ${l.length - 25} autre(s)` : "");
      z.innerHTML = `${msg}<div class="row"><b>${esc(nom(x))}</b><span>${esc([PAR_NOM.has(x.t) ? T[x.t][2] : x.nom || T[x.t][2], x.info].filter(Boolean).join(" · "))}</span><span><i class="dep-niv" style="background:var(${coul(x)})"></i>${x.her ? "criticité héritée " + x.her : "aucun SI connu"}</span>
          ${caches(x) ? `<button type="button" class="small" data-dep-plus="${esc(x.k)}">Déplier ses voisins</button>` : ""}${hors.length ? `<button type="button" class="small" data-dep-impact>Afficher tout l'impact (+${hors.length})</button>` : ""}</div>
        <p data-dep-impacte="${C.h.size}">${C.h.size ? `<b style="color:var(--dh)">En cas de panne, ${C.h.size} élément(s) touché(s)</b> : ${esc(liste)}.` : "En cas de panne : aucun élément connu n'en dépend."}${red.length ? ` Redondé avec ${esc(red.map(k => N(k).id).join(", "))}${mb.length ? `, mais <b style="color:var(--dh)">dans la même baie</b> (${esc(mb.map(k => N(k).id).join(", "))})` : ""}.` : ""}</p>`;
    }
    function dessiner() {
      if (!$(".dep-detail")) return;
      const C = classes(), l = S.vue === "libre"; $(".dep-col").hidden = l; $(".dep-cy").hidden = !l;
      racine.querySelectorAll("[data-dep-vue]").forEach(b => b.setAttribute("aria-pressed", String(b.dataset.depVue === S.vue))); fermer();
      detail(C); if (l) libre(C); else colonnes(C);
    }
    /* « Partir de » : champ avec autocomplétion (modèle COMBO des TAG) : liste entière au clic, filtre à la frappe, familles en pastilles.
       Les plus critiques d'abord ; à la frappe, ceux dont le TAG ou le nom commence par le texte passent devant. */
    const plat = t => String(t).normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase(), L_MAX = 100;
    let fam = "", texte = "", actif = 0, proposes = [];
    const champ = () => $("[data-dep-depart]"), ouvert = () => !!$(".dep-pop") && !$(".dep-pop").hidden;
    function fermer() { const c = champ(); if (!c) return; $(".dep-pop").hidden = true; c.setAttribute("aria-expanded", "false"); c.removeAttribute("aria-activedescendant"); const x = G.N.get(S.sel); c.value = x ? nom(x) : ""; texte = ""; }
    function lister() {
      const mots = plat(texte).split(/\s+/).filter(Boolean), exact = x => !!texte.trim() && [x.id, x.nom].some(t => plat(t) === plat(texte.trim())), debut = x => exact(x) ? -1 : mots.length && [x.id, x.nom].some(t => plat(t).startsWith(mots[0])) ? 0 : 1;
      const trouves = [...G.N.values()].filter(x => { const t = plat([x.id, x.nom, x.info, T[x.t][0], T[x.t][2]].join(" ")); return mots.every(m => t.includes(m)); });
      const nb = t => trouves.filter(x => x.t === t).length, fams = Object.keys(T).filter(t => [...G.N.values()].some(x => x.t === t)), l = trouves.filter(x => !fam || x.t === fam);
      const tri = l.map(x => ({ x, d: debut(x), r: fams.indexOf(x.t) })).sort((a, b) => a.r - b.r || a.d - b.d || b.x.her - a.x.her || nom(a.x).localeCompare(nom(b.x), "fr", { numeric: true }));
      // Trop de réponses : chaque famille garde sa part, pour que les baies ne soient pas repoussées hors de la liste par les actifs
      const part = fam ? L_MAX : Math.max(8, Math.floor(L_MAX / Math.max(1, fams.length))), pris = {}, vus = tri.length <= L_MAX ? tri : tri.filter(o => (pris[o.r] = (pris[o.r] || 0) + 1) <= part);
      proposes = vus.map(o => o.x.k); if (!actif) actif = Math.max(0, vus.findIndex(o => o.d < 0));   // nom exact : proposé d'office
      actif = Math.min(actif, Math.max(0, proposes.length - 1));
      let g = "";
      $(".dep-pop").innerHTML = `<div class="dep-fam" role="group" aria-label="Famille">${[["", "Tout", trouves.length], ...fams.map(t => [t, T[t][0], nb(t)])].map(([t, lib, n]) => `<button type="button" tabindex="-1" data-dep-fam="${t}" aria-pressed="${t === fam}">${esc(lib)} ${n}</button>`).join("")}</div>
        <div class="dep-opts" id="dep-liste" role="listbox" aria-label="Éléments">${vus.map(({ x }, i) => { const t = x.t !== g ? `<div class="dep-gr" role="presentation">${esc(T[x.t][0])}</div>` : ""; g = x.t;
          return `${t}<div class="dep-op${i === actif ? " actif" : ""}" id="dep-o${i}" role="option" aria-selected="${i === actif}" data-dep-op="${esc(x.k)}"><i class="dep-niv" style="background:var(${coul(x)})"></i><b>${esc(nom(x))}</b><span class="dep-lib small muted">${esc(PAR_NOM.has(x.t) ? x.info : x.nom)}</span>${x.her ? `<span class="small muted">crit. ${x.her}</span>` : ""}</div>`; }).join("") || '<div class="dep-op muted" data-dep-rien>Aucun élément ne correspond.</div>'}
        ${vus.length < tri.length ? `<div class="small muted" style="padding:8px" data-dep-reste>${tri.length - vus.length} autre(s) : tapez quelques lettres${fam ? "" : " ou choisissez une famille"}.</div>` : ""}</div>`;
      marquer();
    }
    function marquer() { const c = champ(); racine.querySelectorAll("[data-dep-op]").forEach((o, i) => { o.classList.toggle("actif", i === actif); o.setAttribute("aria-selected", String(i === actif)); if (i === actif) o.scrollIntoView({ block: "nearest" }); });
      if (proposes.length) c.setAttribute("aria-activedescendant", "dep-o" + actif); else c.removeAttribute("aria-activedescendant"); }
    function ouvrir() { if (ouvert()) return; texte = ""; actif = 0; $(".dep-pop").hidden = false; champ().setAttribute("aria-expanded", "true"); champ().select(); lister(); }
    const partir = k => { if (!G.N.has(k)) return; agir(() => { S.sel = k; S.vus = depart(k); S.types.add(N(k).t); }); const c = $(`[data-dep-type="${N(k).t}"]`); if (c) c.checked = true; };
    racine.addEventListener("focusin", ev => { if (ev.target === champ()) ouvrir(); });
    racine.addEventListener("focusout", ev => { if (ev.target === champ()) fermer(); });
    racine.addEventListener("mousedown", ev => { if (ev.target.closest(".dep-pop")) ev.preventDefault(); });   // le champ garde la main
    racine.addEventListener("input", ev => { if (ev.target !== champ()) return; const v = champ().value; if (!ouvert()) ouvrir(); champ().value = v; texte = v; actif = 0; lister(); });

    const agir = f => { S.msg = ""; f(); dessiner(); };
    const choisir = k => agir(() => { S.sel = k; if (echanges()) depart(k).forEach(v => S.vus.add(v)); }), deplier = k => agir(() => N(k).v.forEach(v => S.vus.add(v)));

    racine.addEventListener("click", ev => {
      const t = s => ev.target.closest(s); let b;
      if ((b = t("[data-dep-site]"))) opts.surSite(b.dataset.depSite);
      else if (ev.target === champ()) ouvrir();
      else if ((b = t("[data-dep-fam]"))) { fam = b.dataset.depFam; actif = 0; lister(); }
      else if ((b = t("[data-dep-op]"))) partir(b.dataset.depOp);
      else if ((b = t("[data-dep-mode]"))) { if (b.dataset.depMode !== S.mode) { const k = S.sel; S.mode = b.dataset.depMode; S.msg = ""; regler(k); squelette(); const c = $(`[data-dep-mode="${S.mode}"]`); if (c) c.focus(); } }
      else if ((b = t("[data-dep-vue]"))) agir(() => { S.vue = b.dataset.depVue; });
      else if ((b = t("[data-dep-plus]"))) deplier(b.dataset.depPlus);
      else if (t("[data-dep-impact]")) agir(() => G.suivre(S.sel, "sub").forEach(k => S.vus.add(k)));
      else if (t("[data-dep-tout]")) agir(() => { const l = [...G.N.values()].filter(passe); if (l.length > TROP) S.msg = `${l.length} éléments : trop pour un dessin lisible. Filtrez par type ou par criticité, ou partez d'un élément.`; else { S.sel = ""; S.vus = new Set(G.N.keys()); } });
      else if ((b = t("[data-dep-n]"))) choisir(b.dataset.depN);
    });
    racine.addEventListener("change", ev => { const e = ev.target, d = e.dataset;
      if (d.depCrit !== undefined) agir(() => { S.crit = +e.value; }); else if (d.depProto !== undefined) agir(() => { S.proto = e.value; }); else if (d.depType) agir(() => { S.types[e.checked ? "add" : "delete"](d.depType); }); });
    racine.addEventListener("keydown", ev => { if (ev.target !== champ()) return;
      if (ev.key === "ArrowDown" || ev.key === "ArrowUp") { ev.preventDefault(); if (!ouvert()) return ouvrir(); actif = Math.max(0, Math.min(proposes.length - 1, actif + (ev.key === "ArrowDown" ? 1 : -1))); marquer(); }
      else if (ev.key === "Enter" && ouvert()) { ev.preventDefault(); if (proposes[actif]) partir(proposes[actif]); }
      else if (ev.key === "Escape" && ouvert()) { ev.stopPropagation(); fermer(); } });
    racine.addEventListener("keydown", ev => { const n = ev.target.closest("[data-dep-n]"); if (!n || (ev.key !== "Enter" && ev.key !== " ")) return; ev.preventDefault(); const k = n.dataset.depN; choisir(k); const r = [...racine.querySelectorAll("[data-dep-n]")].find(x => x.dataset.depN === k); if (r) r.focus(); });
    return { charger, etat: () => ({ mode: S.mode, vue: S.vue, sel: S.sel, site: S.site, libre: cy ? cy.nodes().length : 0, choisi: cy ? cy.nodes(".sel").map(n => n.id()) : [] }) };
  }
  return Object.freeze({ monter, construire, construireEchanges });
})();
window.WerbDependances = WerbDependances;
