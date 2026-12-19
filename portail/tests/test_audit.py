# -*- coding: utf-8 -*-
# WerbSMSI – Développé par @WerbHat
"""Dossier d'audit du portail (1.33.0, 🏢 Groupe › Préparer un audit) dans Microsoft Edge (Playwright pour Python).

    python portail/tests/test_audit.py [--visible]

Espace de démonstration (demo/SMSI_GROUPE_DEMO) copié dans le système de fichiers privé du navigateur (OPFS), avec le modèle Word du groupe
(modeles/Modele_entete.docx), date du navigateur figée au 13/12/2026.
Contrôles : entrée du menu Groupe ; modèle du groupe lu (balises) ; tableau des 10 familles × groupe et sites ; profil ANSSI (référence, familles) ;
autorisation demandée avant le choix du dossier ; dossier écrit sur deux niveaux au plus (00_Synthese, un dossier par famille), PDF valides
(en-tête du modèle avec logo, balises remplies, « Diffusion restreinte », numéros de page « Page x sur y »), synthèse avec la correspondance
exigences → preuves, bordereau avec l'empreinte SHA-256 de chaque pièce ; seconde production : dossier suffixé, rien de remplacé ; espace WerbSMSI
refusé comme dossier cible ; sans modèle : en-tête simple ; espace inchangé ; aucune erreur JavaScript. Captures : portail/tests/sortie/audit_*.png.
"""
import argparse
import base64
import functools
import hashlib
import http.server
import re
import sys
import threading
from datetime import datetime
from pathlib import Path

RACINE = Path(__file__).resolve().parents[2]
DEMO = RACINE / "demo" / "SMSI_GROUPE_DEMO"
SORTIE = Path(__file__).resolve().parent / "sortie"
sys.path.insert(0, str(Path(__file__).resolve().parent))
import test_grc as G   # même installation de l'espace de démonstration et même connexion

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

ECRIRE_B64 = """async ([chemin, b64]) => { let d = await navigator.storage.getDirectory();
  const parts = chemin.split("/"); const nom = parts.pop(); for (const p of parts) d = await d.getDirectoryHandle(p, { create: true });
  const u = Uint8Array.from(atob(b64), c => c.charCodeAt(0));
  const w = await (await d.getFileHandle(nom, { create: true })).createWritable(); await w.write(u); await w.close(); }"""
CIBLE = """(nom) => { window.showDirectoryPicker = async () => (await navigator.storage.getDirectory()).getDirectoryHandle(nom, { create: true }); }"""
LIRE = """async (nom) => { const res = {};
  const b64 = u => { let s = ""; for (let i = 0; i < u.length; i += 0x8000) s += String.fromCharCode.apply(null, u.subarray(i, i + 0x8000)); return btoa(s); };
  async function parcourir(d, c) { for await (const [n, h] of d.entries()) { if (h.kind === "directory") { res[c + n + "/"] = ""; await parcourir(h, c + n + "/"); } else res[c + n] = b64(new Uint8Array(await (await h.getFile()).arrayBuffer())); } }
  await parcourir(await (await navigator.storage.getDirectory()).getDirectoryHandle(nom, { create: true }), ""); return res; }"""


