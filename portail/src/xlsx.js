/*! WerbSMSI – Développé par @WerbHat */
/* Classeurs Excel (.xlsx) sans bibliothèque externe : archive ZIP compressée par le navigateur (CompressionStream),
   feuilles en SpreadsheetML. Écriture : ligne de titres, largeurs, volet figé, filtre, listes déroulantes (valeurs ou
   plage d'une feuille de listes), dates au format date Excel, feuilles masquées, propriétés signées. Lecture : valeurs
   des cellules (texte partagé ou en ligne, nombres, booléens), feuille par feuille.
   Les cellules sont écrites en valeurs ; une cellule { f } porte une formule (classeur de simulation, 1.33.0), recalculée par Excel à l'ouverture.
   Copie de WerbExploitation (reprise de WerbAssets 1.4.0), utilisée par le dossier d'audit du portail (détail des bases). */
"use strict";
const WerbXlsx = (() => {
  const TYPE = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
  const NS_R = "http://schemas.openxmlformats.org/officeDocument/2006/relationships";
  const TAILLE_MAX = 20 * 1024 * 1024;
  const LIGNES_LISTES = 2000;                              // étendue des listes déroulantes sous la ligne de titres
  const STYLE = { titre: 1, cellule: 2, info: 3, date: 4, nombre: 5, saisie: 6, resultat: 7, saisieTexte: 8, pourcent: 9 };   // index cellXfs de styles() ; saisie : cellule à modifier (fond jaune)
  const EPOQUE = Date.UTC(1899, 11, 30);                   // jour 0 des dates Excel (calendrier 1900)
  // Date ISO (AAAA-MM-JJ) → cellule date Excel ; autre texte : inchangé
  const date = iso => { const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(iso || ""); return m ? { v: (Date.UTC(+m[1], +m[2] - 1, +m[3]) - EPOQUE) / 86400000, s: STYLE.date, n: true } : iso; };
  // Numéro de série Excel → date ISO
  const isoDe = n => new Date(EPOQUE + Math.round(+n) * 86400000).toISOString().slice(0, 10);

  const CRC = (() => {
    const t = new Uint32Array(256);
    for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; }
    return t;
  })();
  const crc32 = u => { let c = 0xFFFFFFFF; for (let i = 0; i < u.length; i++) c = CRC[(c ^ u[i]) & 255] ^ (c >>> 8); return (c ^ 0xFFFFFFFF) >>> 0; };
  const flux = (data, transformation) => new Response(new Blob([data]).stream().pipeThrough(transformation)).arrayBuffer();
  const X = s => String(s ?? "").replace(/[&<>"]/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c])).replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F]/g, "");
  const lettre = n => { let s = ""; while (n > 0) { const m = (n - 1) % 26; s = String.fromCharCode(65 + m) + s; n = Math.floor((n - 1) / 26); } return s; };
  const numero = s => { let n = 0; for (const ch of s) n = n * 26 + ch.charCodeAt(0) - 64; return n; };

  /* ---------- ZIP ---------- */
  async function zip(entrees) {   // [[chemin, texte]] → Blob
    const te = new TextEncoder(), parts = [], central = [];
    let off = 0;
    for (const [chemin, texte] of entrees) {
      const brut = te.encode(texte), nom = te.encode(chemin), crc = crc32(brut);
      let data = brut, meth = 0;
      if ("CompressionStream" in window) {
        try { data = new Uint8Array(await flux(brut, new CompressionStream("deflate-raw"))); meth = 8; } catch (e) { data = brut; meth = 0; }
      }
      const h = new DataView(new ArrayBuffer(30));
      h.setUint32(0, 0x04034b50, true); h.setUint16(4, 20, true); h.setUint16(6, 0x0800, true); h.setUint16(8, meth, true); h.setUint16(12, 0x21, true);
      h.setUint32(14, crc, true); h.setUint32(18, data.length, true); h.setUint32(22, brut.length, true); h.setUint16(26, nom.length, true);
      parts.push(h.buffer, nom, data);
      const c = new DataView(new ArrayBuffer(46));
      c.setUint32(0, 0x02014b50, true); c.setUint16(4, 20, true); c.setUint16(6, 20, true); c.setUint16(8, 0x0800, true); c.setUint16(10, meth, true); c.setUint16(14, 0x21, true);
      c.setUint32(16, crc, true); c.setUint32(20, data.length, true); c.setUint32(24, brut.length, true); c.setUint16(28, nom.length, true); c.setUint32(42, off, true);
      central.push(c.buffer, nom);
      off += 30 + nom.length + data.length;
    }
    const taille = central.reduce((s, p) => s + p.byteLength, 0), fin = new DataView(new ArrayBuffer(22));
    fin.setUint32(0, 0x06054b50, true); fin.setUint16(8, entrees.length, true); fin.setUint16(10, entrees.length, true);
    fin.setUint32(12, taille, true); fin.setUint32(16, off, true);
    return new Blob([...parts, ...central, fin.buffer], { type: TYPE });
  }

  // Renvoie une fonction chemin → texte (null si absent)
  function unzip(buf) {
    const dv = new DataView(buf);
    let e = buf.byteLength - 22;
    while (e >= 0 && dv.getUint32(e, true) !== 0x06054b50) e--;
    if (e < 0) throw new Error("Fichier Excel illisible (archive invalide).");
    const n = dv.getUint16(e + 10, true), td = new TextDecoder(), fichiers = {};
    let o = dv.getUint32(e + 16, true);
    for (let i = 0; i < n; i++) {
      const meth = dv.getUint16(o + 10, true), csz = dv.getUint32(o + 20, true), nl = dv.getUint16(o + 28, true), xl = dv.getUint16(o + 30, true), cl = dv.getUint16(o + 32, true), lo = dv.getUint32(o + 42, true);
      fichiers[td.decode(new Uint8Array(buf, o + 46, nl))] = { meth, csz, lo };
      o += 46 + nl + xl + cl;
    }
    return async chemin => {
      const f = fichiers[chemin];
      if (!f) return null;
      const data = new Uint8Array(buf, f.lo + 30 + dv.getUint16(f.lo + 26, true) + dv.getUint16(f.lo + 28, true), f.csz);
      if (f.meth === 0) return td.decode(data);
      if (!("DecompressionStream" in window)) throw new Error("Navigateur trop ancien pour lire les fichiers Excel.");
      return td.decode(await flux(data, new DecompressionStream("deflate-raw")));
    };
  }

  /* ---------- Écriture ---------- */
  function styles() {
    const bord = `<border><left style="thin"><color rgb="FFBFBFBF"/></left><right style="thin"><color rgb="FFBFBFBF"/></right><top style="thin"><color rgb="FFBFBFBF"/></top><bottom style="thin"><color rgb="FFBFBFBF"/></bottom><diagonal/></border>`;
    const xf = (police, fond, format = 49) => `<xf numFmtId="${format}" fontId="${police}" fillId="${fond}" borderId="1" xfId="0" applyNumberFormat="1" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment vertical="top" wrapText="1"/></xf>`;
    return `<?xml version="1.0" encoding="UTF-8" standalone="yes"?><styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">`
      + `<numFmts count="2"><numFmt numFmtId="164" formatCode="dd/mm/yyyy"/><numFmt numFmtId="165" formatCode="0.0"/></numFmts>`
      + `<fonts count="4"><font><sz val="10"/><name val="Calibri"/></font><font><b/><sz val="10"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font><font><i/><sz val="10"/><color rgb="FF595959"/><name val="Calibri"/></font><font><b/><sz val="10"/><color rgb="FF1F3864"/><name val="Calibri"/></font></fonts>`
      + `<fills count="5"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill><fill><patternFill patternType="solid"><fgColor rgb="FF1F3864"/><bgColor indexed="64"/></patternFill></fill><fill><patternFill patternType="solid"><fgColor rgb="FFEEF2F7"/><bgColor indexed="64"/></patternFill></fill><fill><patternFill patternType="solid"><fgColor rgb="FFFFF2CC"/><bgColor indexed="64"/></patternFill></fill></fills>`
      + `<borders count="2"><border><left/><right/><top/><bottom/><diagonal/></border>${bord}</borders>`
      + `<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>`
      + `<cellXfs count="10"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>${xf(1, 2)}${xf(0, 0)}${xf(2, 3)}${xf(0, 0, 164)}${xf(0, 0, 0)}${xf(0, 4, 0)}${xf(3, 0, 0)}${xf(0, 4)}${xf(3, 0, 165)}</cellXfs>`
      + `<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles><\/styleSheet>`;   // « <\/ » : pas de fin de balise style dans le livrable
  }
  // Feuille : { nom, lignes: [[valeur | { v, s, n } | { f, s }]], filtre (false : pas de filtre), largeurs: [n], listes: [{ col (0 = A), valeurs: [] | plage: "Listes!$A$2:$A$9", strict }],
  //           info: [index de colonnes grisées], cachee }
  // Les cellules sont au format Texte (numFmt 49) : Excel garde « 0012 », « 10.1.1.0/24 » ou « 1;254 » tels quels ; n : nombre (dates).
  // Liste stricte : Excel refuse une autre valeur ; sinon il avertit seulement. Une plage évite la limite de 255 caractères des valeurs.
  function feuille(f) {
    const nc = Math.max(1, ...f.lignes.map(l => l.length)), info = new Set(f.info || []);
    const cellule = (c, i, j) => {
      const o = c !== null && typeof c === "object" ? c : { v: c };
      const ref = lettre(j + 1) + (i + 1), s = ` s="${o.s ?? (i === 0 ? STYLE.titre : info.has(j) ? STYLE.info : STYLE.cellule)}"`, v = o.v;
      if (o.f) return `<c r="${ref}"${s}><f>${X(o.f)}</f></c>`;   // formule sans valeur en cache : calculée par Excel à l'ouverture (calcPr)
      if (v === "" || v === null || v === undefined) return `<c r="${ref}"${s}/>`;
      if (o.n && Number.isFinite(+v)) return `<c r="${ref}"${s}><v>${+v}</v></c>`;
      return `<c r="${ref}"${s} t="inlineStr"><is><t xml:space="preserve">${X(v)}</t></is></c>`;
    };
    const donnees = f.lignes.map((l, i) => `<row r="${i + 1}">${l.map((c, j) => cellule(c, i, j)).join("")}</row>`).join("");
    const listes = (f.listes || []).filter(l => l.plage || (l.valeurs && l.valeurs.length)).map(l => {
      const col = lettre(l.col + 1), formule = l.plage || `"${l.valeurs.map(v => String(v).replace(/[",]/g, " ")).join(",")}"`;
      const msg = l.strict ? `errorStyle="stop" errorTitle="Valeur hors liste" error="Choisissez une valeur de la liste : une autre valeur serait rejetée à l'import."`
        : `errorStyle="warning" errorTitle="Valeur hors liste" error="Cette valeur n'est pas dans la liste : elle sera signalée à l'import."`;
      return `<dataValidation type="list" ${msg} allowBlank="1" showErrorMessage="1" sqref="${col}2:${col}${LIGNES_LISTES + 1}"><formula1>${X(formule)}</formula1></dataValidation>`;
    });
    return `<?xml version="1.0" encoding="UTF-8" standalone="yes"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">`
      + `<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>`
      + `<cols>${Array.from({ length: nc }, (_, j) => `<col min="${j + 1}" max="${j + 1}" width="${(f.largeurs && f.largeurs[j]) || 18}" customWidth="1"/>`).join("")}</cols>`
      + `<sheetData>${donnees}</sheetData>${f.lignes.length > 1 && f.filtre !== false ? `<autoFilter ref="A1:${lettre(nc)}${f.lignes.length}"/>` : ""}`
      + (listes.length ? `<dataValidations count="${listes.length}">${listes.join("")}</dataValidations>` : "") + `</worksheet>`;
  }
  // Classeur à partir de feuilles (voir feuille) ; titre et signature dans les propriétés du fichier
  function classeur(feuilles, { titre = "", signature = "" } = {}) {
    const nom = f => X(f.nom.replace(/[[\]:*?/\\]/g, " ").slice(0, 31));
    const fichiers = [
      ["[Content_Types].xml", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/><Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-package.core-properties+xml"/>${feuilles.map((f, i) => `<Override PartName="/xl/worksheets/sheet${i + 1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>`).join("")}</Types>`],
      ["_rels/.rels", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/><Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>`],
      ["docProps/core.xml", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?><cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:dcterms="http://purl.org/dc/terms/" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><dc:title>${X(titre)}</dc:title><dc:creator>@WerbHat</dc:creator><dc:description>${X(signature)}</dc:description><dcterms:created xsi:type="dcterms:W3CDTF">${new Date().toISOString().slice(0, 19)}Z</dcterms:created></cp:coreProperties>`],
      ["xl/workbook.xml", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="${NS_R}"><sheets>${feuilles.map((f, i) => `<sheet name="${nom(f)}" sheetId="${i + 1}"${f.cachee ? ` state="hidden"` : ""} r:id="rId${i + 1}"/>`).join("")}</sheets>${feuilles.some(f => f.lignes.some(l => l.some(c => c && typeof c === "object" && c.f))) ? `<calcPr calcId="191029" fullCalcOnLoad="1"/>` : ""}</workbook>`],
      ["xl/_rels/workbook.xml.rels", `<?xml version="1.0" encoding="UTF-8" standalone="yes"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">${feuilles.map((f, i) => `<Relationship Id="rId${i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet${i + 1}.xml"/>`).join("")}<Relationship Id="rId${feuilles.length + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>`],
      ["xl/styles.xml", styles()],
      ...feuilles.map((f, i) => [`xl/worksheets/sheet${i + 1}.xml`, feuille(f)]),
    ];
    return zip(fichiers);
  }

  /* ---------- Lecture ---------- */
  // Renvoie { noms: [feuilles], lignes(nom) → [[valeur]] } ; lignes[0] = ligne 1, lignes[i][0] = colonne A
  async function lire(fichier) {
    if (fichier.size > TAILLE_MAX) throw new Error("Classeur trop volumineux (20 Mo au plus).");
    const texte = unzip(await fichier.arrayBuffer()), P = new DOMParser();
    const xml = async chemin => { const t = await texte(chemin); return t ? P.parseFromString(t, "application/xml") : null; };
    const balises = (d, t) => [...d.getElementsByTagNameNS("*", t)];
    const wb = await xml("xl/workbook.xml"), rel = await xml("xl/_rels/workbook.xml.rels");
    if (!wb || !rel) throw new Error("Ce fichier n'est pas un classeur Excel valide (.xlsx).");
    const cibles = {};
    balises(rel, "Relationship").forEach(r => { cibles[r.getAttribute("Id")] = r.getAttribute("Target"); });
    const feuilles = {};
    balises(wb, "sheet").forEach(s => {
      const t = cibles[s.getAttributeNS(NS_R, "id") || s.getAttribute("r:id")];
      if (t) feuilles[s.getAttribute("name")] = t.startsWith("/") ? t.slice(1) : "xl/" + t;
    });
    const partages = [], ss = await xml("xl/sharedStrings.xml");
    if (ss) balises(ss, "si").forEach(si => partages.push(balises(si, "t").filter(t => t.parentNode.localName !== "rPh").map(t => t.textContent).join("")));
    async function lignes(nom) {
      const d = feuilles[nom] ? await xml(feuilles[nom]) : null;
      if (!d) return [];
      const out = [];
      balises(d, "c").forEach(c => {
        const m = /^([A-Z]+)(\d+)$/.exec(c.getAttribute("r") || "");
        if (!m) return;
        const t = c.getAttribute("t"), v = balises(c, "v")[0];
        let val = "";
        if (t === "s") val = v ? partages[+v.textContent] ?? "" : "";
        else if (t === "inlineStr") val = balises(c, "t").map(x => x.textContent).join("");
        else if (t === "b") val = v ? v.textContent === "1" : "";
        else if (t === "d") val = v ? v.textContent.slice(0, 10) : "";   // date ISO (rare : LibreOffice, saisie stricte)
        else if (t !== "e" && v) val = t === "str" || isNaN(+v.textContent) ? v.textContent : +v.textContent;
        (out[+m[2] - 1] = out[+m[2] - 1] || [])[numero(m[1]) - 1] = val;
      });
      return out;
    }
    return { noms: Object.keys(feuilles), lignes };
  }

  return Object.freeze({ TYPE, STYLE, classeur, lire, lettre, date, isoDe });
})();
