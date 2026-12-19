# -*- coding: utf-8 -*-
# WerbSMSI – Développé par @WerbHat
"""Page « Modèles de documents » du portail (1.13.0, MOD) dans Microsoft Edge (Playwright pour Python).

    python portail/tests/test_modeles.py [--visible]

Contrôles : inventaire Modeles_docs/modeles.json intégré au portail (une ligne par modèle, groupés Word, Visio, Excel, JSON ; rôle,
modules, balises, emplacement dans l'espace) ; menu Outils › Modèles de documents ; sans espace : « espace non ouvert » ; espace de
démonstration ouvert : modèles présents dans modeles/ et modeles/schemas/ ; modèle retiré de l'espace : absent signalé ; fichier
hors inventaire listé (le logo ne l'est pas) ; l'espace n'est pas modifié par la seule consultation ; 🛠 Préparer (1.33.0) : modèle de départ Visio,
vérification, dépôt d'un modèle absent ; fichier illisible refusé ; en-tête Word généré (logo, couleur, devise), aperçu PDF, dépôt avec archive de la version en place ;
aucune erreur JavaScript.
"""
import argparse
import base64
import functools
import http.server
import json
import sys
import tempfile
import threading
from pathlib import Path

from playwright.sync_api import sync_playwright

RACINE = Path(__file__).resolve().parents[2]
DEMO = RACINE / "demo" / "SMSI_GROUPE_DEMO"
INVENTAIRE = json.loads((RACINE / "Modeles_docs" / "modeles.json").read_text(encoding="utf-8"))["modeles"]

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

SIMULATION = """window.showDirectoryPicker = async () => (await navigator.storage.getDirectory()).getDirectoryHandle("SMSI", { create: true });"""
ECRIRE = """async ([chemin, b64]) => {
  let d = await navigator.storage.getDirectory();
  const parts = chemin.split("/"); const nom = parts.pop();
  for (const p of parts) d = await d.getDirectoryHandle(p, { create: true });
  const w = await (await d.getFileHandle(nom, { create: true })).createWritable(); await w.write(Uint8Array.from(atob(b64), c => c.charCodeAt(0))); await w.close();
}"""
SUPPRIMER = """async chemin => { let d = await navigator.storage.getDirectory(); const parts = chemin.split("/"); const nom = parts.pop();
  for (const p of parts) d = await d.getDirectoryHandle(p); await d.removeEntry(nom); }"""
LISTER = """async () => { const r = []; async function p(d, c) { for await (const [n, h] of d.entries()) { if (h.kind === "directory") await p(h, c + n + "/"); else r.push(c + n); } }
  await p(await (await navigator.storage.getDirectory()).getDirectoryHandle("SMSI"), ""); return r.sort(); }"""


class Silencieux(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a):
        pass


