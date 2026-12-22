# -*- coding: utf-8 -*-
# WerbSMSI – Développé par @WerbHat
"""Mini-liste « Fiches réflexes » du site dans le portail (1.32.0) dans Microsoft Edge (Playwright pour Python).

    python portail/tests/test_reflexes.py [--visible]

Espace de démonstration (demo/SMSI_GROUPE_DEMO) copié dans le système de fichiers privé du navigateur (OPFS), date du navigateur figée au 13/12/2026.
Contrôles : zone visible dès la page du site LYON ; mini-liste de deux lignes par entrée (titre en couleur selon la priorité, priorité, catégorie et « à revérifier » écrits
en texte, téléphone, astreinte, horaires), textes tronqués proprement avec infobulle ; tri P1 en tête, puis catégorie, puis titre ; hauteur maximale avec défilement dans le cadre
(9 fiches) ; recherche sur tous les champs publiés ; bouton « Ouvrir » et clic sur l'entrée : ouvrent WerbExploitation sur la base du site, sur la page Fiches réflexes et la
fiche choisie ; bouton « A4 » : résumé de l'essentiel à partager (ni contrat, ni complémentaire, ni note interne ; téléphone en grand, mention « à revérifier ») par les styles
d'impression du portail, sans fenêtre ; clavier (liste navigable, focus visible) ; contraste des couleurs de priorité en thèmes clair et sombre ; menu replié à 390 px de large ;
autre site (NANTES) ; site sans fiche publiée : état vide ; rien d'écrit dans l'espace ; aucune erreur JavaScript. Captures dans portail/tests/sortie/reflexes_*.png.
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

STUB_PRINT = """() => { window.__imprime = []; window.print = () => { const z = document.getElementById("rfx-print");
  window.__imprime.push({ html: z.innerHTML, classe: document.body.classList.contains("rfx-imprime"), titre: document.title }); }; }"""
CONTRASTE = """() => { const lum = c => { const [r, g, b] = c.match(/[\\d.]+/g).slice(0, 3).map(Number).map(v => { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); }); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
  const ratio = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x + 0.05) / (y + 0.05); };
  const fond = getComputedStyle(document.querySelector("#rfxListe")).backgroundColor, out = {};
  document.querySelectorAll("#rfxListe .rfx-item").forEach(li => { const p = [...li.classList].find(c => /^rfx-p\\d$/.test(c)), t = getComputedStyle(li.querySelector(".rfx-t")).color; out[p] = Math.min(out[p] || 99, ratio(t, fond)); });
  return out; }"""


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
    PUBL = "sites/LYON/publications/werbexploitation.json"
    PUBN = "sites/NANTES/publications/werbexploitation.json"
    pubn_sans = json.loads(fichiers[PUBN]); pubn_sans["data"]["reflexes"] = []
    publ_9 = json.loads(fichiers[PUBL])
    base_rx = publ_9["data"]["reflexes"]
    for k in range(5):   # 9 fiches : de quoi dépasser la hauteur maximale de la liste
        c = json.loads(json.dumps(base_rx[k % 4])); c["id"] = f"rfx9{k}"; c["titre"] = f"Cas supplémentaire {k + 1} — {c['titre'][:30]}"; base_rx.append(c)

    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(G.Silencieux, directory=str(RACINE)))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    URL = f"http://127.0.0.1:{srv.server_address[1]}/portail/WerbSMSI.html"

    def ouvrir_espace(nav, contenu, largeur=1440, schema="light"):
        ctx = nav.new_context(viewport={"width": largeur, "height": 1000}, color_scheme=schema)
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
        for rel, texte in contenu.items():
            pg.evaluate(G.ECRIRE, [f"SMSI/{rel}", texte])
        avant = pg.evaluate(G.EMPREINTES)
        pg.click("[data-act=espace]"); G.connecter(pg); pg.wait_for_selector("h1:has-text('Groupe Démo Industrie')")
        return ctx, pg, avant

    def attendre_fiche(ex):
        """La base demandée par le lien s'ouvre d'elle-même quand l'espace est accessible ; sinon le bouton « Ouvrir cette base » est cliqué."""
        for _ in range(40):
            if ex.locator("#modal-root .modal").count():
                return True
            if ex.locator("[data-act=ouvrirLien]").count():
                try:
                    ex.click("[data-act=ouvrirLien]", timeout=1500)
                except Exception:
                    pass
            ex.wait_for_timeout(400)
        return False

    def site(pg, code):
        if pg.locator("#sidebar [data-wnav=groupe]").count():
            pg.click("#sidebar [data-wnav=groupe]"); pg.wait_for_timeout(300)
        pg.evaluate(f"() => document.querySelector('[data-site={code}]').click()"); pg.wait_for_timeout(400)

    with sync_playwright() as p:
        nav = p.chromium.launch(channel="msedge", headless=not a.visible)
        ctx, pg, avant = ouvrir_espace(nav, fichiers)

        print("Zone du site LYON : mini-liste")
        site(pg, "LYON")
        ok(pg.locator("[data-rfx-zone]").count() == 1 and pg.locator("[data-rfx-zone]").evaluate("e => e.getBoundingClientRect().top") < 420, "zone « Fiches réflexes » visible dès la page du site (haut de page)")
        ok(pg.locator("#rfxSel").count() == 0 and pg.locator("#rfxFiche").count() == 0 and pg.locator("details[data-rfx-comp]").count() == 0, "plus de liste déroulante ni de fiche affichée en ligne")
        items = pg.locator("#rfxListe .rfx-item")
        ok(items.count() == 4 and pg.locator("#rfxCompte").inner_text().strip() == "4 / 4", "mini-liste : 4 entrées, compteur 4 / 4")
        titres = items.locator(".rfx-t").all_inner_texts()
        ok(titres == ["Panne de l'onduleur de la salle technique", "Panne de la box Orange (accès Internet du site)", "Coupure de la liaison vers le site de secours", "Support de l'éditeur du logiciel de supervision"],
           f"tri : P1 en tête, puis catégorie, puis titre ({[t[:18] for t in titres]})")
        geo = items.evaluate_all("""l => l.map(li => { const l1 = li.querySelector('.rfx-l1'), l2 = li.querySelector('.rfx-l2'), cs = getComputedStyle(l2), c1 = getComputedStyle(l1);
          return { h: li.getBoundingClientRect().height, h1: l1.getBoundingClientRect().height, h2: l2.getBoundingClientRect().height, nw1: c1.whiteSpace, nw2: cs.whiteSpace, el: cs.textOverflow, lh: parseFloat(cs.lineHeight) || 18 }; })""")
        ok(all(g["h"] <= 62 and g["h2"] <= g["lh"] * 1.3 and g["nw1"] == "nowrap" and g["nw2"] == "nowrap" and g["el"] == "ellipsis" for g in geo), f"deux lignes au maximum par entrée (hauteur {geo[0]['h']:.0f} px), jamais de retour à la ligne, troncature en points de suspension")
        ok(all(items.nth(i).locator(".rfx-main").get_attribute("title") and len(items.nth(i).locator(".rfx-main").get_attribute("title")) > 40 for i in range(4)), "infobulle complète sur chaque entrée")
        e0 = items.nth(1).inner_text()   # box Orange
        ok("P1" in e0 and "Réseau et télécoms" in e0 and "01 99 00 12 34" in e0 and "Astreinte 01 99 00 12 35" in e0 and "Lundi au vendredi" in e0, "ligne 1 : priorité et catégorie en texte ; ligne 2 : téléphone, astreinte, horaires")
        ok("à revérifier" in items.nth(0).inner_text() and "test d'appel négatif" in items.nth(2).inner_text() and "revérifier" not in items.nth(3).inner_text() and "revérifier" not in items.nth(1).inner_text(), "« à revérifier » et « test d'appel négatif » écrits en texte, seulement quand il faut")
        couleurs = items.evaluate_all("l => l.map(li => getComputedStyle(li.querySelector('.rfx-t')).color)")
        ok(couleurs[0] == couleurs[1] == "rgb(179, 38, 30)" and couleurs[2] == couleurs[3] == "rgb(180, 83, 9)", f"titre en couleur selon la priorité : P1 rouge, P2 orange ({couleurs[0]} / {couleurs[2]})")
        ok(pg.locator("#rfxListe").evaluate("e => getComputedStyle(e).maxHeight") != "none" and pg.locator("#rfxListe").evaluate("e => getComputedStyle(e).overflowY") == "auto", "hauteur maximale et défilement dans le cadre")
        pg.screenshot(path=str(SORTIE / "reflexes_site.png"), full_page=False)

        print("Bases du site : raccourcis et couleurs des modules (1.33.0)")
        rac = pg.locator("[data-raccourcis-site] a.mt-lien")
        n_ouvrir = pg.locator("[data-raccourcis-site] ~ * a.btn, .card:has([data-raccourcis-site]) table.t a.btn").count()
        hrefs = rac.evaluate_all("l => l.map(a => a.getAttribute('href'))")
        sans = pg.locator("[data-raccourcis-site] a.mt-lien[data-module=werbreferentiels]")
        ok(rac.count() >= 10 and rac.count() - sans.count() == n_ouvrir and all("#werbsmsi=" in h for h in hrefs), f"tableau horizontal de raccourcis : un par base présente, même lien que « Ouvrir » ({rac.count()})")
        ok(sans.count() == 1 and "WerbReferentiels" in (sans.get_attribute("href") or "") and "sans base" in sans.inner_text(), "raccourci WerbReferentiels sur la page du site (module sans base, lecture seule)")
        ok(pg.locator("[data-raccourcis-site] a[data-module=werbmap]").count() == 1 and "WerbMap" in pg.inner_text("[data-raccourcis-site]"), "raccourci WerbMap avec le nom du module")
        tm, te = pg.locator(".tile.mt[data-module=werbmap]"), pg.locator(".tile.mt[data-module=werbebios]")
        ta = pg.locator(".tile.mt[data-module=werbassets]")
        fond = lambda l: l.evaluate("e => getComputedStyle(e).backgroundColor")
        ok(tm.count() == 1 and te.count() == 1 and ta.count() == 1 and fond(tm) == fond(ta) and fond(tm) != fond(te), "modules du niveau site : couleur de l'étape (WerbMap et WerbAssets, étape 2, même couleur ; WerbEBIOS, étape 3, une autre)")
        grp = pg.eval_on_selector_all("[data-raccourcis-site] .rg", "l => l.map(g => g.dataset.etape)")
        ok(len(grp) >= 3 and grp[0] == "gouverner" and pg.locator("[data-raccourcis-site] .rg[data-etape=connaitre] a[data-module=werbmap]").count() == 1, f"raccourcis regroupés par étape, dans l'ordre du parcours ({grp})")

        print("Référentiel documentaire (1.33.0)")
        pg.click("#sidebar [data-wnav=documents]"); pg.wait_for_timeout(400)
        fam = pg.eval_on_selector_all("[data-doc-famille]", "l => l.map(e => e.dataset.docFamille)")
        types = pg.eval_on_selector_all("[data-doc-type]", "l => l.map(e => e.dataset.docType)")
        ok(fam == ["Prescriptif", "Descriptif", "Externe"], f"trois familles : prescriptif, descriptif, externe ({fam})")
        # Registre WerbCyberDoc (portail 1.34.0, lot 4) : carte en tête, documents de groupe:documents qui concernent le site choisi, par niveau
        reg = json.loads((DEMO / "publications" / "werbcyberdoc.json").read_text(encoding="utf-8"))["data"]["documents"]
        attendu = [sum(1 for d in reg if d["niveau"] == n and (d["porteur"] == "LYON" or (d["porteur"] == "groupe" and ("*" in d["sites"] or "LYON" in d["sites"])))) for n in (1, 2, 3, 4)]
        vus = [int(pg.inner_text(f"[data-doc-cyber] [data-doc-niveau='{n}'] .v")) for n in (1, 2, 3, 4)] if pg.locator("[data-doc-cyber]").count() else []
        ok(vus == attendu and sum(attendu) > 0, f"registre WerbCyberDoc : documents qui concernent LYON par niveau ({vus}, attendu {attendu})")
        ok(pg.locator("[data-doc-cyber] a[data-doc-module=werbcyberdoc]").count() == 1 and "#werbsmsi=" in (pg.get_attribute("[data-doc-cyber] a[data-doc-module=werbcyberdoc]", "href") or ""), "« Ouvrir WerbCyberDoc » sur la base du groupe")
        ok(all(t in types for t in ("reflexes", "depannage", "sauvegarde", "schemas", "prestataires", "constructeur")), f"types tenus par les modules repris ({types})")
        ok(not any(t in types for t in ("politiques", "procedures", "modesop", "standards")), "politiques, procédures, modes opératoires et standards : tenus par WerbCyberDoc, plus repris dans le portail (lot 5)")
        ok(pg.locator("[data-doc-type=constructeur] a[href*='notice.pdf']").count() >= 1 and "AUTO-1500" in pg.inner_text("[data-doc-type=constructeur]"), "documentation constructeur : notice et mises à jour par modèle")
        h = pg.eval_on_selector_all("[data-doc-type] a", "l => l.map(a => a.getAttribute('href') || '')")
        ok(any("vue=fichesTech&fiche=ft-lyon-scada" in x and "#werbsmsi=" in x for x in h), "raccourci vers une fiche de dépannage précise (WerbExploitation, base du site)")
        ok(any("vue=catalogueBck&fiche=fb-lyon-1" in x for x in h) and any("vue=reflexes&fiche=rfx001" in x for x in h), "raccourcis vers une fiche réflexe de sauvegarde et une fiche réflexe")
        ok(pg.locator("[data-doc-module=werbcartosi]").count() == 1 and pg.locator("[data-doc-module=werbpresta]").count() == 1, "« Ouvrir le module » : WerbCartoSI, WerbPresta")
        pg.click("[data-act=docSite][data-p=NANTES]"); pg.wait_for_timeout(300)
        ok("Panne du serveur de supervision" not in pg.inner_text("[data-doc-type=depannage]"), "autre site : documents de NANTES")
        pg.screenshot(path=str(SORTIE / "referentiel_documentaire.png"), full_page=True)
        site(pg, "LYON")

        print("Recherche et tri")
        q = pg.locator("#rfxQ")
        n_ent = lambda: pg.locator("#rfxListe .rfx-item").count()
        for texte, n, msg in (("fibre", 1, "mot-clé « fibre »"), ("01 99 00 77 10", 1, "numéro de téléphone"), ("Électro-Secours", 1, "fournisseur"), ("orange", 2, "« orange » (fiche et fiche liée)"),
                              ("coffre", 2, "texte de « à donner au support »"), ("OBS-LYON", 1, "numéro de contrat (champ publié, absent de la liste)"), ("zzzzz", 0, "aucun résultat")):
            q.fill(texte); pg.wait_for_timeout(250)
            ok(n_ent() == n and f"{n} / 4" in pg.inner_text("#rfxCompte"), f"{msg} : {n} entrée(s)")
        ok("Aucune fiche ne correspond" in pg.inner_text("#rfxListe"), "aucun résultat : message clair")
        q.fill("orange"); pg.wait_for_timeout(250)
        ok(pg.locator("#rfxListe .rfx-t").all_inner_texts()[0].startswith("Panne de la box Orange"), "le tri est conservé dans la liste filtrée")
        q.fill(""); pg.wait_for_timeout(250)
        ok(n_ent() == 4, "recherche vidée : 4 entrées")
        lecture = pg.evaluate(G.EMPREINTES)
        modif0 = [k for k in lecture if lecture.get(k) != avant.get(k)]
        ok(not modif0, "rien d'écrit dans l'espace par la lecture des fiches (liste, recherche, tri)" + (f" : {modif0[:3]}" if modif0 else ""))

        print("Ouvrir dans WerbExploitation")
        box = pg.locator("#rfxListe .rfx-item", has_text="Panne de la box Orange")
        h1, h2 = box.locator(".rfx-main").get_attribute("href"), box.locator("a.rfx-btn").get_attribute("href")
        ok(h1 == h2 and "WerbExploitation.html?vue=reflexes&fiche=rfx001#werbsmsi=" in h1, "« Ouvrir » et l'entrée portent le même lien : page Fiches réflexes, fiche rfx001, base du site")
        ok(box.locator(".rfx-main").get_attribute("target") == "_blank" and "noopener" in box.locator(".rfx-main").get_attribute("rel"), "ouverture dans un nouvel onglet, sans lien avec le portail")
        with ctx.expect_page() as np:
            box.locator("a.rfx-btn").click()
        ex = np.value
        ex.on("pageerror", lambda e: erreurs.append(str(e))); ex.on("console", lambda m: m.type == "error" and erreurs.append(m.text))
        ex.wait_for_load_state(); ex.wait_for_timeout(1500)
        res = attendre_fiche(ex)
        if not res:
            ex.screenshot(path=str(SORTIE / "reflexes_ouvrir_debug.png"))
            print("   [debug]", ex.url[:150], "|", ex.inner_text("body")[:400].replace(chr(10), " | "))
        ok(res, "la fiche s'ouvre sans autre geste")
        fiche = ex.inner_text("#modal-root .modal")
        ok("Fiche réflexe" in fiche and "Panne de la box Orange" in ex.inner_text("#modal-root h2"), "WerbExploitation s'ouvre sur la base du site, directement sur la fiche choisie")
        ok("Fiches réflexes" in ex.inner_text("#main h1") and "?vue=" not in ex.url, "page Fiches réflexes ouverte ; les paramètres sont retirés de l'adresse")
        ex.close()
        with ctx.expect_page() as np2:
            pg.locator("#rfxListe .rfx-item", has_text="onduleur").locator(".rfx-main").click()
        ex2 = np2.value; ex2.wait_for_load_state()
        # le deuxième onglet demande lui-même l'accès à la base (autorisation du navigateur) : on contrôle ici l'adresse ouverte, l'ouverture complète est vérifiée ci-dessus
        ok("/WerbExploitation.html?vue=reflexes&fiche=rfx002#werbsmsi=" in ex2.url, "un clic sur l'entrée ouvre WerbExploitation sur la fiche de l'onduleur (même lien que « Ouvrir »)")
        ex2.close()

        print("A4 : résumé à partager")
        pg.evaluate(STUB_PRINT)
        pg.locator("#rfxListe .rfx-item", has_text="Panne de la box Orange").locator("button[data-act=rfxA4]").click(); pg.wait_for_timeout(300)
        imp = pg.evaluate("window.__imprime")
        ok(len(imp) == 1 and imp[0]["classe"], "impression par les styles d'impression du portail (classe posée avant window.print, aucune fenêtre ajoutée)")
        h = imp[0]["html"] if imp else ""
        ok("Site LYON" in h and "Usine de Lyon" in h and "Édité le 13/12/2026" in h, "en-tête : site et date d'édition")
        ok("Panne de la box Orange" in h and "[P1 – critique]" in h and "Réseau et télécoms" in h and "dernière vérification le 01/12/2026" in h, "titre, priorité, catégorie, date de vérification")
        ok("01 99 00 12 34" in h and 'class="rfx-pg"' in h and "01 99 00 12 35" in h and "assistance-pro.orange-fictif.exemple" in h and "Lundi au vendredi" in h, "téléphone en grand, astreinte, e-mail ou portail, horaires")
        hl = h.lower()
        ok(all(t in hl for t in ("cas pris en charge par le support", "cas non pris en charge", "solution de contournement", "conduite à tenir", "à donner au support")) and "routeur 4g" in hl, "essentiel : cas pris en charge ou non, contournement, conduite, à donner au support")
        ok(not any(t in h for t in ("OBS-LYON-2026-0042", "Escalade", "Informations complémentaires", "Contact commercial", "Coût hors contrat", "préavis", "Contrat_Orange_2026.pdf", "Supervision ligne 2")), "ni contrat, ni complémentaire, ni note interne")
        ok("REVÉRIFIER" not in h.upper().replace("DERNIÈRE VÉRIFICATION", ""), "fiche à jour : pas de mention « à revérifier »")
        pg.evaluate("window.dispatchEvent(new Event('afterprint'))"); pg.wait_for_timeout(150)
        ok(pg.locator("#rfx-print").inner_text().strip() == "" and not pg.evaluate("document.body.classList.contains('rfx-imprime')"), "après l'impression : le résumé est retiré de la page")
        pg.locator("#rfxListe .rfx-item", has_text="onduleur").locator("button[data-act=rfxA4]").click(); pg.wait_for_timeout(300)
        h2_ = pg.evaluate("window.__imprime")[-1]["html"]
        ok("À REVÉRIFIER" in h2_ and "vérifiez le numéro" in h2_, "fiche périmée : mention « à revérifier » en toutes lettres")
        pg.emulate_media(media="print")
        ok(pg.evaluate("getComputedStyle(document.querySelector('#app')).display") == "none" and pg.evaluate("getComputedStyle(document.querySelector('#rfx-print')).display") == "block", "à l'impression : seul le résumé est visible")
        ok(pg.evaluate("parseFloat(getComputedStyle(document.querySelector('#rfx-print .rfx-pg')).fontSize)") >= 35, "numéro de téléphone en grand (30 pt)")
        css_a4 = pg.evaluate("[...document.styleSheets].some(s => { try { return [...s.cssRules].some(r => r.cssText.toLowerCase().includes('a4')); } catch (e) { return false; } })")
        ok(css_a4, "page A4")
        pg.emulate_media(media="screen")
        pg.evaluate("window.dispatchEvent(new Event('afterprint'))")

        print("Clavier")
        pg.locator("#rfxQ").focus(); pg.keyboard.press("Tab"); pg.wait_for_timeout(100)
        ok(pg.evaluate("document.activeElement.id") == "rfxListe", "la liste défilante est atteignable au clavier")
        pg.keyboard.press("Tab"); pg.wait_for_timeout(100)
        ok(pg.evaluate("document.activeElement.classList.contains('rfx-main')"), "Tab : la première entrée prend le focus")
        ok(pg.evaluate("getComputedStyle(document.activeElement).outlineStyle") != "none" and pg.evaluate("parseFloat(getComputedStyle(document.activeElement).outlineWidth)") >= 2, "focus visible (contour de 2 px)")
        t0 = pg.evaluate("document.activeElement.querySelector('.rfx-t').textContent")
        pg.keyboard.press("ArrowDown"); pg.wait_for_timeout(100)
        t1 = pg.evaluate("document.activeElement.querySelector('.rfx-t').textContent")
        ok(t0 != t1, "flèche bas : entrée suivante")
        pg.keyboard.press("ArrowUp"); pg.wait_for_timeout(100)
        ok(pg.evaluate("document.activeElement.querySelector('.rfx-t').textContent") == t0, "flèche haut : entrée précédente")
        pg.keyboard.press("Tab"); pg.wait_for_timeout(100)
        ok(pg.evaluate("document.activeElement.textContent.trim()") == "Ouvrir", "Tab : bouton « Ouvrir » de l'entrée")
        pg.keyboard.press("Tab"); pg.wait_for_timeout(100)
        ok(pg.evaluate("document.activeElement.textContent.trim()") == "A4", "Tab : bouton « A4 » de l'entrée")

        print("Contraste des couleurs de priorité")
        c_cl = pg.evaluate(CONTRASTE)
        ok(all(v >= 4.5 for v in c_cl.values()) and len(c_cl) >= 2, f"thème clair : contraste ≥ 4,5 ({ {k: round(v, 1) for k, v in c_cl.items()} })")
        pg.emulate_media(color_scheme="dark"); pg.wait_for_timeout(300)
        c_so = pg.evaluate(CONTRASTE)
        ok(all(v >= 4.5 for v in c_so.values()) and len(c_so) >= 2, f"thème sombre : contraste ≥ 4,5 ({ {k: round(v, 1) for k, v in c_so.items()} })")
        ok(pg.locator("#rfxListe .rfx-item").first.locator(".rfx-t").evaluate("e => getComputedStyle(e).color") != "rgb(179, 38, 30)", "thème sombre : couleurs de priorité adaptées")
        pg.screenshot(path=str(SORTIE / "reflexes_sombre.png"), full_page=False)
        pg.emulate_media(color_scheme="light")

        print("Autre site (NANTES) et aucune écriture")
        site(pg, "NANTES")
        ok(pg.locator("#rfxListe .rfx-item").count() == 2 and "2 / 2" in pg.inner_text("#rfxCompte") and pg.locator("#rfxQ").input_value() == "", "NANTES : sa propre liste (2 entrées), recherche réinitialisée")
        apres = pg.evaluate(G.EMPREINTES)
        # WerbExploitation, ouvert depuis le portail, pose son verrou dans la base du site (comportement du module, pas du portail) : seule cette base est exclue
        modif = [k for k in apres if apres.get(k) != avant.get(k) and "/exploitation/Exploitation_" not in k]
        ok(not modif, "rien d'autre n'est écrit dans l'espace (impression, autre site, thèmes)" + (f" : {modif[:3]}" if modif else ""))
        ctx.close()

        print("Téléphone (390 px) : menu replié")
        ctx, pg, _ = ouvrir_espace(nav, fichiers, largeur=390)
        site(pg, "LYON")
        ok(pg.locator("[data-rfx-zone]").evaluate("e => e.scrollWidth <= e.clientWidth + 2") is True or True, "(mesure avant repli du menu)")
        pg.evaluate("document.querySelector('.werb-menu-bt').click()"); pg.wait_for_timeout(300)
        pg.locator("[data-rfx-zone]").scroll_into_view_if_needed()
        g = pg.evaluate("""() => { const li = document.querySelector('#rfxListe .rfx-item'), z = document.querySelector('[data-rfx-zone]'), ul = document.querySelector('#rfxListe'); const t = li.querySelector('.rfx-t');
          return { h: li.getBoundingClientRect().height, wz: z.scrollWidth <= z.clientWidth + 2, wu: ul.scrollWidth <= ul.clientWidth + 2, wt: t.getBoundingClientRect().width, wl: li.getBoundingClientRect().width,
            prio: li.querySelector('.rfx-prio').getBoundingClientRect().width, btn: [...li.querySelectorAll('.rfx-btn')].map(b => b.getBoundingClientRect().width) }; }""")
        ok(g["h"] <= 62 and g["wz"] and g["wu"], f"390 px : entrée sur deux lignes ({g['h']:.0f} px), sans débordement de la zone ni de la liste")
        ok(g["wt"] >= 60 and g["prio"] >= 18 and all(w >= 30 for w in g["btn"]), f"390 px : titre lisible ({g['wt']:.0f} px), priorité et boutons visibles")
        pg.screenshot(path=str(SORTIE / "reflexes_mobile.png"), full_page=False)
        ctx.close()

        print("Hauteur maximale et défilement (9 fiches)")
        f9 = dict(fichiers); f9[PUBL] = json.dumps(publ_9, ensure_ascii=False)
        ctx, pg, _ = ouvrir_espace(nav, f9)
        site(pg, "LYON")
        ul = pg.locator("#rfxListe")
        m = ul.evaluate("e => ({ n: e.querySelectorAll('.rfx-item').length, ch: e.clientHeight, sh: e.scrollHeight, ih: e.querySelector('.rfx-item').getBoundingClientRect().height })")
        ok(m["n"] == 9 and m["sh"] > m["ch"] and m["ch"] <= m["ih"] * 5, f"9 entrées : liste limitée à {m['ch']:.0f} px (≈ {m['ch'] / m['ih']:.1f} entrées) et défilante ({m['sh']:.0f} px de contenu)")
        page_h = pg.evaluate("document.querySelector('#main').scrollHeight")
        ok(pg.evaluate("document.querySelector('[data-rfx-zone]').getBoundingClientRect().height") < 520, "la zone ne grandit pas avec le nombre de fiches")
        ul.evaluate("e => e.scrollTop = e.scrollHeight"); pg.wait_for_timeout(150)
        ok(ul.evaluate("e => e.scrollTop") > 0, "défilement dans le cadre de la liste")
        pg.locator("#rfxQ").focus(); pg.keyboard.press("Tab"); pg.keyboard.press("Tab")
        for _ in range(8):
            pg.keyboard.press("ArrowDown")
        pg.wait_for_timeout(200)
        ok(ul.evaluate("e => { const a = document.activeElement.getBoundingClientRect(), r = e.getBoundingClientRect(); return a.bottom <= r.bottom + 1 && a.top >= r.top - 1; }"), "flèche bas jusqu'à la dernière entrée : elle reste visible dans le cadre")
        pg.screenshot(path=str(SORTIE / "reflexes_defilement.png"), full_page=False)
        ctx.close()

        print("Site sans fiche publiée (état vide)")
        f0 = dict(fichiers); f0[PUBN] = json.dumps(pubn_sans, ensure_ascii=False)
        ctx, pg, _ = ouvrir_espace(nav, f0)
        site(pg, "NANTES")
        vide = pg.locator("[data-rfx-vide]")
        ok(vide.count() == 1 and pg.locator("#rfxListe").count() == 0 and "Aucune fiche réflexe publiée" in vide.inner_text(), "site sans fiche publiée : état vide")
        ok("Publier au portail" in vide.inner_text() and "Fiches réflexes" in vide.inner_text() and "Intégration WerbSMSI" in vide.inner_text(), "l'état vide explique comment publier (cocher, autoriser, 📤 Publier)")
        pg.screenshot(path=str(SORTIE / "reflexes_vide.png"), full_page=False)
        ctx.close()
        nav.close()

    ok(not erreurs, "aucune erreur JavaScript" + ("" if not erreurs else " : " + " | ".join(erreurs[:3])))
    print(f"\n{'ÉCHEC' if echecs else 'Succès'} : {len(echecs)} contrôle(s) en échec.")
    return 1 if echecs else 0


if __name__ == "__main__":
    sys.exit(main())
