# -*- coding: utf-8 -*-
# WerbSMSI – Développé par @WerbHat
"""Nettoyage de l'espace (portail 1.34.0, ⚙️ Administration, charte §5.6) dans Microsoft Edge (Playwright pour Python).

    python portail/tests/test_nettoyage.py [--visible]

Espace de démonstration copié dans le système de fichiers privé du navigateur (OPFS). On y fabrique trois défauts : la base WerbNIS2
de LYON supprimée (publication sans base), un élément de NANTES publié par une base disparue (champ « base », socle 1.21.0) à côté
d'un élément de la base présente, un objet qui ne figure pas dans la charte. Contrôles : simulation sans aucune écriture ; trois
lignes, une décochée puis recochée ; application : sauvegarde de chaque fichier d'origine dans _sauvegardes/nettoyage/<horodatage>/,
publication supprimée, élément et objet retirés, élément de la base présente gardé, rapport ; nouvelle simulation vide ; les bases
et les autres fichiers ne sont pas touchés ; aucune erreur JavaScript.
"""
import argparse
import functools
import http.server
import json
import sys
import threading
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from test_grc import RACINE, DEMO, SORTIE, SIMULATION, ECRIRE, EMPREINTES, Silencieux, connecter   # noqa: E402

LIRE = """async (chemin) => { let d = await (await navigator.storage.getDirectory()).getDirectoryHandle("SMSI");
  const parts = chemin.split("/"); const nom = parts.pop();
  try { for (const p of parts) d = await d.getDirectoryHandle(p); return await (await (await d.getFileHandle(nom)).getFile()).text(); } catch (e) { return null; } }"""
