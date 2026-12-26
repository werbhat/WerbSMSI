# -*- coding: utf-8 -*-
# WerbSMSI – Développé par @WerbHat
"""Page « Dépendances » du portail (1.41.0, Pilotage et audit) dans Microsoft Edge (Playwright pour Python).

    python portail/tests/test_dependances.py [--visible]

Contrôles : site sans lien publié expliqué ; deux dessins, un seul affiché ; élément choisi gardé en changeant de dessin et après un passage
par une autre page ; impact transitif, criticité héritée, redondance dans une même baie ; dépliage, filtres, clavier ; thème sombre ; largeur
mobile ; droits du compte ; vue Échanges (VLAN, passerelles, flux et protocoles, à vérifier, extérieur) sur la démonstration et sur une
grande base ; rien n'est écrit dans l'espace ; aucune erreur JavaScript.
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

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

SIMULATION = """window.showDirectoryPicker = async () => (await navigator.storage.getDirectory()).getDirectoryHandle("SMSI", { create: true });"""
ECRIRE = """async ([chemin, b64]) => {
  let d = await navigator.storage.getDirectory();
  const parts = chemin.split("/"); const nom = parts.pop();
  for (const p of parts) d = await d.getDirectoryHandle(p, { create: true });
  const w = await (await d.getFileHandle(nom, { create: true })).createWritable(); await w.write(Uint8Array.from(atob(b64), c => c.charCodeAt(0))); await w.close();
}"""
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
    ap.add_argument("--captures", default="", help="dossier où enregistrer des captures")
    a = ap.parse_args()
    echecs, erreurs, a_voir = [], [], ["LYON"]              # tech.demo : LYON seul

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
        for f in DEMO.rglob("*"):
            if f.is_file():
                pg.evaluate(ECRIRE, [f"SMSI/{f.relative_to(DEMO).as_posix()}", base64.b64encode(f.read_bytes()).decode()])
        comptes = json.loads((DEMO / "werbsmsi.comptes.json").read_text(encoding="utf-8"))   # copie d'essai : tech.demo ne voit plus que LYON
        next(c for c in comptes["data"]["comptes"] if c["login"] == "tech.demo")["droits"].pop("NANTES")
        pg.evaluate(ECRIRE, ["SMSI/werbsmsi.comptes.json", base64.b64encode(json.dumps(comptes, ensure_ascii=False).encode()).decode()])
        pg.click("#sidebar [data-wnav=accueil]"); pg.wait_for_timeout(200)
        pg.click("[data-act=espace] >> nth=0"); connecter(pg); pg.wait_for_timeout(1500)
        avant = pg.evaluate(LISTER)
        aller = lambda v: (pg.evaluate("v => document.querySelector(`#sidebar [data-wnav=${v}]`).click()", v), pg.wait_for_timeout(400))
        noeud = lambda k: pg.locator(f'[data-dep-n="{k}"]')
        CY = "document.querySelector('.dep-cy')._cyreg.cy"
        captures = Path(a.captures) if a.captures else None

        def partir(t):
            pg.click("[data-dep-depart]"); pg.keyboard.type(t); pg.wait_for_timeout(100); pg.keyboard.press("Enter"); pg.wait_for_timeout(200)

        print("Colonnes")
        aller("dependances"); pg.click("[data-dep-site=LYON]"); pg.wait_for_timeout(300)
        ok(pg.locator(".dep-col svg").is_visible() and not pg.locator(".dep-cy").is_visible(), "colonnes par défaut, exploration libre masquée")
        ok(pg.locator(".nd.sel").count() == 1, "un SI est choisi au départ")
        partir("baie-01")
        ok(pg.get_attribute("[data-dep-impacte]", "data-dep-impacte") == "10", "panne de BAIE-01 : 10 éléments touchés")
        n = pg.locator(".nd").count(); pg.click("[data-dep-impact]"); pg.wait_for_timeout(200)
        ok(pg.locator(".nd").count() > n and pg.locator(".nd.haut").count() == 10 and not pg.locator("[data-dep-impact]").count(), "tout l'impact affiché en rouge")
        ok(pg.evaluate("() => { const z = document.querySelector('.dep-col').getBoundingClientRect(), n = document.querySelector('.nd.sel').getBoundingClientRect(); return n.left >= z.left && n.right <= z.right + 1; }"), "élément choisi visible dans le cadre")
        if captures: pg.screenshot(path=str(captures / "dep1.png"))
        noeud("a:HYP_OT01").click(); pg.wait_for_timeout(200)
        d = pg.inner_text(".dep-detail")
        ok("criticité héritée 4" in d and "SRV_SCADA01" in d and "dans la même baie" in d, "hyperviseur : criticité héritée 4, redondance dans la même baie signalée")

        print("Exploration libre")
        pg.click("[data-dep-vue=libre]"); pg.wait_for_timeout(500)
        ok(pg.locator(".dep-cy canvas").count() > 0 and pg.locator(".dep-cy").is_visible() and not pg.locator(".dep-col").is_visible(), "un seul dessin affiché après la bascule")
        ok(pg.evaluate(CY + ".nodes('.sel').map(n => n.id())") == ["a:HYP_OT01"], "élément choisi gardé")
        if captures: pg.screenshot(path=str(captures / "dep2.png"))
        pg.evaluate("document.querySelector('.dep-cy').scrollIntoView({ block: 'center' })"); pg.wait_for_timeout(200)
        p = pg.evaluate("() => { const c = document.querySelector('.dep-cy'), r = c.getBoundingClientRect(), q = c._cyreg.cy.getElementById('c:BAIE-01').renderedPosition(); return [r.x + q.x, r.y + q.y]; }")
        pg.mouse.click(*p); pg.wait_for_timeout(400)
        ok(pg.input_value("[data-dep-depart]") == "BAIE-01", "clic sur un nœud : choisi")
        aller("accueil"); aller("dependances")
        ok(pg.locator(".dep-cy").is_visible() and pg.evaluate(CY + ".nodes('.sel').map(n => n.id())") == ["c:BAIE-01"], "retour sur la page : dessin et élément gardés")
        pg.click("[data-dep-vue=colonnes]"); pg.wait_for_timeout(200)
        ok(pg.locator(".nd.sel").get_attribute("data-dep-n") == "c:BAIE-01", "retour aux colonnes : élément gardé")

        POS = CY + ".nodes().map(n => n.id() + Math.round(n.position('x')) + ',' + Math.round(n.position('y'))).sort().join()"
        pg.click("[data-dep-vue=libre]"); pg.click("[data-dep-tout]"); pg.wait_for_timeout(300); p1 = pg.evaluate(POS)
        pg.uncheck("[data-dep-type=baie]"); pg.check("[data-dep-type=baie]"); pg.wait_for_timeout(300)
        ok(p1 == pg.evaluate(POS), "même graphe : même disposition")
        pg.click("[data-dep-vue=colonnes]")

        print("Filtres, dépliage, clavier")
        partir("hyp_ot01")
        n = pg.locator(".nd").count(); pg.locator("g[data-dep-plus]").first.click(); pg.wait_for_timeout(200)
        ok(pg.locator(".nd").count() > n, "pastille + : voisins dépliés")
        pg.click("[data-dep-tout]"); pg.wait_for_timeout(200); tous = pg.locator(".nd").count()
        pg.select_option("[data-dep-crit]", "4"); pg.wait_for_timeout(200); crit = pg.locator(".nd").count()
        pg.uncheck("[data-dep-type=baie]"); pg.wait_for_timeout(200)
        ok(tous > crit > pg.locator(".nd").count() and noeud("c:BAIE-01").count() == 0, "filtres par criticité et par type")
        pg.check("[data-dep-type=baie]"); pg.select_option("[data-dep-crit]", "0"); pg.wait_for_timeout(200)
        noeud("a:SRV_SCADA01").focus(); pg.keyboard.press("Enter"); pg.wait_for_timeout(200)
        ok(pg.locator(".nd.sel").get_attribute("data-dep-n") == "a:SRV_SCADA01", "choix au clavier")

        print("Partir de : grande base (200 actifs, 60 baies, 50 hyperviseurs, 40 SI)")
        pg.evaluate("""() => { const z = (n, l) => String(n).padStart(l, "0"), baie = i => "BAIE-" + z(i % 60 + 1, 2), hote = i => "HYP_" + z(i % 50 + 1, 2);
          const actifs = [...Array(200)].map((_, i) => ({ id: "SRV_" + z(i + 1, 3), libelle: i === 149 ? "Contrôleur qualité" : "Serveur " + (i + 1), type: "Serveur", hote: i < 100 ? hote(i) : "", coffret: baie(i), vlans: [String(10 + Math.floor(i / 5))] }))
            .concat([...Array(50)].map((_, i) => ({ id: "HYP_" + z(i + 1, 2), libelle: "Hyperviseur " + (i + 1), type: "Hyperviseur", coffret: baie(i) })), [{ id: "FW_1", libelle: "Pare-feu usine", type: "Pare-feu" }, { id: "FW_2", libelle: "Pare-feu bureaux", type: "Pare-feu" }]);
          const vlans = [...Array(40)].map((_, i) => ({ id: String(10 + i), vlan: String(10 + i), nom: "VL_" + (10 + i), reseau: "RES_" + (10 + i), zone: i < 30 ? "Z-OT" : "Z-IT", passerelles: [i < 30 ? "FW_1" : "FW_2"] }));
          const flux = [...Array(39)].map((_, i) => ({ id: "FX-" + i, src: "SRV_" + z(i * 5 + 1, 3), dst: i === 7 ? "RES_30" : "SRV_" + z((i + 1) * 5 + 1, 3), proto: "tcp", port: ["502", "443,3389", "4840", "9100"][i % 4], action: "autorise", fw: i < 30 ? "FW_1" : "" }))
            .concat([{ id: "FX-REFUS", src: "any", dst: "SRV_001", proto: "any", port: "any", action: "refus", fw: "FW_1" }]);
          const echanges = [{ id: "E1", si: "Système 1", correspondant: "Mainteneur", typeCorrespondant: "Fournisseur", sens: "Les deux", protocole: "RDP", chiffre: true }];
          const si = [...Array(40)].map((_, i) => ({ id: "SI-" + z(i + 1, 2), nom: "Système " + (i + 1), d: i % 4 + 1, i: 1, c: 1, vlans: [String(10 + i)], actifs: [0, 1, 2, 3, 4].map(k => "SRV_" + z(i * 5 + k + 1, 3)) }));
          const d = document.createElement("div"); d.id = "dep-grand"; d.style.cssText = "position:fixed;inset:0;overflow:auto;z-index:500;background:var(--card);padding:16px"; document.body.appendChild(d);
          window.__g = WerbDependances.monter(d, { esc: t => String(t).replace(/[&<>"]/g, c => "&#" + c.charCodeAt(0) + ";"), date: x => x, surSite: () => {} }); window.__g.charger("GRAND", ["GRAND"], { objets: { actifs, si, vlans, flux, echanges }, fichiers: [] }); }""")
        g = pg.locator("#dep-grand"); c = g.locator("[data-dep-depart]"); ops = g.locator("[data-dep-op]"); sel = lambda: pg.evaluate("window.__g.etat().sel")
        c.click(); pg.wait_for_timeout(150)
        fams = g.locator("[data-dep-fam]").all_inner_texts()
        ok("Tout 352" in fams and "Baies et coffrets 60" in fams and "Hyperviseurs 50" in fams, f"liste au clic, familles comptées ({fams})")
        ok(ops.count() <= 100 and g.locator("[data-dep-op^='c:']").count() > 5 and g.locator("[data-dep-reste]").count() == 1, "liste courte, chaque famille représentée, reste annoncé")
        if captures: pg.screenshot(path=str(captures / "dep5.png"))
        g.locator("[data-dep-fam=baie]").click(); pg.wait_for_timeout(100)
        ok(ops.count() == 60 and c.evaluate("e => e === document.activeElement"), "famille Baies : les 60 baies, le champ garde la main")
        pg.keyboard.type("42"); pg.wait_for_timeout(100)
        ok(ops.count() == 1 and "BAIE-42" in ops.first.inner_text(), "filtre à la frappe dans la famille")
        ops.first.click(); pg.wait_for_timeout(200)
        ok(sel() == "c:BAIE-42" and c.input_value() == "BAIE-42" and not g.locator(".dep-pop").is_visible(), "choix au clic, liste refermée")
        c.click(); g.locator("[data-dep-fam='']").click(); pg.keyboard.type("controleur QUAL"); pg.wait_for_timeout(100)
        ok(ops.count() == 1 and "SRV_150" in ops.first.inner_text(), "recherche par libellé, sans accent ni casse")
        if captures: pg.screenshot(path=str(captures / "dep6.png"))
        pg.keyboard.press("Escape"); ok(c.input_value() == "BAIE-42" and sel() == "c:BAIE-42", "Échap : choix précédent gardé")
        pg.keyboard.press("ArrowDown"); pg.keyboard.type("hyp_0"); pg.keyboard.press("ArrowDown"); pg.keyboard.press("Enter"); pg.wait_for_timeout(200)
        ok(sel().startswith("a:HYP_0"), "flèches et Entrée")
        c.click(); pg.keyboard.press("Escape"); c.click(); pg.keyboard.type("zzz"); pg.wait_for_timeout(100); av = sel(); pg.keyboard.press("Enter")
        ok(g.locator("[data-dep-rien]").count() == 1 and sel() == av, "texte inconnu : message, rien ne change")
        pg.keyboard.press("Escape")

        print("Échanges : grande base (40 VLAN, 39 flux)")
        g.locator("[data-dep-mode=echanges]").click(); pg.wait_for_timeout(300)
        choisir = lambda t: (c.click(), pg.keyboard.type(t), pg.wait_for_timeout(100), pg.keyboard.press("Enter"), pg.wait_for_timeout(300))
        choisir("fw_1"); G = lambda s: g.locator(s)
        ok(sel() == "a:FW_1" and G("[data-dep-n^='v:']").count() == 30 and G("[data-dep-sis]").get_attribute("data-dep-sis") == "30", "pare-feu : ses 30 VLAN et les 30 systèmes raccordés")
        ok(G("[data-dep-nbflux]").get_attribute("data-dep-nbflux") == "30" and G("path.li.flux").count() >= 25 and G("tr[data-dep-f=FX-REFUS]").count() == 0, "ses 30 flux autorisés, de système à système ; refus non montré")
        ok("Modbus 502" in g.inner_text() and "HTTPS 443, RDP 3389" in g.inner_text() and "tcp 9100" in g.inner_text(), "protocoles nommés, port toujours affiché")
        if captures: G(".dep-col").scroll_into_view_if_needed(); pg.screenshot(path=str(captures / "ech3.png"))
        choisir("système 1"); d = G(".dep-detail").inner_text()
        ok(sel() == "s:SI-01" and "FW_1" in d and "Mainteneur" in G(".dep-tab").inner_text() and G("[data-dep-n='s:SI-02']").count() == 1 and G("[data-dep-n='x:MAINTENEUR']").count() == 1, "système : son pare-feu, le système avec qui il échange, son partenaire extérieur")
        G("[data-dep-proto]").select_option("RDP"); pg.wait_for_timeout(150)
        ok(G("path.li.flux").count() == 1 and G("tr[data-dep-f]").count() == 1, "filtre par protocole : dessin et tableau")
        G("[data-dep-proto]").select_option(""); choisir("fw_2")
        G("[data-dep-proto]").select_option("!") if G("[data-dep-proto] option[value='!']").count() else None
        ok(G("[data-dep-sis]").get_attribute("data-dep-sis") == "10", "second pare-feu : ses 10 systèmes, sans ceux du premier")
        pg.evaluate("document.querySelector('#dep-grand').remove()")

        print("Échanges : démonstration, LYON")
        pg.click("[data-dep-mode=echanges]"); pg.wait_for_timeout(300)
        ok(pg.locator(".nd.sel").get_attribute("data-dep-n") == "a:SRV_SCADA01", "élément choisi gardé en changeant de vue")
        partir("fw_ot01"); d = pg.inner_text(".dep-detail")
        ok(pg.locator("[data-dep-n^='v:']").count() == 4 and noeud("s:SI-SUPERVISION").count() == 1 and "Internet usine" in d and "Supervision ligne 2" in d, "FW_OT01 : 4 VLAN, système raccordé, accès du site")
        d = pg.inner_text(".dep-tab")
        ok("Modbus 502" in d and "S7 102" in d and pg.locator("tr[data-dep-f]").count() == 2, "FW_OT01 : protocoles Modbus et S7 autorisés")
        ok("pas la configuration réelle" in pg.inner_text("[data-dep-limite]"), "limite écrite : flux déclarés")
        ok(pg.evaluate("() => { const z = document.querySelector('.dep-col'); return z.scrollWidth - z.clientWidth; }") <= 1, "les cinq colonnes et les protocoles tiennent dans la largeur (1 280 px)")
        if captures: pg.screenshot(path=str(captures / "ech1.png"), full_page=True)
        pg.select_option("[data-dep-proto]", "!"); partir("api_l2_01"); d = pg.inner_text(".dep-tab")
        ok("sans pare-feu renseigné" in d and "ouvert à tous les ports" in d and pg.locator("path.li.alerte").count() == 1, "FX-004 à vérifier : zone à zone sans pare-feu, tous ports")
        pg.select_option("[data-dep-proto]", ""); pg.click("[data-dep-vue=libre]"); partir("fw_ot01"); pg.wait_for_timeout(300)
        ok(pg.evaluate(CY + ".edges('.flux').map(e => e.data('l')).join()").count("502") == 1, "exploration libre : protocole sur le lien")
        if captures: pg.screenshot(path=str(captures / "ech2.png"), full_page=True)
        pg.click("[data-dep-mode=panne]"); pg.wait_for_timeout(300)
        ok(pg.locator("[data-dep-impacte]").count() == 1 and pg.locator("[data-dep-proto]").count() == 0 and pg.evaluate(CY + ".edges('.flux').length") == 0, "retour aux dépendances : aucun flux mêlé à l'impact")
        pg.click("[data-dep-vue=colonnes]"); partir("srv_scada01")

        print("Thème sombre, mobile")
        pg.click("[data-dep-vue=libre]"); pg.wait_for_timeout(300)
        clair = pg.evaluate(CY + ".nodes()[0].style('color')")
        pg.click("button.werb-theme"); pg.click("button.werb-theme"); pg.wait_for_timeout(500)   # clair, puis sombre
        ok(pg.evaluate(CY + ".nodes()[0].style('color')") != clair and pg.evaluate(CY + ".nodes('.sel').map(n => n.id())") == ["a:SRV_SCADA01"], "thème basculé : textes du dessin libre recolorés, élément gardé")
        if captures: pg.screenshot(path=str(captures / "dep3.png"))
        pg.click("[data-dep-vue=colonnes]"); pg.set_viewport_size({"width": 420, "height": 800}); pg.wait_for_timeout(300)
        ok(pg.evaluate("document.querySelector('.dep').scrollWidth - document.querySelector('.dep').clientWidth") <= 1, "largeur mobile : pas de débordement")
        if captures: pg.screenshot(path=str(captures / "dep4.png"))
        pg.set_viewport_size({"width": 1280, "height": 800})

        print("Site sans lien, droits")
        pg.click("[data-dep-site=NANTES]"); pg.wait_for_timeout(300)
        ok("NANTES" in pg.inner_text(".dep") and (pg.locator("[data-dep-vide]").count() == 1 or pg.locator(".nd").count() > 0), "NANTES : message ou graphe, " + pg.inner_text(".dep")[:160].replace("\n", " "))
        ok(pg.evaluate(LISTER) == avant, "aucun fichier écrit dans l'espace")
        connecter(pg, "tech.demo", "Demo-Tech-2026"); pg.wait_for_timeout(800)
        vus = pg.evaluate("() => { const b = document.querySelector('#sidebar [data-wnav=dependances]'); if (!b) return null; b.click(); return [...document.querySelectorAll('[data-dep-site]')].map(x => x.dataset.depSite); }")
        ok(vus == a_voir, f"compte limité : sites proposés {vus}")
        ctx.close()
    srv.shutdown()
    ok(not erreurs, "aucune erreur JavaScript" + (f" : {erreurs}" if erreurs else ""))
    print(f"\n{'ÉCHEC' if echecs else 'Succès'} : {len(echecs)} contrôle(s) en échec.")
    return 1 if echecs else 0


if __name__ == "__main__":
    sys.exit(main())