def connecter(pg, login="admin.demo", mdp="Demo-Admin-2026"):
    """Connexion à l'espace (portail 1.22.0) : compte de démonstration, ou premier compte d'un espace neuf."""
    pg.wait_for_selector("[data-connexion], [data-creation-admin], #tb-user [data-act=monCompte]", timeout=15000)
    pg.wait_for_timeout(1500)                                     # laisse l'espace se lire (session de démonstration ouverte à la fin)
    if pg.locator("#tb-user [data-act=monCompte]").count() and not pg.locator("[data-connexion], [data-creation-admin]").count():   # espace de démonstration : session ouverte d'office (admin.demo)
        if login == "admin.demo":
            return
        pg.click("#tb-user [data-act=monCompte]"); pg.click("[data-act=deconnecter]")
        pg.wait_for_selector("[data-connexion]", timeout=15000)
    if pg.locator("[data-creation-admin]").count():
        for k, v in (("#caLogin", "admin.test"), ("#caNom", "Admin TEST"), ("#caMdp", "Admin-Test-2026!"), ("#caMdp2", "Admin-Test-2026!")):
            pg.fill(k, v)
        pg.click("[data-act=caValider]")
    else:
        pg.fill("#cxLogin", login); pg.fill("#cxMdp", mdp); pg.click("[data-act=cxValider]")
    pg.wait_for_selector("#tb-user [data-act=monCompte]", timeout=30000)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--visible", action="store_true")
    a = ap.parse_args()
    echecs, erreurs = [], []

    def ok(cond, msg):
        print(("  OK    " if cond else "  ÉCHEC ") + msg)
        if not cond:
            echecs.append(msg)

    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Silencieux, directory=str(RACINE)))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    with tempfile.TemporaryDirectory() as profil, sync_playwright() as pw:
        ctx = pw.chromium.launch_persistent_context(profil, channel="msedge", headless=not a.visible)
        ctx.add_init_script(SIMULATION)
        pg = ctx.new_page()
        pg.on("pageerror", lambda e: erreurs.append(str(e)))
        pg.on("dialog", lambda d: d.accept())
        pg.goto(f"http://127.0.0.1:{srv.server_address[1]}/portail/WerbSMSI.html")
        pg.evaluate("() => { const b = document.querySelector(\"[data-act=debutComplet]\"); if (b) b.click(); }")   # accès complet (l'accueil épuré est testé dans test_debut.py)
        pg.wait_for_selector("h1:has-text('WerbSMSI')"); pg.wait_for_timeout(200)
        pg.locator("#ident-fen [data-act=identFermer]").click() if pg.locator("#ident-fen").count() else None; pg.wait_for_timeout(150)   # identification (portail 1.16.0) : « Plus tard »
        if pg.locator("#demo-fen").count():
            pg.click("#demo-fen [data-act=demoFermer]")
        main_ = lambda: pg.inner_text("#main")

        print("Sans espace")
        ok(pg.locator("#sidebar [data-wnav=modeles]").count() == 1, "menu Outils › Modèles de documents")
        pg.click("#sidebar [data-wnav=modeles]"); pg.wait_for_timeout(200)
        lignes = pg.locator("tr[data-modele]")
        ok(lignes.count() == len(INVENTAIRE) and sorted(pg.locator("[data-modeles-type]").evaluate_all("l => l.map(x => x.dataset.modelesType)")) == ["Excel", "JSON", "Visio", "Word"],
           f"inventaire intégré : {len(INVENTAIRE)} modèles, groupés Word, Visio, Excel, JSON")
        ok("Fichiers de données (JSON)" in pg.inner_text('[data-modeles-type="JSON"]') and "Sources publiques du groupe" in pg.inner_text('[data-modeles-type="JSON"]'),
           "fichier JSON des sources publiques présenté (pas à déposer dans l'espace)")
        w = pg.inner_text("tr[data-modele='Word/Modele_entete.docx']")
        ok("WerbGouvernance" in w and "modeles/Modele_entete.docx" in w and "{{REFERENCE}}" in w and "espace non ouvert" in w, "ligne du modèle Word : rôle, modules, balises, emplacement ; espace non ouvert")
        ok("pas à déposer" in pg.inner_text("tr[data-modele='Excel/Modele_Etat_Lieux_Tests_Reseau.xlsx']"), "modèle sans emplacement : pas à déposer")

        print("Espace de démonstration ouvert")
        for f in DEMO.rglob("*"):
            if f.is_file():
                pg.evaluate(ECRIRE, [f"SMSI/{f.relative_to(DEMO).as_posix()}", base64.b64encode(f.read_bytes()).decode()])
        pg.evaluate(ECRIRE, ["SMSI/modeles/Modele_maison.dotx", base64.b64encode(b"fictif").decode()])
        avant = pg.evaluate(LISTER)
        pg.click("#sidebar [data-wnav=accueil]"); pg.wait_for_timeout(200)
        pg.click("[data-act=espace] >> nth=0"); connecter(pg)
        pg.wait_for_timeout(1500)
        pg.click("#sidebar [data-wnav=modeles]"); pg.wait_for_timeout(300)
        presents = pg.locator("tr[data-modele] .badge:has-text('présent')").count()
        attendus = sum(1 for m in INVENTAIRE if m["espace"])
        ok(presents == attendus and "Tous les modèles à déposer sont présents" in main_(), f"modèles présents dans modeles/ et modeles/schemas/ ({presents} / {attendus})")
        ok("modeles/Modele_maison.dotx" in main_() and "Logo_entreprise_fictif" not in main_(), "fichier hors inventaire listé ; logo ignoré")
        pg.evaluate(SUPPRIMER, "SMSI/modeles/schemas/Modele_zones_conduits_A3.vstx")
        pg.evaluate("document.querySelector('[data-act=actualiser]') && document.querySelector('[data-act=actualiser]').click()")
        pg.wait_for_timeout(1200)
        pg.click("#sidebar [data-wnav=modeles]"); pg.wait_for_timeout(300)
        ok("absent" in pg.inner_text("tr[data-modele='Visio/Modele_zones_conduits_A3.vstx']") and "1 modèle(s) à déposer" in main_(), "modèle retiré de l'espace : absent signalé")
        apres = pg.evaluate(LISTER)
        ok(set(apres) == set(avant) - {"modeles/schemas/Modele_zones_conduits_A3.vstx"}, "l'espace n'est pas modifié par la page")

        print("Préparer un modèle Visio absent : départ, vérification, dépôt")
        import io, re, zipfile, zlib, struct
        LIRE_B64 = """async chemin => { let d = await navigator.storage.getDirectory(); const parts = chemin.split("/"); const nom = parts.pop();
          for (const p of parts) d = await d.getDirectoryHandle(p); const u = new Uint8Array(await (await (await d.getFileHandle(nom)).getFile()).arrayBuffer());
          let s = ""; for (let i = 0; i < u.length; i += 0x8000) s += String.fromCharCode.apply(null, u.subarray(i, i + 0x8000)); return btoa(s); }"""
        pg.click("tr[data-modele='Visio/Modele_zones_conduits_A3.vstx'] [data-act=mpOuvrir]"); pg.wait_for_selector("[data-mp]")
        with pg.expect_download() as dl:
            pg.click("[data-mp] [data-act=mpDepart]")
        dep = Path(dl.value.path()).read_bytes()
        ok(dep == (RACINE / "Modeles_docs" / "Visio" / "Modele_zones_conduits_A3.vstx").read_bytes(), "modèle de départ Visio téléchargé (référence de WerbSMSI)")
        pg.set_input_files("#mpFichier", files=[{"name": "Modele_zones_conduits_A3.vstx", "mimeType": "application/octet-stream", "buffer": dep}]); pg.wait_for_selector("[data-mp-rapport]")
        rap = pg.inner_text("[data-mp-rapport]")
        ok("lisible" in rap and "Toutes les balises attendues" in rap, "vérification : fichier lisible, toutes les balises du cartouche")
        pg.click("[data-mp] [data-act=mpDemander]"); pg.click("[data-mp-confirmer] [data-act=mpDeposer]"); pg.wait_for_selector("[data-mp-msg]:has-text('déposé')")
        ok(base64.b64decode(pg.evaluate(LIRE_B64, "SMSI/modeles/schemas/Modele_zones_conduits_A3.vstx")) == dep and "présent" in pg.inner_text("tr[data-modele='Visio/Modele_zones_conduits_A3.vstx']"),
           "déposé dans modeles/schemas/, ligne « présent »")

        print("Fichier illisible")
        pg.set_input_files("#mpFichier", files=[{"name": "faux.vstx", "mimeType": "application/octet-stream", "buffer": b"pas une archive"}]); pg.wait_for_timeout(300)
        ok("illisible" in pg.inner_text("[data-mp-rapport]") and pg.locator("[data-mp] [data-act=mpDemander]").is_disabled(), "fichier illisible : erreur, dépôt impossible")

        print("Générer l'en-tête Word, aperçu, dépôt avec archive")
        ancien = base64.b64decode(pg.evaluate(LIRE_B64, "SMSI/modeles/Modele_entete.docx"))
        pg.click("tr[data-modele='Word/Modele_entete.docx'] [data-act=mpOuvrir]"); pg.wait_for_selector("[data-mp-gen]")
        def png(w, h, rgb):
            brut = b"".join(bytes([0]) + bytes(rgb) * w for _ in range(h))
            ch = lambda typ, d: struct.pack(">I", len(d)) + typ + d + struct.pack(">I", zlib.crc32(typ + d) & 0xffffffff)
            return bytes([0x89]) + b"PNG" + bytes([13, 10, 26, 10]) + ch(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + ch(b"IDAT", zlib.compress(brut)) + ch(b"IEND", b"")
        pg.set_input_files("#mpLogo", files=[{"name": "logo.png", "mimeType": "image/png", "buffer": png(60, 20, (200, 30, 30))}]); pg.wait_for_timeout(200)
        pg.evaluate("() => { const c = document.querySelector('#mpCouleur'); c.value = '#0a7a4b'; c.dispatchEvent(new Event('change', { bubbles: true })); }")
        pg.fill("#mpDevise", "Sécurité d'abord (fictif)"); pg.dispatch_event("#mpDevise", "change")
        pg.click("[data-act=mpGenerer]"); pg.wait_for_selector("[data-mp-rapport]:has-text('généré')", timeout=15000)
        rap = pg.inner_text("[data-mp-rapport]")
        ok("Document Word lisible" in rap and "En-tête présent" in rap and "Logo" in rap and "Numéros de page" in rap and "{{CLASSIFICATION}}" in rap, "en-tête généré vérifié : en-tête, pied, logo, numéros de page, balises")
        with pg.expect_download() as dl:
            pg.click("[data-mp] [data-act=mpApercu]")
        ok(Path(dl.value.path()).read_bytes().startswith(b"%PDF"), "aperçu PDF de l'en-tête téléchargé")
        pg.click("[data-mp] [data-act=mpDemander]")
        ok("archivée" in pg.inner_text("[data-mp-confirmer]"), "confirmation : la version en place sera archivée")
        pg.click("[data-mp-confirmer] [data-act=mpDeposer]"); pg.wait_for_selector("[data-mp-msg]:has-text('archivée')")
        liste = pg.evaluate(LISTER)
        arch = [f for f in liste if f.startswith("modeles/_archives/Modele_entete_") and f.endswith(".docx")]
        ok(len(arch) == 1 and base64.b64decode(pg.evaluate(LIRE_B64, "SMSI/" + arch[0])) == ancien, f"ancienne version archivée à l'identique ({arch[:1]})")
        neuf = zipfile.ZipFile(io.BytesIO(base64.b64decode(pg.evaluate(LIRE_B64, "SMSI/modeles/Modele_entete.docx"))))
        hd = neuf.read("word/header1.xml").decode("utf-8")
        ok('w:val="0A7A4B"' in hd and "Sécurité d'abord (fictif)" in hd and "{{TITRE}}" in hd and neuf.read("word/media/image1.png")[1:4] == b"PNG",
           "nouveau modèle : couleur, devise, balises conservées, logo remplacé")
        ok(not ({f for f in liste} - set(apres) - {"modeles/schemas/Modele_zones_conduits_A3.vstx", arch[0] if arch else ""}), "seuls le modèle déposé et l'archive ont été écrits")
        ctx.close()
    srv.shutdown()
    ok(not erreurs, "aucune erreur JavaScript" + (f" : {erreurs}" if erreurs else ""))
    print(f"\n{'ÉCHEC' if echecs else 'Succès'} : {len(echecs)} contrôle(s) en échec.")
    return 1 if echecs else 0


if __name__ == "__main__":
    sys.exit(main())