LISTER = """async (chemin) => { let d = await (await navigator.storage.getDirectory()).getDirectoryHandle("SMSI"); const res = [];
  try { for (const p of chemin.split("/")) d = await d.getDirectoryHandle(p); } catch (e) { return res; }
  async function parcourir(h, c) { for await (const [n, x] of h.entries()) { if (x.kind === "directory") await parcourir(x, c + n + "/"); else res.push(c + n); } }
  await parcourir(d, ""); return res.sort(); }"""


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

    site_n = json.loads((DEMO / "sites/NANTES/werbsmsi.site.json").read_text(encoding="utf-8"))["data"]
    base_map = "sites/NANTES/" + next(b["fichier"] for b in site_n["bases"] if b["module"] == "werbmap")
    pub_map = json.loads((DEMO / "sites/NANTES/publications/werbmap.json").read_text(encoding="utf-8"))
    si = pub_map["data"]["si"]
    si[0] = dict(si[0], base=base_map)                                                    # élément d'une base présente : gardé
    si.append(dict(si[0], id="SI-ANCIEN", base="sites/NANTES/inventaires/Ancienne_carto.werbmap.json"))   # base disparue
    pub_map["data"]["objetPerime"] = [{"id": "X1", "source": "werbmap"}]                 # objet hors charte

    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Silencieux, directory=str(RACINE)))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    with sync_playwright() as p:
        nav = p.chromium.launch(channel="msedge", headless=not a.visible)
        ctx = nav.new_context(viewport={"width": 1440, "height": 900}, color_scheme="light")
        ctx.add_init_script(SIMULATION)
        pg = ctx.new_page()
        pg.on("pageerror", lambda e: erreurs.append(str(e)))
        pg.on("console", lambda m: m.type == "error" and erreurs.append(m.text))
        pg.on("dialog", lambda d: d.accept())
        pg.goto(f"http://127.0.0.1:{srv.server_address[1]}/portail/WerbSMSI.html")
        pg.evaluate("() => { const b = document.querySelector(\"[data-act=debutComplet]\"); if (b) b.click(); }")
        pg.wait_for_timeout(300)
        for f in ("#ident-fen [data-act=identFermer]", "#demo-fen [data-act=demoFermer]"):
            if pg.locator(f).count():
                pg.click(f); pg.wait_for_timeout(150)

        print("Espace de démonstration et défauts fabriqués")
        for f in sorted(DEMO.rglob("*.json")):
            rel = f.relative_to(DEMO).as_posix()
            texte = json.dumps(pub_map, ensure_ascii=False) if rel == "sites/NANTES/publications/werbmap.json" else f.read_text(encoding="utf-8")
            pg.evaluate(ECRIRE, [f"SMSI/{rel}", texte])
        pg.evaluate("""async () => { let d = await (await navigator.storage.getDirectory()).getDirectoryHandle("SMSI");
          for (const x of ["sites", "LYON", "conformite"]) d = await d.getDirectoryHandle(x);
          for await (const [n] of d.entries()) if (n.endsWith(".werbnis2.json")) await d.removeEntry(n); }""")
        pg.click("[data-act=espace]"); connecter(pg); pg.wait_for_selector("h1:has-text('Groupe Démo Industrie')")
        avant = pg.evaluate(EMPREINTES)

        print("Menu et simulation")
        ok(pg.locator("#sidebar [data-wnav=nettoyage]").count() == 1, "menu Administration : « Nettoyage de l'espace »")
        pg.click("#sidebar [data-wnav=nettoyage]"); pg.wait_for_timeout(250)
        ok("Nettoyage de l'espace" in pg.inner_text("#main h1"), "page affichée")
        pg.click("[data-act=ntSimuler]"); pg.wait_for_selector("[data-nettoyage-simulation]", timeout=15000)
        lignes = pg.locator("[data-nettoyage-simulation] tbody tr")
        cats = lignes.evaluate_all("l => l.map(x => x.dataset.ntCat)")
        txt = " ".join(pg.inner_text("[data-nettoyage-simulation]").split())
        ok(sorted(cats) == ["elements", "hors", "orpheline"], f"trois lignes : publication sans base, éléments d'une base disparue, objet hors charte ({cats})")
        ok("sites/LYON/publications/werbnis2.json" in txt and "syntheseNis2" in txt, "publication sans base : LYON, WerbNIS2, objets cités")
        ok("Ancienne_carto.werbmap.json" in txt and "1 élément(s) de « si »" in txt, "élément d'une base disparue : un seul (la base présente n'est pas citée)")
        ok("site:objetPerime" in txt, "objet hors charte : site:objetPerime")
        ok(pg.evaluate(EMPREINTES) == avant, "simulation : rien d'écrit dans l'espace")
        pg.screenshot(path=str(SORTIE / "nettoyage_simulation.png"), full_page=True)

        print("Sélection")
        k = cats.index("hors")
        pg.locator(f"[data-ntc='{k}']").uncheck()
        ok(pg.evaluate(f"() => document.querySelector(\"[data-ntc='{k}']\").checked") is False, "ligne décochée")
        pg.locator(f"[data-ntc='{k}']").check()

        print("Application")
        pg.click("[data-act=ntAppliquer]"); pg.wait_for_selector("[data-nettoyage-rapport]", timeout=20000)
        sauv = pg.evaluate(LISTER, "_sauvegardes/nettoyage")
        dossiers = sorted({s.split("/")[0] for s in sauv})
        ok(len(dossiers) == 1, f"une sauvegarde datée ({dossiers})")
        ok({s.split("/", 1)[1] for s in sauv} == {"rapport_nettoyage.json", "sites/LYON/publications/werbnis2.json", "sites/NANTES/publications/werbmap.json"},
           f"sauvegarde : deux fichiers d'origine et le rapport ({sauv})")
        orig = pg.evaluate(LIRE, f"_sauvegardes/nettoyage/{dossiers[0]}/sites/NANTES/publications/werbmap.json") if dossiers else None
        ok(orig and "SI-ANCIEN" in orig and "objetPerime" in orig, "fichier sauvegardé tel qu'avant le nettoyage")
        ok(pg.evaluate(LIRE, "sites/LYON/publications/werbnis2.json") is None, "publication sans base supprimée")
        apres = json.loads(pg.evaluate(LIRE, "sites/NANTES/publications/werbmap.json") or "{}")
        ids = [e.get("id") for e in apres.get("data", {}).get("si", [])]
        ok("SI-ANCIEN" not in ids and si[0]["id"] in ids and len(ids) == len(si) - 1, "élément de la base disparue retiré, élément de la base présente gardé")
        ok("objetPerime" not in apres.get("data", {}) and apres.get("meta", {}).get("nettoyeLe"), "objet hors charte retiré, meta.nettoyeLe")
        rap = json.loads(pg.evaluate(LIRE, f"_sauvegardes/nettoyage/{dossiers[0]}/rapport_nettoyage.json") or "{}") if dossiers else {}
        ok(rap.get("format") == "WERBSMSI-NETTOYAGE" and len(rap.get("lignes", [])) == 3 and not rap.get("erreurs"), "rapport : trois lignes, aucune erreur")
        fin = pg.evaluate(EMPREINTES)
        touches = {"sites/LYON/publications/werbnis2.json", "sites/NANTES/publications/werbmap.json"}
        ok({c: v for c, v in fin.items() if not c.startswith("_sauvegardes/") and c not in touches} == {c: v for c, v in avant.items() if c not in touches},
           "bases et autres fichiers de l'espace inchangés")
        pg.screenshot(path=str(SORTIE / "nettoyage_rapport.png"), full_page=True)
        pg.click("[data-act=ntSimuler]"); pg.wait_for_selector("[data-nettoyage-simulation]", timeout=15000)
        ok("rien à nettoyer" in pg.inner_text("[data-nettoyage-simulation]"), "nouvelle simulation : rien à nettoyer")
        with pg.expect_download() as dl:
            pg.click("[data-act=ntRapportCsv]")
        ok("Nettoyage_espace_" in dl.value.suggested_filename and dl.value.suggested_filename.endswith(".csv"), "rapport CSV téléchargé")

        nav.close()

    ok(not erreurs, "aucune erreur JavaScript" + (f" : {erreurs[:3]}" if erreurs else ""))
    print(f"\n{'ÉCHEC' if echecs else 'Succès'} : {len(echecs)} contrôle(s) en échec.")
    return 1 if echecs else 0


if __name__ == "__main__":
    sys.exit(main())
