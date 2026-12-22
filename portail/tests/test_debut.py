# -*- coding: utf-8 -*-
# WerbSMSI – Développé par @WerbHat
"""Premiers pas du portail (1.27.0) dans Microsoft Edge (Playwright pour Python).

    python tests/test_debut.py [--visible]

Contrôles : accueil épuré sans espace (logo, nom, deux choix, ni bandeau ni menu) ; « Je commence » : page de bienvenue (trois niveaux,
questionnaire de 8 questions) ; questionnaire (progression, retour, profil selon le score) ; feuille de route visuelle par profil (stations,
allers-retours, modules affichés et masqués) ; choix direct d'un profil ; création guidée de l'espace (sigle et code proposés, parcours écrit
dans werbsmsi.groupe.json : profil et modules masqués), compte administrateur puis arrivée sur la feuille de route, modules masqués à l'accueil,
menu « Ma feuille de route » ; « Accès complet au portail » ; fermeture de l'espace : retour à l'accueil épuré ; aucune erreur JavaScript.
"""
import argparse
import functools
import http.server
import json
import sys
import tempfile
import threading
from pathlib import Path

RACINE = Path(__file__).resolve().parents[2]
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

SIMULATION = """window.showDirectoryPicker = async () => (await navigator.storage.getDirectory()).getDirectoryHandle("SMSI", { create: true });"""
LIRE = """async chemin => { let d = await navigator.storage.getDirectory();
  const parts = chemin.split("/"); const nom = parts.pop(); for (const p of parts) d = await d.getDirectoryHandle(p);
  return (await (await d.getFileHandle(nom)).getFile()).text(); }"""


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
        ctx = pw.chromium.launch_persistent_context(profil, channel="msedge", headless=not a.visible, viewport={"width": 1280, "height": 900})
        ctx.add_init_script(SIMULATION)
        pg = ctx.new_page()
        pg.on("pageerror", lambda e: erreurs.append(str(e)))
        pg.on("dialog", lambda d: d.accept())
        pg.goto(base + "portail/WerbSMSI.html")
        pg.wait_for_timeout(500)
        visible = lambda s: pg.locator(s).count() > 0 and pg.locator(s).first.is_visible()

        print("Accueil épuré")
        check(not visible("#topbar .brand") and not visible("#tb-actions") and not visible("#sidebar"), "ni bandeau ni menu")
        bt = pg.locator("#werb-theme button.werb-theme")
        boite = bt.bounding_box() if bt.count() else None
        check(bt.count() == 1 and bt.is_visible() and boite and boite["x"] < 80 and boite["y"] < 80, "bouton de thème en haut à gauche")
        avant = pg.evaluate("document.documentElement.dataset.theme")
        for _ in range(3):
            bt.click(); pg.wait_for_timeout(120)
            if pg.evaluate("document.documentElement.dataset.theme") != avant:
                break
        check(pg.evaluate("document.documentElement.dataset.theme") != avant, "le bouton change de thème (clair, sombre)")
        pg.evaluate("WerbSocle.theme.choisir('clair')")
        check(visible(".dbt-logo") and pg.inner_text(".dbt-nom") == "WerbSMSI", "logo et nom WerbSMSI")
        check(pg.locator(".dbt-choix button").count() == 3 and "Ouvrir l'espace" in pg.inner_text(".dbt-choix") and "Je commence" in pg.inner_text(".dbt-choix") and "Ouvrir la démonstration" in pg.inner_text(".dbt-choix"), "trois choix : Ouvrir l'espace, Je commence, Ouvrir la démonstration")
        pg.click("[data-act=debutDemo]"); pg.wait_for_timeout(200)
        check(pg.locator("#demo-fen").count() == 1 and "SMSI_GROUPE_DEMO" in pg.inner_text("#demo-chemin") and pg.locator("#demo-fen [data-act=copierDemo]").count() == 1 and pg.locator("#demo-fen [data-act=ouvrirDemo]").count() == 1,
              "« Ouvrir la démonstration » : fenêtre avec le chemin, « Copier » et « Ouvrir la démo »")
        pg.click("#demo-fen [data-act=demoFermer]"); pg.wait_for_timeout(100)
        check(pg.locator("#demo-fen").count() == 0 and pg.locator(".dbt").count() == 1, "« Plus tard » referme la fenêtre, l'accueil reste")
        check(pg.locator("#demo-fen").count() == 0 and pg.locator("#ident-fen").count() == 0, "aucune fenêtre d'invitation")

        print("Bienvenue et questionnaire")
        pg.click("[data-act=debutJeCommence]"); pg.wait_for_timeout(200)
        check("Bienvenue sur WerbSMSI" in pg.inner_text("h1") and pg.locator(".niveaux .niv").count() == 3, "page « Bienvenue sur WerbSMSI » : trois niveaux")
        check("8 questions" in pg.inner_text(".dbt-p") and pg.locator("[data-act=qDemarrer]").count() == 1, "questionnaire annoncé, bouton « Démarrer le questionnaire »")
        pg.click("[data-act=qDemarrer]"); pg.wait_for_timeout(200)
        check("Question 1 sur 8" in pg.inner_text(".dbt-p") and pg.locator(".qz-r").count() == 3, "question 1 sur 8, trois réponses")
        pg.click("[data-act=qRepondre][data-v='1']"); pg.wait_for_timeout(100)
        check("Question 2 sur 8" in pg.inner_text(".dbt-p"), "réponse : question suivante")
        pg.click("[data-act=qPrecedent]"); pg.wait_for_timeout(100)
        check("Question 1 sur 8" in pg.inner_text(".dbt-p") and "choisi" in (pg.locator(".qz-r").nth(1).get_attribute("class") or ""), "retour à la question précédente : réponse conservée")

        def parcourir(rep):
            pg.click("[data-act=qDemarrer]") if pg.locator("[data-act=qDemarrer]").count() else None
            pg.wait_for_timeout(100)
            for v in rep:
                pg.click(f"[data-act=qRepondre][data-v='{v}']"); pg.wait_for_timeout(80)
            pg.wait_for_timeout(200)
            return pg.inner_text(".dbt-p h1")

        for rep, nom, stations, affiches in [([0] * 8, "Néophyte", 5, 7), ([1] * 8, "Quelques bases", 6, 14), ([2] * 8, "Expérimenté", 7, 17)]:
            h = parcourir(rep)
            check(nom in h, f"réponses {sum(rep)} point(s) : parcours « {nom} »")
            check(pg.locator("ol.route .st").count() == stations, f"feuille de route : {stations} stations")
            attendu = "Tous les modules sont affichés" if affiches == 17 else f"{affiches} modules affichés au départ"
            check(attendu in pg.inner_text(".dbt-mods"), f"modules : {attendu}")
            if nom == "Néophyte":
                check(pg.locator("li.st-r").count() >= 1 and "aller" in pg.inner_text("li.st-r").lower() or "Reprenez" in pg.inner_text("li.st-r"), "allers-retours signalés entre les stations")
                txt = pg.inner_text("ol.route")
                check(txt.index("Dire ce qui compte") < txt.index("Inventorier ce qui les porte") < txt.index("Revenir, compléter, corriger"), "néophyte : valeurs, puis inventaire, puis allers-retours")
            pg.click("[data-act=debutRetour]"); pg.wait_for_timeout(150)
            pg.click("[data-act=debutJeCommence]"); pg.wait_for_timeout(150)
        print("Choix direct d'un profil")
        pg.click("[data-act=profilDirect]"); pg.wait_for_timeout(150)
        check(pg.locator("[data-act=profilChoisir]").count() == 3, "trois profils proposés")
        pg.click("[data-act=profilChoisir][data-p=intermediaire]"); pg.wait_for_timeout(150)
        check("Quelques bases" in pg.inner_text(".dbt-p h1") and "Parcours choisi" in pg.inner_text(".dbt-p"), "profil choisi sans questionnaire")
        pg.click("[data-act=profilChoisir][data-p=neophyte]"); pg.wait_for_timeout(150)
        check("Néophyte" in pg.inner_text(".dbt-p h1"), "changement de profil depuis la page du résultat")

        print("Création guidée de l'espace")
        pg.click("[data-act=miseEnRoute]"); pg.wait_for_timeout(200)
        check(pg.locator("[data-act=meCreer]").is_disabled(), "création impossible tant que le formulaire est vide")
        pg.fill("#me-org", "Groupe Industrie Démo")
        pg.fill("#me-site", "Usine de Lyon")
        pg.wait_for_timeout(150)
        check(pg.input_value("#me-sigle") == "GID" and pg.input_value("#me-code") == "UDL", f"sigle et code proposés ({pg.input_value('#me-sigle')}, {pg.input_value('#me-code')})")
        check("SMSI_GID" in pg.inner_text("#me-dossier") and pg.locator("[data-act=meCreer]").is_enabled(), "dossier SMSI_GID annoncé, création possible")
        aide = pg.locator("[data-aide-secu]")
        check(aide.count() == 1 and aide.locator("details").count() == 3 and aide.locator("details[open]").count() == 1, "aide sur l'emplacement sécurisé : trois volets dont un ouvert")
        check("drive d'entreprise" in aide.inner_text() and "À éviter" in aide.inner_text(), "aide : où créer le dossier (à privilégier, à éviter)")
        aide.locator("summary").nth(1).click(); pg.wait_for_timeout(100)
        check("lecture-écriture" in aide.inner_text() and "héritage" in aide.inner_text(), "aide : droits à appliquer (tableau, héritage, historique)")
        aide.locator("summary").nth(2).click(); pg.wait_for_timeout(100)
        check("Déplacer le dossier" in aide.inner_text() and "ne mémorise aucun chemin" in aide.inner_text() and "Ouvrir l'espace" in aide.inner_text(), "aide : déplacer le dossier plus tard (étapes)")
        pg.fill("#me-code", "LYON"); pg.wait_for_timeout(100)
        cad = pg.locator("[data-cadrage]")
        check(cad.count() == 1 and "Cadrage de la direction" in cad.inner_text() and "facultatif" in cad.inner_text(), "carte « Cadrage de la direction » (facultative) dans la création de l'espace")
        cad.locator("summary").first.click(); pg.wait_for_timeout(100)
        nq = pg.locator("[data-cq]").count()
        check(nq == 12 and pg.locator("[data-cq=ot]").count() == 0 and pg.locator("[data-cq=nom]").count() == 1, f"{nq} questions du niveau Découverte (les questions Pratique et Expert ne sont pas posées)")
        pg.fill("[data-cq=nom]", "Groupe Industrie Test")
        pg.fill("[data-cq=enjeux]", "L'arrêt d'une ligne et la fuite de nos plans.")
        pg.select_option("[data-cq=rythme]", "Semestrielle")
        pg.click("[data-act=meCreer]"); pg.wait_for_timeout(1200)
        check(visible("#caLogin"), "après la création : création du compte administrateur")
        base_json = json.loads(pg.evaluate(LIRE, "SMSI/SMSI_GID/werbsmsi.groupe.json"))
        par = base_json["data"].get("parametres", {})
        check(par.get("profil") == "neophyte" and len(par.get("modulesMasques", [])) == 13 and "werbcyberdoc" in par["modulesMasques"] and "werbexploitad" in par["modulesMasques"] and "werbdoctech" in par["modulesMasques"] and "werbmap" not in par["modulesMasques"] and "werbpentest" in par["modulesMasques"],
              f"werbsmsi.groupe.json : profil {par.get('profil')}, {len(par.get('modulesMasques', []))} modules masqués")
        check(base_json["data"]["sites"][0]["code"] == "LYON", "premier site LYON créé")
        lan = par.get("lancement", {})
        check(lan.get("niveau") == "decouverte" and lan.get("reponses", {}).get("nom") == "Groupe Industrie Test" and lan["reponses"].get("rythme") == "Semestrielle" and len(lan["reponses"]) == 3,
              f"werbsmsi.groupe.json : cadrage transmis ({len(lan.get('reponses', {}))} réponses, niveau {lan.get('niveau')}), les questions sans réponse ne sont pas écrites")
        pg.fill("#caLogin", "admin.test"); pg.fill("#caNom", "Admin TEST"); pg.fill("#caMdp", "Motdepasse-2026-test"); pg.fill("#caMdp2", "Motdepasse-2026-test")
        pg.click("[data-act=caValider]"); pg.wait_for_timeout(2500)
        check(visible("#topbar") and visible("#sidebar"), "espace ouvert : bandeau et menu présents")
        check("feuille de route" in pg.inner_text("#main h1").lower() and "Néophyte" in pg.inner_text("#main h1"), "arrivée sur « Ma feuille de route »")
        check(pg.locator("[data-cadrage-rappel]").count() == 1 and "3 réponse(s) transmise(s)" in pg.inner_text("[data-cadrage-rappel]") and "Lancer la gouvernance" in pg.inner_text("[data-cadrage-rappel]"), "feuille de route : rappel du cadrage transmis, suite dans WerbGouvernance")
        check(pg.locator("#sidebar [data-wnav=route]").count() == 1, "menu : Ma feuille de route")
        pg.click("#sidebar [data-wnav=accueil]"); pg.wait_for_timeout(300)
        check(pg.locator("#main .tile").count() == 7 and pg.locator("[data-parcours-espace]").count() == 1, "accueil : 7 modules affichés et rappel du parcours")
        pg.click("#sidebar [data-wnav=parametres]"); pg.wait_for_timeout(300)
        check(pg.locator("input.pmod:not(:checked)").count() == 13, "Paramètres : 13 modules décochés, réaffichables")

        print("Fermeture de l'espace et accès complet")
        pg.click("[data-act=fermer]"); pg.wait_for_timeout(500)
        check(not visible("#topbar .brand") and visible(".dbt-logo"), "espace fermé : retour à l'accueil épuré")
        pg.click("[data-act=debutComplet]"); pg.wait_for_timeout(300)
        check(visible("#topbar") and visible("#sidebar") and pg.locator("[data-act=espace]").count() >= 1, "« Accès complet au portail » : bandeau, menu et accueil habituels")
        ctx.close()
    srv.shutdown()
    check(not erreurs, "aucune erreur JavaScript" + ("" if not erreurs else " : " + " | ".join(erreurs[:3])))
    print(f"\n{'Succès' if all(ok) else 'ÉCHEC'} : {ok.count(False)} contrôle(s) en échec.")
    return 0 if all(ok) else 1


if __name__ == "__main__":
    sys.exit(main())
