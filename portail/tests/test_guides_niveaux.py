# -*- coding: utf-8 -*-
# WerbSMSI – Développé par @WerbHat
"""Niveaux de lecture des guides du portail (portail 1.29.0, guides 1.4.0) dans Microsoft Edge (Playwright pour Python).

    python tests/test_guides_niveaux.py [--visible]

Contrôles : les guides du portail ont des zones repliables ; sélecteur Découverte / Pratique / Expert ; niveau Pratique par défaut ;
le parcours choisi dans « Je commence » règle le niveau (néophyte : Découverte) et est transmis aux modules dans le lien ; un choix fait dans
la session l'emporte ; zones « Le cycle et les normes » (experts) du guide « Démarrer avec WerbSMSI » ; aucune erreur JavaScript.
"""
import argparse
import functools
import http.server
import json
import sys
import tempfile
import threading
import urllib.parse
from pathlib import Path

RACINE = Path(__file__).resolve().parents[2]
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")


class Silencieux(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a):
        pass


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--visible", action="store_true")
    a = ap.parse_args()
    from playwright.sync_api import sync_playwright

    ok = []

    def check(cond, msg):
        ok.append(bool(cond))
        print(("  OK     " if cond else "  ÉCHEC  ") + msg)

    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Silencieux, directory=str(RACINE)))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{srv.server_address[1]}/"
    erreurs = []
    with tempfile.TemporaryDirectory() as profil, sync_playwright() as pw:
        ctx = pw.chromium.launch_persistent_context(profil, channel="msedge", headless=not a.visible, viewport={"width": 1400, "height": 900})
        pg = ctx.new_page()
        pg.on("pageerror", lambda e: erreurs.append(str(e)))
        pg.on("dialog", lambda d: d.accept())
        pg.goto(base + "portail/WerbSMSI.html")
        pg.wait_for_timeout(400)
        pg.click("[data-act=debutComplet]"); pg.wait_for_timeout(300)
        if pg.locator("#demo-fen").count():
            pg.click("#demo-fen [data-act=demoFermer]")
        ids = pg.eval_on_selector_all("#sidebar [data-wnav^='guide:']", "l => l.map(e => e.dataset.wnav)")
        niveau = lambda: pg.eval_on_selector("#main [data-werb-niveau][aria-pressed=true]", "e => e.dataset.werbNiveau")
        zones = lambda t: pg.evaluate("t => [...document.querySelectorAll('#main details.wg-n-' + t)].map(d => d.open)", t)

        print("Les guides du portail")
        for k, i in enumerate(ids):
            pg.click(f"#sidebar [data-wnav='{i}']"); pg.wait_for_timeout(200)
            check(pg.locator("#main .wg-niveaux [data-werb-niveau]").count() == 3 and pg.locator("#main details.wg-niv").count() >= 2, f"guide {k + 1} : sélecteur de niveau et zones repliables ({pg.locator('#main details.wg-niv').count()})")
        pg.click(f"#sidebar [data-wnav='{next(i for i in ids if 'demarrer' in i)}']"); pg.wait_for_timeout(200)
        check(niveau() == "pratique", "niveau Pratique par défaut")
        check(pg.locator("#main details.wg-n-expert").count() >= 2 and "ISO/IEC 27001:2022" in pg.evaluate("document.querySelector('#main').textContent"), "« Démarrer avec WerbSMSI » : zone experts « Le cycle et les normes » (ISO 27001)")
        pg.click("[data-werb-niveau=decouverte]"); pg.wait_for_timeout(100)
        check(all(zones("debutant")) and not any(zones("plus")), "Découverte : « En termes simples » ouvertes, « Aller plus loin » repliées")
        pg.context.clear_cookies()
        pg.evaluate("() => { sessionStorage.clear(); }")

        print("Le parcours règle le niveau")
        pg.click("[data-nav=accueil]") if pg.locator("[data-nav=accueil]").count() else None
        pg.reload(); pg.wait_for_timeout(500)
        pg.click("[data-act=debutJeCommence]"); pg.click("[data-act=profilDirect]"); pg.click("[data-act=profilChoisir][data-p=experimente]"); pg.wait_for_timeout(200)
        pg.click("[data-act=debutRetour]"); pg.wait_for_timeout(200)
        pg.click("[data-act=debutComplet]"); pg.wait_for_timeout(300)
        if pg.locator("#demo-fen").count():
            pg.click("#demo-fen [data-act=demoFermer]")
        pg.click(f"#sidebar [data-wnav='{next(i for i in ids if 'demarrer' in i)}']"); pg.wait_for_timeout(200)
        check(niveau() == "expert", "parcours Expérimenté : niveau Expert par défaut")
        liens = pg.eval_on_selector_all("#main .tile a.btn.primary", "l => l.map(a => a.getAttribute('href'))") if False else []
        pg.click("[data-nav=accueil]") if False else None
        pg.click("#sidebar [data-wnav=accueil]"); pg.wait_for_timeout(300)
        hrefs = pg.eval_on_selector_all("#main .tile a.btn.primary", "l => l.map(a => a.getAttribute('href'))")
        nv = [json.loads(urllib.parse.unquote(h.split("#werbsmsi=")[1])).get("nv") for h in hrefs if h and "#werbsmsi=" in h]
        check(nv and all(x == "expert" for x in nv), f"les liens vers les modules transmettent le niveau (nv = expert, {len(nv)} lien(s))")
        pg.click(f"#sidebar [data-wnav='{next(i for i in ids if 'demarrer' in i)}']"); pg.wait_for_timeout(200)
        pg.click("[data-werb-niveau=decouverte]"); pg.wait_for_timeout(100)
        pg.click(f"#sidebar [data-wnav='{ids[0]}']"); pg.wait_for_timeout(200)
        check(niveau() == "decouverte", "un choix fait dans la session l'emporte sur le parcours")
        ctx.close()
    srv.shutdown()
    check(not erreurs, "aucune erreur JavaScript" + ("" if not erreurs else " : " + " | ".join(erreurs[:3])))
    print(f"\n{'Succès' if all(ok) else 'ÉCHEC'} : {ok.count(False)} contrôle(s) en échec.")
    return 0 if all(ok) else 1


if __name__ == "__main__":
    sys.exit(main())
