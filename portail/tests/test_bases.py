# -*- coding: utf-8 -*-
# WerbSMSI – Développé par @WerbHat
"""Page « Créer les bases » du portail (1.33.0, 🏠 Accueil) dans Microsoft Edge (Playwright pour Python).

    python portail/tests/test_bases.py [--visible]

Espace de démonstration (demo/SMSI_GROUPE_DEMO) copié dans le système de fichiers privé du navigateur (OPFS), site NANTES vidé de ses bases.
Contrôles : menu (Créer les bases en tête de l'Accueil, « Créer mon espace » masqué) ; tableau modules × groupe et sites, regroupé par étape
(✅ base existante avec lien, — module non utilisé au niveau, case à cocher) ; fenêtre d'aide de chaque module ; colonne NANTES cochée puis
créée : fichiers dans le bon dossier de rubrique, enveloppe de la charte rattachée au groupe et au site, déclaration dans werbsmsi.site.json ;
plus rien à créer ensuite ; base apparue entre-temps sur le disque : rien de créé ni de remplacé ; chaque base créée s'ouvre dans son module
sans erreur ; aucune erreur JavaScript dans le portail. Captures : portail/tests/sortie/bases_*.png.
"""
import argparse
import functools
import http.server
import json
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

LIRE = """async (chemin) => { let d = await navigator.storage.getDirectory(); const parts = chemin.split("/"); const nom = parts.pop();
  try { for (const p of parts) d = await d.getDirectoryHandle(p); return await (await (await d.getFileHandle(nom)).getFile()).text(); } catch (e) { return null; } }"""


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

    # Espace de démonstration ; NANTES sans aucune base (fichiers retirés, déclaration vidée)
    fichiers = {}
    for f in sorted(DEMO.rglob("*.json")):
        rel = f.relative_to(DEMO).as_posix()
        if rel.startswith("sites/NANTES/") and rel not in ("sites/NANTES/werbsmsi.site.json",) and "/publications/" not in rel:
            continue
        fichiers[rel] = f.read_text(encoding="utf-8")
    s = json.loads(fichiers["sites/NANTES/werbsmsi.site.json"]); s["data"]["bases"] = []
    fichiers["sites/NANTES/werbsmsi.site.json"] = json.dumps(s, ensure_ascii=False)
    groupe_id = json.loads(fichiers["werbsmsi.groupe.json"])["data"]["groupeId"]
    reg = json.loads((RACINE / "registre_modules.json").read_text(encoding="utf-8"))
    mans = {}
    for m in reg["modules"]:
        fm = RACINE / m["chemin"] / "module.json"
        if m.get("etat") == "publie" and fm.exists():
            mans[m["id"]] = json.loads(fm.read_text(encoding="utf-8"))
    site_mods = sorted(i for i, x in mans.items() if x.get("donnees") and x["donnees"].get("extension") and "site" in x.get("portees", []))

    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(G.Silencieux, directory=str(RACINE)))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    URL = f"http://127.0.0.1:{srv.server_address[1]}/portail/WerbSMSI.html"

    with sync_playwright() as p:
        nav = p.chromium.launch(channel="msedge", headless=not a.visible)
        ctx = nav.new_context(viewport={"width": 1440, "height": 1000})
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
        ok(pg.locator("#sidebar [data-wgrp=accueil] .wm-it").first.get_attribute("data-wnav") == "assistant"
           and "Créer mon espace" in pg.locator("#sidebar [data-wnav=assistant]").inner_text(), "sans espace : « Créer mon espace » en tête de l'Accueil")
        for rel, texte in fichiers.items():
            pg.evaluate(G.ECRIRE, [f"SMSI/{rel}", texte])
        pg.click("[data-act=espace]"); G.connecter(pg); pg.wait_for_selector("h1:has-text('Groupe Démo Industrie')")

        print("Menu et tableau")
        ok(pg.locator("#sidebar [data-wnav=assistant]").count() == 0 and pg.locator("#sidebar [data-wgrp=accueil] .wm-it").first.get_attribute("data-wnav") == "bases",
           "espace ouvert : « Créer les bases » en tête de l'Accueil, « Créer mon espace » masqué")
        ok(pg.locator("#sidebar [data-wnav=nouveauModule]").count() == 0, "pas d'entrée « Nouveau module » dans le menu")
        pg.click("#sidebar [data-wnav=bases]"); pg.wait_for_selector("h1:has-text('Créer les bases')")
        ok(pg.locator("[data-cb-existe='werbmap|LYON'] a").count() == 1, "WerbMap · LYON : ✅ avec lien vers la base existante")
        ok("—" in pg.locator("[data-cb-module=werbmap] td").nth(2).inner_text(), "WerbMap au groupe : « — » (module de site)")
        ok(pg.locator("tr.cb-etape").count() >= 5, f"lignes regroupées par étape du parcours ({pg.locator('tr.cb-etape').count()})")
        libres_nantes = pg.locator("[data-cb$='|NANTES']").count()
        ok(libres_nantes == len(site_mods), f"NANTES : une case par module de site ({libres_nantes} / {len(site_mods)})")

        print("Aide de chaque module")
        ok(pg.locator("[data-act=cbAide]").count() == pg.locator("[data-cb-module]").count(), "une icône ❓ par module")
        pg.click("[data-act=cbAide][data-id=werbnis2]"); pg.wait_for_selector("#cb-aide [role=dialog]")
        aide = pg.locator("#cb-aide").inner_text()
        ok("WerbNIS2" in aide and "NIS2" in aide and "Publie pour les autres" in aide and "Étape du parcours" in aide and "NIS2_<SITE>.werbnis2.json" in aide,
           "fenêtre : fonction du module, étape, niveaux, publications, base créée")
        pg.screenshot(path=str(SORTIE / "bases_aide.png"))
        pg.keyboard.press("Escape"); pg.wait_for_timeout(100)
        ok(pg.locator("#cb-aide").count() == 0, "Échap ferme la fenêtre")
        pg.click("[data-act=cbAide][data-id=werbmap]"); ok("compte administrateur" not in pg.locator("#cb-aide").inner_text(), "WerbMap : aucune création de compte propre annoncée (compte de l'espace)"); pg.click("[data-act=cbAideFermer]")

        print("Création de la colonne NANTES")
        pg.click("[data-act=cbColonne][data-n=NANTES]"); pg.wait_for_timeout(150)
        ok(f"Créer {len(site_mods)} base(s)" in pg.locator("[data-act=cbCreer]").inner_text(), "colonne cochée : bouton « Créer n base(s) »")
        pg.screenshot(path=str(SORTIE / "bases_tableau.png"), full_page=True)
        pg.click("[data-act=cbCreer]"); pg.wait_for_selector("[data-cb-rapport]", timeout=60000)
        crees = pg.locator("[data-cb-cree]").evaluate_all("l => l.map(e => e.dataset.cbCree)")
        ok(len(crees) == len(site_mods), f"{len(crees)} base(s) créée(s)")
        site = json.loads(pg.evaluate(LIRE, "SMSI/sites/NANTES/werbsmsi.site.json"))
        decl = {b["module"]: b for b in site["data"]["bases"]}
        ok(sorted(decl) == site_mods and all(b["libelle"].endswith("Usine de Nantes (fictive)") for b in decl.values()), "bases déclarées dans werbsmsi.site.json, avec un libellé")
        bon = True
        for mid in site_mods:
            x = mans[mid]; b = decl.get(mid)
            if not b:
                bon = False; continue
            env = json.loads(pg.evaluate(LIRE, f"SMSI/sites/NANTES/{b['fichier']}") or "{}")
            m = env.get("meta", {})
            if not (b["fichier"].startswith(x["rubrique"] + "/") and b["fichier"].endswith("_NANTES" + x["donnees"]["extension"]) and env.get("format") == x["donnees"]["format"]
                    and env.get("schema") == x["donnees"]["schema"] and env.get("famille") == "WERBSMSI" and m.get("groupeId") == groupe_id and m.get("site") == "NANTES"
                    and m.get("portee") == "site" and m.get("appVersion") == x["version"]):
                bon = False; print("    ", mid, b["fichier"], env.get("format"), m)
        ok(bon, "chaque base : dossier de la rubrique, nom <Module>_NANTES.<ext>, format et schéma du module, groupeId, portée et site")
        ok("NIS2_NANTES.werbnis2.json" in " ".join(crees) and "WerbMap_NANTES.werbmap.json" in " ".join(crees), "noms lisibles (NIS2_NANTES, WerbMap_NANTES)")
        ok(pg.locator("[data-cb$='|NANTES']").count() == 0 and pg.locator("[data-cb-existe$='|NANTES']").count() == len(site_mods), "colonne NANTES : toutes les cases passent à ✅")
        pg.screenshot(path=str(SORTIE / "bases_rapport.png"), full_page=True)

        print("Page du site NANTES : ouverture et raccourcis")
        pg.click("#sidebar [data-wnav='site:NANTES']"); pg.wait_for_timeout(400)
        manquants = [mans[m]["produit"] for m in site_mods if mans[m].get("ouvertureParLien") and pg.locator(f"#main a[href*='{mans[m]['entree'].split('/')[-1]}']").count() < 2]
        sans_lien = [mans[m]["produit"] for m in site_mods if not mans[m].get("ouvertureParLien")]
        ok(not manquants and not sans_lien, f"chaque base créée : vignette de raccourci et bouton Ouvrir sur la page du site (manquants : {manquants}, sans ouverture par lien : {sans_lien})")
        pg.click("#sidebar [data-wnav=bases]"); pg.wait_for_timeout(300)

        print("Base apparue entre-temps : rien de remplacé")
        libre = pg.locator("[data-cb$='|LYON']").first
        k = libre.get_attribute("data-cb") if libre.count() else ""
        if k:
            mid = k.split("|")[0]; x = mans[mid]
            libre.check(); pg.wait_for_timeout(100)
            intrus = f"SMSI/sites/LYON/{x['rubrique']}/Ma_base_perso{x['donnees']['extension']}"
            pg.evaluate(G.ECRIRE, [intrus, '{"perso": true}'])
            pg.click("[data-act=cbCreer]"); pg.wait_for_selector("[data-cb-rapport]", timeout=30000)
            r = pg.locator("[data-cb-rapport]").inner_text()
            ok("0 base(s) créée(s)" in r and "existe déjà" in r and pg.evaluate(LIRE, intrus) == '{"perso": true}', f"{mid} · LYON : base trouvée sur le disque, rien de créé ni de remplacé")
        else:
            ok(True, "LYON : aucune case libre (contrôle sans objet)")

        print("Ouverture de chaque base créée dans son module")
        pg.click("#sidebar [data-wnav=bases]"); pg.wait_for_timeout(300)
        for mid in site_mods:
            lien = pg.locator(f"[data-cb-existe='{mid}|NANTES'] a")
            if not mans[mid].get("ouvertureParLien"):
                ok(lien.count() == 0 and "existe" in pg.locator(f"[data-cb-existe='{mid}|NANTES']").inner_text(), f"{mans[mid]['produit']} : s'ouvre seul (pas d'ouverture par lien), case « ✅ existe »"); continue
            if not lien.count():
                ok(False, f"{mid} : lien d'ouverture absent"); continue
            err_mod = []
            with ctx.expect_page() as np:
                lien.click()
            ex = np.value
            ex.on("pageerror", lambda e: err_mod.append(str(e)))
            ex.wait_for_load_state()
            ouvert = False
            for _ in range(30):
                if ex.locator("[data-act=ouvrirLien]").count():
                    try:
                        ex.click("[data-act=ouvrirLien]", timeout=1200)
                    except Exception:
                        pass
                if mid == "werbmap" and ex.locator("#gLien").count():
                    try:
                        ex.click("#gLien", timeout=1200)
                    except Exception:
                        pass
                tb = ex.locator("#tb-base, #werb-site")
                if tb.count() and "NANTES" in tb.inner_text():
                    ouvert = True; break
                ex.wait_for_timeout(400)
            ok(ouvert and not err_mod and "compte administrateur" not in ex.inner_text("body"), f"{mans[mid]['produit']} : base vide ouverte avec le compte de l'espace, sans erreur{(' (' + err_mod[0][:90] + ')') if err_mod else ''}")
            ex.close(); pg.bring_to_front()

        print("Création au niveau du groupe")
        pg.click("#sidebar [data-wnav=bases]"); pg.wait_for_timeout(300)
        libres_g = pg.locator("[data-cb$='|groupe']").evaluate_all("l => l.map(e => e.dataset.cb.split('|')[0])")
        if libres_g:
            pg.click("[data-act=cbColonne][data-n=groupe]"); pg.click("[data-act=cbCreer]"); pg.wait_for_selector("[data-cb-rapport]", timeout=60000)
            g = json.loads(pg.evaluate(LIRE, "SMSI/werbsmsi.groupe.json"))
            dg = {b["module"]: b for b in g["data"]["bases"]}
            ok(all(mid in dg and dg[mid]["fichier"].startswith("groupe/") and dg[mid]["fichier"].endswith("_GDI" + mans[mid]["donnees"]["extension"]) for mid in libres_g),
               f"groupe : bases créées dans groupe/<rubrique>/<Module>_GDI et déclarées dans werbsmsi.groupe.json ({libres_g})")
            for mid in libres_g:
                env = json.loads(pg.evaluate(LIRE, "SMSI/" + dg[mid]["fichier"]) or "{}")
                ok(env.get("meta", {}).get("portee") == "groupe" and "site" not in env.get("meta", {}), f"{mid} : base du groupe (portée groupe, sans site)")
                lien = pg.locator(f"[data-cb-existe='{mid}|groupe'] a")
                if lien.count():
                    err_mod = []
                    with ctx.expect_page() as np:
                        lien.click()
                    ex = np.value; ex.on("pageerror", lambda e: err_mod.append(str(e))); ex.wait_for_load_state()
                    vu = False
                    for _ in range(30):
                        if ex.locator("[data-act=ouvrirLien]").count():
                            try:
                                ex.click("[data-act=ouvrirLien]", timeout=1200)
                            except Exception:
                                pass
                        if ex.locator("#tb-base").count() and "Groupe" in ex.locator("#tb-base").inner_text():
                            vu = True; break
                        ex.wait_for_timeout(400)
                    ok(vu and not err_mod, f"{mans[mid]['produit']} : base du groupe vide ouverte sans erreur")
                    ex.close(); pg.bring_to_front()
        else:
            ok(True, "groupe : aucune case libre (contrôle sans objet)")

        ok(not erreurs, f"aucune erreur JavaScript dans le portail ({erreurs[:3]})")
        nav.close()
    srv.shutdown()
    print(f"\n{'ÉCHEC' if echecs else 'OK'} : {len(echecs)} échec(s)")
    return 1 if echecs else 0


if __name__ == "__main__":
    sys.exit(main())