def pdf_texte(octets: bytes) -> str:
    """Textes des chaînes littérales du PDF (encodage WinAnsi, échappements octaux) : de quoi rechercher des mots."""
    t = octets.decode("latin-1")
    out = []
    for m in re.finditer(r"\((?:\\.|[^\\)])*\)", t):
        s = m.group(0)[1:-1]
        s = re.sub(r"\\([0-7]{3})", lambda x: bytes([int(x.group(1), 8)]).decode("cp1252", errors="replace"), s)
        out.append(s.replace("\\(", "(").replace("\\)", ")").replace("\\\\", "\\"))
    return re.sub(r"\s+", " ", " ".join(out))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--visible", action="store_true")
    a = ap.parse_args()
    from playwright.sync_api import sync_playwright

    SORTIE.mkdir(exist_ok=True)
    echecs, erreurs = [], []

    def ok(cond, msg):
        print(("  OK    " if cond else "  ÉCHEC ") + msg)
        if not cond:
            echecs.append(msg)

    fichiers = {f.relative_to(DEMO).as_posix(): f.read_text(encoding="utf-8") for f in sorted(DEMO.rglob("*.json"))}
    docx = base64.b64encode((DEMO / "modeles" / "Modele_entete.docx").read_bytes()).decode()

    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(G.Silencieux, directory=str(RACINE)))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    URL = f"http://127.0.0.1:{srv.server_address[1]}/portail/WerbSMSI.html"

    with sync_playwright() as p:
        nav = p.chromium.launch(channel="msedge", headless=not a.visible)
        ctx = nav.new_context(viewport={"width": 1440, "height": 1000}, accept_downloads=True)
        ctx.clock.install(time=datetime(2026, 12, 13, 9, 0, 0))
        ctx.add_init_script(G.SIMULATION)
        pg = ctx.new_page()
        pg.on("pageerror", lambda e: erreurs.append(str(e)))
        pg.on("console", lambda m: m.type == "error" and erreurs.append(m.text))
        pg.on("dialog", lambda d: d.accept())
        pg.goto(URL)
        pg.evaluate("() => { const b = document.querySelector(\"[data-act=debutComplet]\"); if (b) b.click(); }")
        pg.wait_for_timeout(300)
        for fen, btn in (("#ident-fen", "identFermer"), ("#demo-fen", "demoFermer")):
            if pg.locator(fen).count():
                pg.click(f"{fen} [data-act={btn}]"); pg.wait_for_timeout(150)
        for rel, texte in fichiers.items():
            pg.evaluate(G.ECRIRE, [f"SMSI/{rel}", texte])
        pg.evaluate(ECRIRE_B64, ["SMSI/modeles/Modele_entete.docx", docx])
        avant = pg.evaluate(G.EMPREINTES)
        pg.click("[data-act=espace]"); G.connecter(pg); pg.wait_for_selector("h1:has-text('Groupe Démo Industrie')")

        print("Menu et page")
        ok(pg.locator("#sidebar [data-wnav=audit]").count() == 1, "entrée « Préparer un audit » dans le menu")
        grp, pil = pg.locator("#sidebar [data-wgrp=groupe]").inner_text(), pg.locator("#sidebar [data-wgrp=pilotage]").inner_text()
        ok("Vue d'ensemble du groupe (GDI)" in grp and "Site LYON" in grp and "Site NANTES" in grp and pg.locator("#sidebar [data-wgrp=sites]").count() == 0,
           "menu « Groupe et sites » : vue d'ensemble du groupe en premier, puis un lien par site")
        ok(all(x in pil for x in ("Tableau de bord GRC", "Référentiel documentaire", "Préparer un audit")), "menu « Pilotage et audit » : tableau de bord, référentiel documentaire, audit")
        pg.locator("#sidebar").screenshot(path=str(SORTIE / "audit_menu.png"))
        pg.click("#sidebar [data-wnav=audit]"); pg.wait_for_selector("h1:has-text('Préparer un audit')")
        pg.wait_for_selector("[data-aud-modele]:has-text('modèle lu')", timeout=10000)
        mod = pg.locator("[data-aud-modele]").inner_text()
        ok("Modele_entete.docx" in mod and all(f"{{{{{b}}}}}" in mod for b in ("TITRE", "REFERENCE", "CLASSIFICATION", "PRESTATAIRE")), "modèle du groupe lu d'office, balises listées")
        ok(pg.locator("[data-aud-famille]").count() == 10, "tableau : 10 familles de preuves")
        entetes = pg.locator("[data-aud-familles] thead th").all_inner_texts()
        ok("Groupe" in entetes and "LYON" in entetes and "NANTES" in entetes, f"colonnes groupe et sites ({entetes[4:]})")
        cel = pg.locator("[data-aud-cel='cartographie|LYON']").inner_text()
        ok("élément(s)" in cel and not cel.startswith("0 "), f"cellule cartographie × LYON : éléments publiés ({cel.splitlines()[0]})")
        ok(pg.locator("[data-aud-cel='cartographie|groupe']").count() == 0, "famille sans objet de groupe : pas de cellule groupe")
        ok(pg.locator("[data-aud=ref]").input_value() == "AUD-2026-NIS2" and pg.locator("[data-aud=classification]").input_value() == "Diffusion restreinte", "référence et classification par défaut")
        pg.screenshot(path=str(SORTIE / "audit_page.png"), full_page=True)

        print("Aide en fenêtre")
        ok(pg.locator("[data-act=audAide]").count() == 1, "bouton « ❓ Aide » en tête de page")
        pg.click("[data-act=audAide]"); pg.wait_for_selector("#aud-aide [role=dialog]")
        aide = pg.locator("#aud-aide").inner_text()
        ok(pg.locator("#aud-aide ol > li").count() == 4 and "Pourquoi publier depuis les modules" in aide, "fenêtre : quatre étapes et rôle des publications")
        familles_aide = pg.locator("#aud-aide table").first.locator("tbody tr")
        ok(familles_aide.count() == 10 and "WerbMap" in familles_aide.nth(1).inner_text() and "WerbEBIOS" in familles_aide.nth(2).inner_text(), "fenêtre : modules qui publient chaque famille")
        ok(all(m in aide for m in ("WerbNIS2", "WerbEBIOS", "WerbGouvernance", "WerbExploitation", "WerbMap")) and "Envoyer au portail" in aide, "fenêtre : exports envoyés par les modules du lot 1")
        pg.screenshot(path=str(SORTIE / "audit_aide.png"))
        pg.keyboard.press("Escape"); pg.wait_for_timeout(150)
        ok(pg.locator("#aud-aide").count() == 0, "Échap ferme la fenêtre")
        pg.click("[data-act=audAide]"); pg.click("#aud-aide [data-act=audAideGuide]"); pg.wait_for_timeout(300)
        ok(pg.locator("#aud-aide").count() == 0 and "Préparer un audit" in pg.locator("#main h1").first.inner_text() and "Détail des bases et pièces complémentaires" in pg.locator("#main").inner_text(), "bouton « Guide complet » : guide affiché")
        pg.click("#sidebar [data-wnav=audit]"); pg.wait_for_selector("[data-aud-familles]")

        print("Profil ANSSI")
        pg.select_option("[data-aud=profil]", "anssi"); pg.wait_for_timeout(200)
        ok(pg.locator("[data-aud=ref]").input_value() == "AUD-2026-ANSSI-HYGIENE", "référence suivie du profil")
        ok(pg.locator("[data-aud=entite]").count() == 0, "pas de choix d'entité NIS2 en profil ANSSI")
        pg.select_option("[data-aud=profil]", "nis2"); pg.wait_for_timeout(200)
        pg.fill("[data-aud=destinataire]", "Cabinet Audit Fictif"); pg.dispatch_event("[data-aud=destinataire]", "change"); pg.wait_for_timeout(150)

        print("Pièces complémentaires")
        lignes_pj = pg.locator("[data-aud-pj-famille]")
        ok(lignes_pj.count() == len(pg.locator("[data-aud-fam]:checked").all()), f"une ligne par famille retenue ({lignes_pj.count()})")
        ok(pg.locator("#audAnnexes").is_checked(), "détail automatique des bases proposé d'office")
        ann = pg.locator("[data-aud-pj-famille=cartographie] [data-aud-annexe]").evaluate_all("l => l.map(e => e.dataset.audAnnexe)")
        ok(any("werbmap" in x for x in ann) and any("werbcartosi" in x for x in ann) and not any("werbexploitation" in x for x in ann),
           f"cartographie : bases WerbMap et WerbCartoSI jointes, WerbExploitation rangée dans sa famille ({len(ann)} base(s))")
        toutes = pg.locator("[data-aud-annexe]").evaluate_all("l => l.map(e => e.dataset.audAnnexe)")
        ok(len(toutes) == len(set(toutes)), f"chaque base jointe une seule fois ({len(toutes)})")
        pg.evaluate("() => document.querySelector('details.aud-modules').open = true")
        lien = pg.locator("[data-aud-mod-famille=cartographie] [data-aud-base]")
        ok(lien.count() >= 1 and "#werbsmsi=" in (lien.first.get_attribute("href") or ""), "bases des modules de la famille : lien qui ouvre le module sur la base")
        PJ = b"%PDF-1.4\n% piece jointe de test\n%%EOF\n"
        champ = "[data-aud-pieces=cartographie]"
        pg.set_input_files(champ, files=[{"name": "Rapport carto.pdf", "mimeType": "application/pdf", "buffer": PJ},
                                         {"name": "outil.exe", "mimeType": "application/octet-stream", "buffer": b"MZ"}])
        pg.wait_for_timeout(200)
        ok(pg.locator("[data-aud-piece='PJ_Rapport-carto.pdf']").count() == 1, "pièce ajoutée, nom normalisé (PJ_Rapport-carto.pdf)")
        ok("outil.exe : type de fichier non admis" in pg.locator("[data-aud-produire]").inner_text(), "exécutable refusé avec un message")
        pg.set_input_files(champ, files=[{"name": "Rapport carto.pdf", "mimeType": "application/pdf", "buffer": PJ + b" "}, {"name": "brouillon.txt", "mimeType": "text/plain", "buffer": b"x"}])
        pg.wait_for_timeout(200)
        ok(pg.locator("[data-aud-piece='PJ_Rapport-carto-2.pdf']").count() == 1, "même nom : pièce suffixée -2, rien d'écrasé")
        pg.click("[data-aud-piece='PJ_brouillon.txt'] [data-act=audRetirerPiece]"); pg.wait_for_timeout(150)
        ok(pg.locator("[data-aud-piece='PJ_brouillon.txt']").count() == 0 and pg.locator("[data-aud-pj-famille=cartographie] [data-aud-piece]").count() == 2, "pièce retirée avant production")
        ok("📎 PJ_Rapport-carto.pdf" in pg.locator(".aud-arbo").inner_text(), "arborescence prévue : pièces dans le dossier de la famille")

        print("Format")
        ok(pg.locator("input[name=audFormat][value=zip]").is_checked(), "archive chiffrée proposée d'office")
        mdp0 = pg.locator("[data-aud-mdp-val]").inner_text()
        ok(re.fullmatch(r"[•-]{29}", mdp0) is not None, "mot de passe tiré au hasard, masqué (5 × 5 caractères)")
        pg.check("input[name=audFormat][value=dossier]"); pg.wait_for_timeout(150)
        ok(pg.locator("[data-aud-mdp]").count() == 0, "dossier en clair : pas de mot de passe")

        print("Autorisation puis écriture (dossier en clair)")
        pg.evaluate(CIBLE, "CIBLE")
        pg.click("[data-act=audDemander]")
        ok(pg.locator("[data-aud-autorisation]").count() == 1 and "Aucun fichier existant n'est remplacé" in pg.locator("[data-aud-autorisation]").inner_text(), "message d'autorisation d'écriture avant le choix du dossier")
        pg.click("[data-act=audEcrire]")
        pg.wait_for_selector("[data-aud-resultat]", timeout=30000)
        arbre = pg.evaluate(LIRE, "CIBLE")
        dossiers = sorted(k for k in arbre if k.endswith("/"))
        racine = "2026-12-13_NIS2_AUD-2026-NIS2/"
        ok(dossiers and dossiers[0] == racine, f"dossier de l'audit créé ({dossiers[:1]})")
        ok(all(k.count("/") <= 2 for k in arbre if not k.endswith("/")) and all(k.count("/") <= 2 for k in dossiers), "deux niveaux de dossiers au plus")
        pdfs = {k[len(racine):]: base64.b64decode(v) for k, v in arbre.items() if k.endswith(".pdf")}
        ok("00_Synthese/00_Synthese_et_correspondance.pdf" in pdfs and "00_Synthese/00_Bordereau.pdf" in pdfs, "synthèse et bordereau dans 00_Synthese")
        ok("01_Gouvernance/01_Gouvernance.pdf" in pdfs and "02_Cartographie/02_Cartographie.pdf" in pdfs, f"un PDF par famille ({len(pdfs)} PDF)")
        ok(all(v.startswith(b"%PDF-1.4") and v.rstrip().endswith(b"%%EOF") for v in pdfs.values()), "PDF valides (en-tête et fin)")
        for k in ("00_Synthese/00_Synthese_et_correspondance.pdf", "02_Cartographie/02_Cartographie.pdf", "00_Synthese/00_Bordereau.pdf"):
            if k in pdfs:
                (SORTIE / ("audit_" + k.split("/")[1])).write_bytes(pdfs[k])
        syn = pdfs.get("00_Synthese/00_Synthese_et_correspondance.pdf", b""); ts = pdf_texte(syn)
        ok(b"/DCTDecode" in syn, "logo du modèle repris (image JPEG)")
        ok("AUD-2026-NIS2-00" in ts and "Diffusion restreinte" in ts and "Cabinet Audit Fictif" in ts, "balises du modèle remplies (référence, classification, destinataire)")
        ok(re.search(r"Page.{0,6}1.{0,6}sur", ts) is not None, "numéro de page « Page 1 sur n »")
        ok("Correspondance exigences" in ts and "Preuve jointe" in ts and "2.A" in ts, "synthèse : correspondance exigences → preuves (rubriques NIS2)")
        car = pdf_texte(pdfs.get("02_Cartographie/02_Cartographie.pdf", b""))
        ok("Site LYON" in car and "Cartographie et inventaires" in car, "PDF de famille : sections par site")
        bor = pdf_texte(pdfs.get("00_Synthese/00_Bordereau.pdf", b""))
        ok(hashlib.sha256(syn).hexdigest() in bor.replace(" ", ""), "bordereau : empreinte SHA-256 de la synthèse")
        pj1 = base64.b64decode(arbre.get(racine + "02_Cartographie/PJ_Rapport-carto.pdf", ""))
        ok(pj1 == PJ and racine + "02_Cartographie/PJ_Rapport-carto-2.pdf" in arbre and racine + "02_Cartographie/PJ_brouillon.txt" not in arbre, "pièces copiées octet pour octet dans le dossier de la famille")
        ok(hashlib.sha256(PJ).hexdigest() in bor.replace(" ", "") and "Pièce jointe : Rapport carto.pdf" in bor, "bordereau : pièce jointe, origine et empreinte")
        ok("2 pièce(s) jointe(s)" in ts, "synthèse : pièces jointes annoncées dans le contenu du dossier")
        import io, zipfile
        xl = {k[len(racine):]: base64.b64decode(v) for k, v in arbre.items() if k.startswith(racine) and "/PJ_Base_" in k}
        ok(any(k.startswith("02_Cartographie/PJ_Base_WerbMap_LYON") for k in xl) and any(k.startswith("04_Conformite/PJ_Base_NIS2_LYON") for k in xl) and any(k.startswith("06_Exploitation/PJ_Base_Exploitation_LYON") for k in xl),
           f"détail des bases écrit dans les familles ({len(xl)} classeur(s))")
        def feuilles(octets):
            z = zipfile.ZipFile(io.BytesIO(octets)); w = z.read("xl/workbook.xml").decode()
            return re.findall(r'<sheet name="([^"]+)"', w), " ".join(z.read(n).decode("utf-8", "replace") for n in z.namelist() if n.startswith("xl/"))
        nf, tx = feuilles(next(v for k, v in xl.items() if "PJ_Base_NIS2_LYON" in k))
        ok(nf[0] == "Informations" and any("valuations" in n for n in nf) and "Identifiant" in tx, f"classeur NIS2 : Informations puis une feuille par tableau, évaluations par identifiant ({nf[:6]})")
        nm, tm = feuilles(next(v for k, v in xl.items() if "PJ_Base_WerbMap_LYON" in k))
        ok(not any("ompte" in n for n in nm) and not any("ournal" in n for n in nm) and any("achines" in n for n in nm), f"classeur WerbMap : inventaire repris, ni comptes ni journal ({nm[:8]})")
        ok("Détail de la base" in bor, "bordereau : détail des bases avec son origine")
        ok("détail de" in ts and "base(s) (Excel)" in ts, "synthèse : détail des bases annoncé dans le contenu du dossier")
        pdfs = {k: v for k, v in pdfs.items() if "/PJ_" not in k}
        ok(all(re.match(r"\d\d_[A-Za-z]+/\d\d_[A-Za-z_]+\.pdf$", k) for k in pdfs), "noms de fichiers numérotés")
        pg.screenshot(path=str(SORTIE / "audit_resultat.png"), full_page=True)

        print("Seconde production : rien de remplacé")
        pg.click("[data-act=audDemander]"); pg.click("[data-act=audEcrire]"); pg.wait_for_selector("[data-aud-resultat]:has-text('NIS2_2')", timeout=30000)
        arbre2 = pg.evaluate(LIRE, "CIBLE")
        ok("2026-12-13_NIS2_AUD-2026-NIS2_2/" in arbre2 and all(arbre2[k] == arbre[k] for k in arbre if not k.endswith("/")), "dossier suffixé _2, premier dossier intact")

        print("Export envoyé par un module (socle 1.19.0)")
        def export_module(famille, motif, attendu):
            pg.evaluate("() => document.querySelector('details.aud-modules').open = true")
            lien = pg.locator(f"[data-aud-mod-famille={famille}] [data-aud-base*='{motif}']").first
            href = lien.get_attribute("href") or ""
            ok("export=audit" in href and "jeton=" in href and f"famille={famille}" in href, f"{motif} : lien d'export avec jeton et famille")
            avant = pg.locator(f"[data-aud-pj-famille={famille}] [data-aud-piece]").count()
            with ctx.expect_page() as np:
                lien.click()
            ex = np.value
            ex.on("pageerror", lambda e: erreurs.append(f"{motif} : {e}"))
            ex.wait_for_load_state()
            for _ in range(40):                                   # base ouverte d'elle-même, sinon bouton « Ouvrir cette base »
                if ex.locator("[data-act=ouvrirLien]").count():
                    try:
                        ex.click("[data-act=ouvrirLien]", timeout=1500)
                    except Exception:
                        pass
                if ex.locator("#tb-base").count() and ex.locator("#tb-base").inner_text().strip():
                    break
                ex.wait_for_timeout(400)
            ok(ex.locator("#werb-audit").count() == 1, f"{motif} : encadré « Dossier d'audit » affiché")
            libelles = ex.locator("#werb-audit label").all_inner_texts()
            ex.click("[data-werb-audit-envoyer]")
            ex.wait_for_selector("[data-werb-audit-etat]:has-text('reçu'), [data-werb-audit-etat]:has-text('impossible')", timeout=60000)
            etat = ex.locator("[data-werb-audit-etat]").inner_text()
            ok("reçu(s) par le portail" in etat, f"{motif} : envoi confirmé par le portail ({etat[:110]})")
            ex.screenshot(path=str(SORTIE / f"audit_module_{motif}.png"))
            ex.close(); pg.bring_to_front(); pg.wait_for_timeout(400)
            noms = pg.locator(f"[data-aud-pj-famille={famille}] [data-aud-piece]").evaluate_all("l => l.map(e => e.dataset.audPiece)")
            ok(len(noms) > avant and all(n.startswith("PJ_") for n in noms) and any(attendu in n for n in noms), f"{motif} : pièces reçues dans la famille {famille} ({noms[avant:]})")
            return libelles
        lib = export_module("conformite", "werbnis2", "NIS2")
        ok(any("Grille d'audit NIS2" in x for x in lib), "WerbNIS2 : exports proposés (grille, base)")
        lib = export_module("continuite", "werbexploitation", "Fiches")
        ok(any("Fiches réflexes" in x for x in lib), "WerbExploitation : exports proposés (registres, fiches PDF)")

        print("Archive chiffrée")
        pg.check("input[name=audFormat][value=zip]"); pg.wait_for_timeout(150)
        pg.click("[data-act=audMdpPerso]"); pg.fill("#audMdpSaisie", "court"); pg.click("[data-act=audMdpValider]"); pg.wait_for_timeout(150)
        ok(pg.locator("[data-act=audDemander]").is_disabled(), "mot de passe trop court : production impossible")
        pg.click("[data-act=audMdpTirage]"); pg.click("[data-act=audMdpVoir]"); pg.wait_for_timeout(100)
        MDP = pg.locator("[data-aud-mdp-val]").inner_text().strip()
        ok(re.fullmatch(r"([A-HJ-NP-Za-km-z2-9]{5}-){4}[A-HJ-NP-Za-km-z2-9]{5}", MDP) is not None, f"nouveau tirage affiché ({len(MDP)} caractères, alphabet sans ambiguïté)")
        pg.evaluate(CIBLE, "CIBLE_ZIP")
        pg.click("[data-act=audDemander]")
        ok(".zip" in pg.locator("[data-aud-autorisation]").inner_text(), "autorisation : une seule archive chiffrée annoncée")
        pg.click("[data-act=audEcrire]"); pg.wait_for_selector("[data-aud-archive]", timeout=60000)
        arbz = pg.evaluate(LIRE, "CIBLE_ZIP")
        ok(list(arbz) == ["2026-12-13_NIS2_AUD-2026-NIS2.zip"], f"une seule archive, aucun fichier en clair ({list(arbz)[:3]})")
        brut = base64.b64decode(arbz.get("2026-12-13_NIS2_AUD-2026-NIS2.zip", ""))
        ok(hashlib.sha256(brut).hexdigest() == pg.locator("[data-aud-archive-sha]").inner_text().strip(), "empreinte de l'archive affichée (fiche de transmission)")
        import io, pyzipper
        za = pyzipper.AESZipFile(io.BytesIO(brut)); infos = za.infolist()
        ok(all(i.flag_bits & 1 for i in infos) and len(infos) == len(pg.locator("[data-aud-resultat] tbody tr").all()), f"tous les fichiers chiffrés ({len(infos)})")
        za.setpassword(MDP.encode())
        ok(za.testzip() is None, "archive déchiffrée avec le mot de passe (AES-256, authentification, CRC)")
        noms = za.namelist()
        ok("2026-12-13_NIS2_AUD-2026-NIS2/00_Synthese/00_Bordereau.pdf" in noms and all(n.count("/") <= 3 for n in noms), "même arborescence que le dossier : deux niveaux sous le dossier de l'audit")
        ok(za.read("2026-12-13_NIS2_AUD-2026-NIS2/00_Synthese/00_Synthese_et_correspondance.pdf").startswith(b"%PDF"), "PDF lisible après déchiffrement")
        zb = pyzipper.AESZipFile(io.BytesIO(brut)); zb.setpassword(b"mauvais-mot-de-passe")
        try:
            zb.read(noms[0]); refuse = False
        except Exception:
            refuse = True
        ok(refuse, "mauvais mot de passe : contenu refusé")
        pg.evaluate("() => { window.__copie = ''; navigator.clipboard.writeText = async t => { window.__copie = t; }; }")
        pg.click("[data-act=audFicheCopier]"); pg.wait_for_timeout(200)
        fiche = pg.evaluate("window.__copie")
        ok(hashlib.sha256(brut).hexdigest() in fiche and MDP not in fiche and "7-Zip" in fiche, "fiche de transmission : archive et empreinte, jamais le mot de passe")
        pg.screenshot(path=str(SORTIE / "audit_archive.png"), full_page=True)

        print("Espace refusé comme cible")
        pg.evaluate(CIBLE, "SMSI")
        pg.click("[data-act=audDemander]"); pg.click("[data-act=audEcrire]"); pg.wait_for_timeout(1500)
        ok("espace WerbSMSI" in pg.locator("[data-aud-produire]").inner_text(), "dossier de l'espace refusé")

        print("Sans modèle : aperçu")
        pg.click("[data-act=audSansModele]"); pg.wait_for_timeout(150)
        ok("sans modèle" in pg.locator("[data-aud-modele]").inner_text(), "choix « Sans modèle »")
        with pg.expect_download() as dl:
            pg.click("[data-act=audApercu]")
        chemin = SORTIE / "audit_apercu.pdf"; dl.value.save_as(str(chemin))
        ap_t = pdf_texte(chemin.read_bytes())
        ok("AUD-2026-NIS2-00" in ap_t and "Diffusion restreinte" in ap_t and b"/DCTDecode" not in chemin.read_bytes(), "aperçu sans modèle : en-tête simple, mention de diffusion")

        apres = pg.evaluate(G.EMPREINTES)
        modifies = sorted(k for k in set(avant) | set(apres) if avant.get(k) != apres.get(k))
        # Seules les bases ouvertes par les modules (verrou posé à l'ouverture, charte §5.7) peuvent changer ; le portail n'écrit rien
        ok(all(k.endswith((".werbnis2.json", ".werbexploitation.json")) for k in modifies) and len(modifies) <= 2,
           f"espace inchangé par le portail (seules les bases ouvertes par les modules, pour leur verrou : {modifies})")
        ok(not erreurs, f"aucune erreur JavaScript ({erreurs[:3]})")
        nav.close()
    srv.shutdown()
    print(f"\n{'ÉCHEC' if echecs else 'OK'} : {len(echecs)} échec(s)")
    return 1 if echecs else 0


if __name__ == "__main__":
    sys.exit(main())
