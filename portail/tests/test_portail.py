# -*- coding: utf-8 -*-
# WerbSMSI – Développé par @WerbHat
"""Test du portail WerbSMSI dans Microsoft Edge (Playwright pour Python, Edge installé).

    pip install playwright
    python portail/tests/test_portail.py [--visible]

L'espace fictif demo/SMSI_GROUPE_DEMO et les paquets publiés sont copiés dans le système de fichiers
privé du navigateur de test (OPFS), qui remplace les sélecteurs de dossier. Profil temporaire, supprimé à la fin."""
import argparse
import os
import functools
import hashlib
import http.server
import json
import sys
import tempfile
import threading
import urllib.parse
from pathlib import Path

from playwright.sync_api import sync_playwright

RACINE = Path(__file__).resolve().parents[2]
DEMO = RACINE / "demo" / "SMSI_GROUPE_DEMO"
REGISTRE = json.loads((RACINE / "registre_modules.json").read_text(encoding="utf-8"))
PUBLIES = [m for m in REGISTRE["modules"] if m.get("etat") == "publie"]
LIVRABLES = [f"{m['chemin']}/{json.loads((RACINE / m['chemin'] / 'module.json').read_text(encoding='utf-8'))['entree']}" for m in PUBLIES]

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

# Dossier « SMSI » pour l'espace, dossier « CODE » pour la vérification des modules (ouverte en lecture).
SIMULATION = """
window.showDirectoryPicker = async o => (await navigator.storage.getDirectory()).getDirectoryHandle(o && o.mode === "read" ? "CODE" : "SMSI", { create: true });
"""
ECRIRE = """async ([chemin, texte]) => {
  let d = await navigator.storage.getDirectory();
  const parts = chemin.split("/"); const nom = parts.pop();
  for (const p of parts) d = await d.getDirectoryHandle(p, { create: true });
  const w = await (await d.getFileHandle(nom, { create: true })).createWritable(); await w.write(texte); await w.close();
}"""
LIRE = """async chemin => { let d = await navigator.storage.getDirectory();
  const parts = chemin.split("/"); const nom = parts.pop(); for (const p of parts) d = await d.getDirectoryHandle(p);
  return (await (await d.getFileHandle(nom)).getFile()).text(); }"""
DOSSIER = """async ([chemin, action]) => {   // action : "existe", "creer" ou "supprimer"
  let d = await navigator.storage.getDirectory();
  const parts = chemin.split("/"), nom = parts.pop();
  try { for (const p of parts) d = await d.getDirectoryHandle(p, { create: action === "creer" }); } catch (e) { return false; }
  if (action === "supprimer") { await d.removeEntry(nom, { recursive: true }); return true; }
  try { await d.getDirectoryHandle(nom, { create: action === "creer" }); return true; } catch (e) { return false; }
}"""
# Dossiers de rubrique attendus par niveau : tirés du registre (charte §5.2, §5.3)
RUBS = sorted(REGISTRE["rubriques"], key=lambda r: r["ordre"])
DOSSIERS = {n: [r["id"] for r in RUBS if n in r.get("portees", ["groupe", "site"])] for n in ("groupe", "site")}
EMPREINTES = """async () => {
  const res = {};
  async function parcourir(d, chemin) {
    for await (const [nom, h] of d.entries()) {
      if (h.kind === "directory") await parcourir(h, chemin + nom + "/");
      else res[chemin + nom] = await WerbSocle.sha256(await h.getFile());
    }
  }
  await parcourir(await (await navigator.storage.getDirectory()).getDirectoryHandle("SMSI"), "");
  return res;
}"""


def capture(page, nom, el=None):
    """Capture d'écran si WERB_CAPTURES désigne un dossier (relecture visuelle)."""
    d = os.environ.get("WERB_CAPTURES")
    if d:
        (el or page).screenshot(path=str(Path(d) / f"{nom}.png"))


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



def fichiers_demo():
    """Fichiers .json de l'espace de démonstration tel que ces tests le supposent : le site NANTES y est encore vide
    (fiche sans base) pour éprouver les écarts du tableau de bord ; sa démonstration complète est contrôlée ailleurs."""
    for f in sorted(DEMO.rglob("*.json")):
        rel = f.relative_to(DEMO).as_posix()
        if rel.startswith("sites/NANTES/"):
            if rel.startswith("sites/NANTES/publications/") and f.name in ("werbebios.json", "werbiec62443.json", "werbmap.json"):
                yield rel, f.read_text(encoding="utf-8")      # publications d'origine de NANTES (risques, IEC 62443, SI)
                continue
            if rel != "sites/NANTES/werbsmsi.site.json":
                continue
            s = json.loads(f.read_text(encoding="utf-8"))
            s["data"]["bases"] = []
            s["data"]["correspondant"] = ""
            yield rel, json.dumps(s, ensure_ascii=False)
            # base présente mais non déclarée (à signaler) : enveloppe WerbMap vide
            vide = json.loads((DEMO / "sites" / "NANTES" / "inventaires" / "WerbMap_NANTES.werbmap.json").read_text(encoding="utf-8"))
            vide["data"] = {}; vide["journal"] = []; vide.pop("integrite", None)
            yield "sites/NANTES/inventaires/WerbMap_NANTES.werbmap.json", json.dumps(vide, ensure_ascii=False)
            continue
        yield rel, f.read_text(encoding="utf-8")

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--visible", action="store_true")
    a = ap.parse_args()
    ok = []

    def check(cond, msg):
        ok.append(bool(cond))
        print(("  OK     " if cond else "  ÉCHEC  ") + msg)

    srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Silencieux, directory=str(RACINE)))
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    base = f"http://127.0.0.1:{srv.server_address[1]}/"
    console, erreurs = [], []
    with tempfile.TemporaryDirectory() as profil, sync_playwright() as pw:
        ctx = pw.chromium.launch_persistent_context(profil, channel="msedge", headless=not a.visible)
        ctx.add_init_script(SIMULATION)
        page = ctx.new_page()
        page.on("console", lambda m: console.append(f"{m.type}: {m.text}"))
        page.on("pageerror", lambda e: erreurs.append(str(e)))
        ctx.on("page", lambda pg: pg.on("dialog", lambda d: d.accept()))
        page.on("dialog", lambda d: d.accept())
        page.goto(base + "portail/WerbSMSI.html")
        page.evaluate("() => { const b = document.querySelector(\"[data-act=debutComplet]\"); if (b) b.click(); }")   # accès complet (l'accueil épuré est testé dans test_debut.py)
        page.evaluate("localStorage.setItem('werb.werbmap.preference', '1')")

        print("— Accueil")
        page.wait_for_selector("h1:has-text('WerbSMSI')")
        page.wait_for_timeout(200)
        print("— Identification facultative (portail 1.26.1 : aucun nom demandé au démarrage)")
        idf = page.locator("#ident-fen")
        check(idf.count() == 0, "à l'ouverture : aucun nom demandé (dans un espace, démonstration comprise, le compte connecté le donne)")
        check("S'identifier" in page.inner_text("#tb-user"), "bandeau : 👤 S'identifier, pour travailler sans espace")
        lien_u = lambda h: (json.loads(urllib.parse.unquote(h.split("#werbsmsi=")[1])).get("u") if h and "#werbsmsi=" in h else None)
        check(all(lien_u(h) is None for h in page.eval_on_selector_all("#main .tile a.btn.primary", "l => l.map(a => a.getAttribute('href'))")), "sans nom : rien de transmis aux modules")
        fen = page.locator("#demo-fen")
        check(fen.count() == 1 and "Découvrir WerbSMSI avec l'espace de démonstration" in fen.inner_text() and "demo/SMSI_GROUPE_DEMO" in page.inner_text("#demo-chemin"),
              "invitation à ouvrir l'espace de démonstration, avec son chemin")
        capture(page, "portail_demo")
        page.click("#demo-fen [data-act=demoFermer]"); page.wait_for_timeout(150)
        check(page.locator("#demo-fen").count() == 0, "« Plus tard » ferme la fenêtre")
        page.click("#sidebar [data-wnav=accueil]") if page.locator("#sidebar [data-wnav=accueil]").count() else None
        page.wait_for_timeout(200)
        check(page.locator("#demo-fen").count() == 0, "fenêtre proposée une seule fois par chargement")
        page.click("#main [data-act=demo]"); page.wait_for_timeout(150)
        check(page.locator("#demo-fen").count() == 1, "bouton « Espace de démonstration… » de l'accueil : fenêtre rouverte")
        page.click("#demo-fen [data-act=demoFermer]"); page.wait_for_timeout(150)
        page.click("#tb-user [data-act=identifier]"); page.wait_for_timeout(150)
        check(idf.count() == 1 and page.evaluate("document.activeElement.id") == "identNom", "bandeau 👤 : fenêtre d'identification, champ actif")
        page.click("#ident-fen [data-act=identValider]"); page.wait_for_timeout(150)
        check(idf.count() == 1 and "Saisissez votre nom" in page.inner_text("#toasts"), "nom vide refusé")
        page.fill("#identNom", "  Camille <b>TEST</b> "); page.press("#identNom", "Enter"); page.wait_for_timeout(200)
        check(idf.count() == 0 and "Camille bTEST/b" in page.inner_text("#tb-user"), "bandeau 👤 : identification (Entrée), nom nettoyé")
        page.click("#tb-user [data-act=identifier]"); page.wait_for_timeout(150)
        check(page.input_value("#identNom") == "Camille bTEST/b", "👤 : nom actuel proposé pour le changer")
        page.fill("#identNom", "Camille TEST"); page.click("#ident-fen [data-act=identValider]"); page.wait_for_timeout(200)
        hrefs = page.eval_on_selector_all("#main .tile a.btn.primary", "l => l.map(a => a.getAttribute('href'))")
        check(hrefs and all(lien_u(h) == "Camille TEST" for h in hrefs), f"bouton « Ouvrir » des {len(hrefs)} modules : nom transmis dans le lien")
        check(page.evaluate("[localStorage.getItem('werb.werbsmsi.utilisateur'), sessionStorage.length]")[0] is None, "nom non enregistré dans le navigateur")
        ETAPES = sorted(REGISTRE["etapes"], key=lambda e: e["ordre"])
        etapes = page.locator("#main .card.rub h2").all_inner_texts()
        check(len(etapes) == len(ETAPES) and all(" ".join(r.split()).endswith(e["libelle"]) and str(e["ordre"]) in r for r, e in zip(etapes, ETAPES)),
              f"{len(ETAPES)} étapes du parcours affichées dans l'ordre ({', '.join(' '.join(r.split()) for r in etapes)})")
        check(page.locator("#etape-competences .tile h3:has-text('WerbAcademie')").count() == 1 and page.locator("#etape-connaitre .tile h3").count() == 3
              and page.locator("#etape-resilience .tile h3:has-text('WerbAcademie')").count() == 0, "WerbAcademie en étape 7, trois modules pour « Connaître son SI »")
        pc = page.inner_text("[data-parcours]")
        check(page.locator("[data-parcours] .pc-etape").count() == 7 and "pas besoin de tout utiliser dès le départ" in pc and "WerbMap · WerbAssets · WerbCartoSI" in pc,
              "accueil : parcours en 7 étapes avec ses modules")
        page.click("[data-parcours] [data-act=allerEtape][data-e=risques]"); page.wait_for_timeout(500)
        check(page.evaluate("Math.abs(document.getElementById('etape-risques').getBoundingClientRect().top) < 200"), "clic sur une étape : défilement jusqu'à ses modules")
        page.click("[data-parcours] [data-nav=infographie]"); page.wait_for_timeout(200)
        check(page.evaluate("(() => { const i = document.querySelector('.card.infographie img'); return !!i && i.src.startsWith('data:image/webp') && i.naturalWidth === 1024; })()")
              and page.locator("#sidebar [data-wnav=infographie]").count() == 1, "infographie : page dans ❓ Aide, image intégrée (WebP 1024 px)")
        page.click("#sidebar [data-wnav=accueil]"); page.wait_for_timeout(150)
        check(page.locator("#sidebar .wm-cat").count() == 4 and page.locator("#sidebar [data-wnav=sauvegarde]").count() == 1, "menu commun : Accueil, Outils, Administration, Aide (sans espace)")
        print("— Guide « En route avec WerbSMSI » (premiers pas, portail 1.23.0)")
        ok_aide = page.locator("#sidebar [data-wnav=aide]").count() == 0
        entrees = page.locator("#sidebar .wm-cat:last-of-type [data-wnav]").evaluate_all("l => l.map(x => x.dataset.wnav)")
        check(ok_aide and page.locator("#sidebar [data-wnav='guide:2-en-route-avec-werbsmsi']").count() == 1
              and page.locator("#sidebar [data-wnav]").evaluate_all("l => l.map(x => x.dataset.wnav)").index("guide:2-en-route-avec-werbsmsi")
              < page.locator("#sidebar [data-wnav]").evaluate_all("l => l.map(x => x.dataset.wnav)").index("recueil"),
              "menu ❓ Aide : guides dans l'ordre du parcours (Démarrer, En route…) avant le recueil")
        check(page.locator("[data-en-route] a[data-nav]").count() == 1 and page.locator("[data-en-route] a[data-guide-onglet][target=_blank]").count() == 1, "accueil : guide des premiers pas proposé, aussi dans un nouvel onglet")
        page.click("[data-en-route] a[data-nav]"); page.wait_for_timeout(300)
        g = page.inner_text("#main")
        check(all(x in g for x in ("Départ — Préparer le voyage", "Station 1 — Le plan de la ligne", "Station 3 — Prendre les clés", "Station 4 — Distribuer les badges",
                                   "Station 5 — Poser les bases", "Station 7 — Faire circuler", "Terminus — Le rythme de croisière", "Billet à composter"))
              and page.locator(".wg-doc figure img[src^='data:image/svg+xml']").count() == 1, "guide : départ, sept stations, terminus, billets, plan de la route (SVG intégré)")
        manifestes = [json.loads((RACINE / m["chemin"] / "module.json").read_text(encoding="utf-8")) for m in PUBLIES]
        absents = [man["produit"] for man in manifestes if "donnees" in man and not all(x in g for x in (man["produit"], man["donnees"]["extension"], f"/{man['rubrique']}/"))]
        check(not absents, f"guide : dossier et extension de chaque module publié du registre{(' – absents : ' + ', '.join(absents)) if absents else ''}")
        with page.expect_popup() as fen:
            page.click("[data-guide-onglet='guide:2-en-route-avec-werbsmsi']")
        onglet = fen.value
        onglet.wait_for_load_state(); onglet.wait_for_timeout(600)
        check("Station 4 — Distribuer les badges" in onglet.inner_text("body") and "Recueil_guides_WerbSMSI.html" in onglet.url and onglet.title().startswith("En route avec WerbSMSI"),
              "↗ nouvel onglet : le recueil s'ouvre directement sur le guide, à côté du portail")
        onglet.close()
        capture(page, "portail_aide")
        page.click("#sidebar [data-wnav=accueil]")
        liens = sorted(h.split("#")[0] for h in page.eval_on_selector_all("a.btn.primary", "l => l.map(a => a.getAttribute('href'))"))   # nom transmis après « #werbsmsi= » (1.16.0)
        check(liens == sorted(f"../{x}" for x in LIVRABLES), f"un lien par module publié ({len(liens)})")
        check(all(page.request.get(base + "portail/" + l).status == 200 for l in liens), "chaque lien mène au livrable")
        a_integrer = sum(1 for m in REGISTRE["modules"] if m.get("etat") == "a-integrer")
        check(page.locator(".tile .badge:has-text('à intégrer')").count() == a_integrer, f"modules à intégrer signalés ({a_integrer})")

        print("— Guide « Démarrer avec WerbSMSI » (dirigeants et débutants)")
        lien_guide = page.locator(".infobox:not([data-en-route]) a[data-nav^='guide:']")
        check(lien_guide.count() == 1 and "Démarrer avec WerbSMSI" in lien_guide.inner_text(), "accueil : guide proposé aux dirigeants et aux débutants")
        lien_guide.click(); page.wait_for_timeout(200)
        guide = page.inner_text("#main")
        check(all(s in guide for s in ("Le SMSI en cinq minutes", "Qui fait quoi", "La feuille de route sur douze mois", "Phase 0", "Phase 5", "Ce que le dirigeant doit faire", "Vos premiers pas cette semaine")),
              "guide affiché : SMSI, rôles, feuille de route en phases, rôle du dirigeant, premiers pas")
        check(all(m in guide for m in ("WerbGouvernance", "WerbEBIOS", "WerbMap", "WerbPCR", "WerbVeille")) and "Développé par @WerbHat" in guide, "guide : modules cités, signature")
        ordre = page.locator("#sidebar [data-wnav^='guide:']").evaluate_all("l => l.map(x => x.dataset.wnav)")
        check(ordre == ["guide:1-demarrer-avec-werbsmsi", "guide:2-en-route-avec-werbsmsi", "guide:3-tableau-de-bord-grc", "guide:4-dossier-audit", "guide:5-assistant-ia-optionnel", "guide:6-dependances"],
              f"menu ❓ Aide : guides dans l'ordre du parcours — comprendre, mettre en place, piloter, auditer, option IA, dépendances ({ordre})")
        check(page.locator("#sidebar [data-wnav^='guide:']").count() == 6, "menu ❓ Aide : six guides du portail (dont l'assistant IA optionnel, 1.25.0, Préparer un audit, 1.33.0, et les dépendances, 1.41.0)")
        capture(page, "portail_guide_demarrer")
        page.click("#sidebar [data-wnav=accueil]")

        print("— Espace du groupe")
        for rel, texte in fichiers_demo():
            page.evaluate(ECRIRE, [f"SMSI/{rel}", texte])
        # Module renommé (WerbTools_IEC62443 → WerbIEC62443) : base à l'ancienne extension, déclarée sous l'ancien identifiant
        s = json.loads(dict(fichiers_demo())["sites/NANTES/werbsmsi.site.json"])
        s["data"]["bases"].append({"module": "werbtools-iec62443", "fichier": "conformite/Ancien.werbtools-iec62443.json", "libelle": "Projet avant renommage"})
        page.evaluate(ECRIRE, ["SMSI/sites/NANTES/werbsmsi.site.json", json.dumps(s, ensure_ascii=False)])
        ancien = (DEMO / "sites" / "LYON" / "conformite" / "Projet_L2.werbiec62443.json").read_text(encoding="utf-8")
        for x, y in (("WerbIEC62443", "WerbTools_IEC62443"), ("WERBIEC62443", "WERBTOOLS-IEC62443")):
            ancien = ancien.replace(x, y)
        page.evaluate(ECRIRE, ["SMSI/sites/NANTES/conformite/Ancien.werbtools-iec62443.json", ancien])
        g = json.loads((DEMO / "werbsmsi.groupe.json").read_text(encoding="utf-8"))
        g["data"]["sites"].append({"code": "PARIS", "nom": "Site sans dossier", "dossier": "sites/PARIS"})
        page.evaluate(ECRIRE, ["SMSI/werbsmsi.groupe.json", json.dumps(g, ensure_ascii=False)])
        # Espace complet : tous les dossiers de rubrique (le démo n'est recopié que pour ses fichiers .json)
        for d in DOSSIERS["groupe"]:
            page.evaluate(DOSSIER, [f"SMSI/groupe/{d}", "creer"])
        for code in ("LYON", "NANTES"):
            for d in DOSSIERS["site"] + ["publications"]:
                page.evaluate(DOSSIER, [f"SMSI/sites/{code}/{d}", "creer"])
        avant = page.evaluate(EMPREINTES)
        page.click("[data-act=espace]"); connecter(page)
        page.wait_for_selector("h1:has-text('Groupe Démo Industrie')")
        check(page.locator("#sidebar .wm-cat").count() == 6 and page.locator("#sidebar [data-wnav='site:PARIS'] .wm-n").inner_text() == "🔒", "menu avec l'espace : Groupe et Sites ajoutés, site inaccessible marqué 🔒")
        capture(page, "portail_groupe")
        lignes = page.locator("#main .card:has(h2:has-text('Sites'))").first.locator("tbody tr").all_inner_texts()
        acces = page.locator("#main [data-acces-groupe]")
        check(acces.count() == 1 and acces.evaluate("e => e.getBoundingClientRect().top") < 300 and acces.locator("a.mt-lien").count() >= 1 and acces.locator(".rg").count() >= 2, "page du groupe : accès rapide aux bases du groupe en tête de page, cases regroupées par étape")
        check(acces.locator("a.mt-lien[data-module=werbreferentiels]").count() == 1, "page du groupe : raccourci WerbReferentiels (module sans base)")
        check(any("LYON" in l and "lisible" in l for l in lignes) and any("PARIS" in l and "non accessible" in l for l in lignes), "sites lisibles et site inaccessible distingués")
        conf = page.locator(".card:has(h2:has-text('Conformité par site')) tbody tr").all_inner_texts()
        check(len(conf) == 2 and any("62.5 %" in l for l in conf) and any("41.7 %" in l for l in conf), "conformité consolidée (LYON 62,5 %, NANTES 41,7 %)")
        rq = page.locator(".card:has(h2:has-text('Risques par site')) table").first.locator("tbody tr").all_inner_texts()
        # NANTES n'a plus de base WerbEBIOS (fiche sans base) : sa publication d'origine est orpheline et ignorée (portail 1.34.0, lot 1a)
        check(any(l.startswith("NANTES") and l.rstrip().endswith("0") for l in rq) and any(l.startswith("LYON") and l.rstrip().endswith("2") for l in rq), "risques consolidés par site (LYON 2 ; NANTES 0 : publication sans base ignorée)")
        check(page.is_visible("th:has-text('Résiduel 3 – Élevé')"), "niveaux de risque libellés avec l'échelle du groupe")
        socle = page.locator(".card:has(h2:has-text('Socle de mesures')) tbody tr").all_inner_texts()
        ms1 = next(l for l in socle if l.startswith("MS-01"))
        ms2 = next(l for l in socle if l.startswith("MS-02"))
        check(ms1.count("non appliquée") == 2 and "appliquée" in ms2 and ms2.count("non appliquée") == 1, "socle × sites : MS-01 non appliquée partout, MS-02 appliquée à LYON seulement")
        check(page.is_visible("td:has-text('mesuresSocle (2)')"), "publications du groupe listées avec leurs objets")
        fo = json.loads((DEMO / "publications" / "werbacademie.json").read_text(encoding="utf-8"))["data"]["formations"]
        lf = page.locator("[data-formations] tbody tr").all_inner_texts()
        check(len(lf) == len(fo["parSite"]) + 1 and lf[-1].startswith("Groupe") and f"{fo['global']['taux']} %" in lf[-1]
              and f"{fo['dirigeants']['personnesAJour']} / {fo['dirigeants']['personnes']}" in page.inner_text("[data-formations]"), "formation et sensibilisation : taux par site et du groupe, dirigeants (groupe:formations)")
        check(page.locator("[data-act=creerDossiers]").count() == 0, "espace complet : aucun dossier de rubrique signalé absent")
        ca = json.loads((DEMO / "sites" / "LYON" / "publications" / "werbcartosi.json").read_text(encoding="utf-8"))["data"]["cartographies"]
        lc = page.locator("[data-cartographies] tbody tr").all_inner_texts()
        nc = sum(1 for x in ca if x["etat"] == "couverte")
        check(len(lc) == 1 and lc[0].startswith("LYON") and f"{nc} / {len(ca)}" in lc[0], f"schémas d'architecture par site : LYON {nc} / {len(ca)} exigences couvertes (site:cartographies)")

        print("— Vues site")
        page.click("#sidebar [data-wnav='site:LYON']")
        page.wait_for_selector("h1:has-text('LYON')")
        bases = page.locator(".card:has(h2:has-text('Bases du site')) tbody tr").all_inner_texts()
        n_lyon = len(json.loads((DEMO / "sites" / "LYON" / "werbsmsi.site.json").read_text(encoding="utf-8"))["data"]["bases"])
        check(len(bases) == n_lyon and all("présente" in b for b in bases) and any("NIS2" in b for b in bases) and any("Pentest" in b or "intrusion" in b for b in bases)
              and any("cybersécurité et de reprise" in b for b in bases), f"{n_lyon} bases déclarées et présentes à LYON (dont WerbNIS2, WerbPentest et WerbPCR)")
        check(any("correspondant cyber Lyon" in b and "WerbIEC62443" in b for b in bases), "verrou affiché : projet IEC ouvert par le correspondant")
        check(any("v1.3.0" in b for b in bases), "version de l'outil lue dans la base")
        ly = next(x for x in fo["parSite"] if x["site"] == "LYON")
        lfs = page.locator("[data-formations-site] tbody tr").all_inner_texts()
        check(lfs and lfs[0].startswith("LYON") and f"{ly['taux']} %" in lfs[0] and any("Dirigeants" in l for l in lfs[1:]), "vue site : formation du site et par population (groupe:formations)")
        lcs = page.locator("[data-carto-site] tbody tr").all_inner_texts()
        check(len(lcs) == len(ca) and any("SCH-001" in l for l in lcs) and not any("sharepoint" in l or "schemas/" in l for l in lcs), "vue site : couverture par exigence et schémas, sans chemin")
        page.click("#sidebar [data-wnav='site:NANTES']")
        page.wait_for_selector("h1:has-text('NANTES')")
        check(page.is_visible("td:has-text('non déclarée')"), "base présente mais non déclarée signalée à NANTES")
        bn = page.locator(".card:has(h2:has-text('Bases du site')) tbody tr").all_inner_texts()
        check(any(b.startswith("WerbIEC62443") and "Ancien.werbtools-iec62443.json" in b and "présente" in b for b in bn),
              "module renommé : base déclarée sous l'ancien identifiant, à l'ancienne extension, reconnue comme WerbIEC62443")
        page.click("#sidebar [data-wnav='site:PARIS']")
        check(page.is_visible(".warnbox:has-text('pas accessible')"), "site sans dossier : message d'accès")

        print("— Vérification des modules")
        for f in ["registre_modules.json"] + LIVRABLES:
            page.evaluate(ECRIRE, [f"CODE/{f}", (RACINE / f).read_text(encoding="utf-8")])
        page.click("#sidebar [data-wnav=verif]")
        page.click("[data-act=verifier]")
        page.wait_for_selector("td .badge")
        check(page.locator(".badge.b-ok:has-text('conforme')").count() == len(LIVRABLES) and page.locator(".badge.b-ko").count() == 0, f"{len(LIVRABLES)} livrable(s) conforme(s) à l'empreinte enregistrée")
        page.evaluate(ECRIRE, [f"CODE/{LIVRABLES[0]}", "<!doctype html><p>modifié</p>"])
        page.click("[data-act=verifier]")
        page.wait_for_selector(".badge.b-ko:has-text('EMPREINTE DIFFÉRENTE')")
        check(page.locator(".badge.b-ko").count() == 1, "livrable modifié détecté, les autres restent conformes")

        print("— Outils compagnons")
        reg_outils = [x for x in json.loads((RACINE / "registre_modules.json").read_text(encoding="utf-8")).get("services", []) if x.get("type") == "outil"]
        if reg_outils:
            page.click("#sidebar [data-wnav=compagnons]")
            carte = page.locator(f"[data-compagnon={reg_outils[0]['id']}]")
            liv = json.loads((RACINE / reg_outils[0]["livrable"] / "LIVRABLE.json").read_text(encoding="utf-8"))
            check(carte.count() == 1 and liv["sha256"] in carte.inner_text() and liv["version"] in carte.inner_text(), "outil compagnon : version et empreinte SHA-256 du livrable affichées")
            check(liv["signe"] or ("NON SIGNÉ" in carte.inner_text() and page.locator(".warnbox:has-text('canal indépendant')").count() == 1), "livrable non signé : mention visible et conseil de vérification")
            check(hashlib.sha256((RACINE / reg_outils[0]["livrable"] / liv["fichier"]).read_bytes()).hexdigest() == liv["sha256"], "livrable du dépôt conforme à l'empreinte publiée")

        print("— Lecture seule hors actions explicites, stockage, erreurs")
        check(page.evaluate(EMPREINTES) == avant, "aucun fichier de l'espace modifié par la consultation")
        check(page.evaluate("localStorage.getItem('werb.werbmap.preference')") == "1", "stockage des autres modules intact")
        check(page.evaluate("indexedDB.databases().then(l => l.map(d => d.name))").count("werb.werbsmsi.raccourcis") == 1, "🔗 raccourci d'espace rangé dans werb.werbsmsi.raccourcis (option active)")

        print("— Bases par site et ouverture depuis le portail")
        page.click("#sidebar [data-wnav=groupe]")
        carte = page.locator(".card:has(h2:has-text('Bases par module et par site'))")
        tuile = lambda nom: carte.locator(f".tile:has(h3:has-text('{nom}'))")
        capture(page, "portail_bases_par_site", carte)
        te = tuile("WerbExploitation")
        check(te.locator("a.chip:has-text('LYON')").count() == 1 and te.locator(".chip.vide:has-text('NANTES')").count() == 1 and te.locator(".chip.ferme:has-text('PARIS')").count() == 1,
              "WerbExploitation : LYON ouvrable, NANTES sans base, PARIS fermé")
        check(tuile("WerbGouvernance").locator("a.chip:has-text('Groupe')").count() == 1, "WerbGouvernance : base du groupe ouvrable")
        ti = tuile("WerbIEC62443")
        check(ti.locator("a.chip:has-text('Groupe')").count() == 1 and ti.locator("a.chip:has-text('LYON')").count() == 1, "WerbIEC62443 : niveau groupe et niveau site (puces 🏢 Groupe et 📍 LYON)")
        with ctx.expect_page() as nouvelle:
            ti.locator("a.chip:has-text('Groupe')").click()
        mod = nouvelle.value
        mod.wait_for_selector("#tb-base:has-text('Groupe')")
        check(mod.locator("#login-name").count() == 0, "WerbIEC62443 : ni écran « Votre nom » ni clic, projet du groupe ouvert directement (socle 1.11.0)")
        check("Exigences cadre du groupe" in (mod.get_attribute("#tb-base", "title") or ""), "WerbIEC62443 : projet du groupe ouvert depuis le portail (pastille « Groupe »)")
        mod.click("#sidebar [data-wnav=werbsmsi]")
        check(mod.is_visible("text=Rattaché au groupe") and mod.is_visible("h2:has-text('Niveau groupe')") and not mod.is_visible("text=Publier vers le site"),
              "WerbIEC62443 niveau groupe : socle affiché, pas de publication de site")
        mod.close()
        check(tuile("WerbEBIOS").locator("a.chip:has-text('Groupe')").count() == 1 and tuile("WerbEBIOS").locator("a.chip:has-text('LYON')").count() == 1, "WerbEBIOS : analyses du groupe et de LYON ouvrables depuis leurs puces")
        check(page.locator(".tile:has(h3:has-text('WerbMap')) a.chip:has-text('LYON')").count() >= 1, "puces aussi sous les modules de la rubrique")
        with ctx.expect_page() as nouvelle:
            te.locator("a.chip:has-text('LYON')").click()
        mod = nouvelle.value
        mod.wait_for_selector("#tb-base:has-text('LYON')")
        check(mod.locator("#nomUtil").count() == 0 and mod.locator("[data-act=ouvrirLien]").count() == 0,
              "ouverture directe : ni écran « Votre nom », ni bouton « Ouvrir cette base » (espace chargé dans le portail, socle 1.11.0)")
        nm = mod.evaluate("[WerbSocle.nommage.prefixe(), WerbSocle.nommage.fichier('LYON_WerbExploitation_2026-11-21.xlsx'), WerbSocle.nommage.libelleSite('LYON'), WerbSocle.nommage.fichier('Exploitation_LYON.werbexploitation.json')]")
        sg = json.loads(page.evaluate(LIRE, "SMSI/werbsmsi.groupe.json"))
        nom_lyon = next((x.get("nom") for x in (sg.get("data") or sg).get("sites", []) if x.get("code") == "LYON"), "LYON")
        sigle = (sg.get("data") or sg).get("sigle")
        check(nm[0] == f"{sigle}-LYON" and nm[1] == f"{sigle}-LYON_WerbExploitation_2026-11-21.xlsx" and nm[2] == nom_lyon and nm[3] == "Exploitation_LYON.werbexploitation.json",
              f"nommage des exports : préfixe {nm[0]}, nom du site « {nm[2]} » pour les titres, base inchangée (socle 1.12.0)")
        check("Exploitation_LYON" in (mod.get_attribute("#tb-base", "title") or "") and "werbsmsi=" not in mod.url, "🔗 raccourci : base du site LYON ouverte sans sélecteur de dossier, lien retiré de l'adresse")
        mod.click("#tb-actions [data-act=enregistrer]")
        mod.fill("#wverCom", "Version de test"); mod.click(".wver-box [data-wver=oui]")   # fenêtre de version commune (socle 1.20.0)
        mod.wait_for_timeout(400)
        j = json.loads(page.evaluate(LIRE, "SMSI/sites/LYON/exploitation/Exploitation_LYON.werbexploitation.json"))
        check(any(e.get("par") == "Administrateur DEMO" and e.get("action") in ("Enregistrement", "Version") for e in j["journal"]), "enregistrement à sa place dans l'espace (sans sélecteur de fichier), journal au nom saisi dans le portail")
        mod.close()
        page.uncheck("#optRaccourcis")
        page.wait_for_timeout(300)
        with ctx.expect_page() as nouvelle:
            tuile("WerbGouvernance").locator("a.chip:has-text('Groupe')").click()
        mod = nouvelle.value
        mod.wait_for_selector("[data-act=ouvrirLien]")
        mod.wait_for_timeout(400)
        check(mod.is_visible("text=Base demandée par le portail") and mod.locator("#tb-base:has-text('Groupe')").count() == 0,
              "🔗 Raccourcis décoché : pas d'ouverture directe, le bouton « Ouvrir cette base » reste proposé")
        mod.evaluate("() => { window.showDirectoryPicker = async () => { throw new Error('sélecteur appelé'); }; }")
        mod.click("[data-act=ouvrirLien]")
        mod.wait_for_timeout(400)
        check("sélecteur appelé" in mod.inner_text("#toasts"), "option 🔗 Raccourcis décochée : raccourci effacé, le module redemande le dossier")
        mod.close()
        page.check("#optRaccourcis")
        page.wait_for_timeout(300)
        with ctx.expect_page() as nouvelle:
            tuile("WerbGouvernance").locator("a.chip:has-text('Groupe')").click()
        mod = nouvelle.value
        mod.wait_for_selector("#tb-base:has-text('Groupe')")
        check("Gouvernance_GDI" in (mod.get_attribute("#tb-base", "title") or ""), "WerbGouvernance : base du groupe ouverte depuis l'espace")
        mod.close()

        print("— Menu de l'espace ouvert")
        check(page.locator("#sidebar [data-wnav=assistant]").count() == 0 and page.locator("#sidebar [data-wnav=bases]").count() == 1, "espace ouvert : « Créer mon espace » masqué, « Créer les bases » proposé")
        check(page.locator("#sidebar [data-wnav=nouveauModule]").count() == 0 and page.locator("pre.cmd").count() == 0, "pas de page « Nouveau module » : les modules ne se créent pas depuis le portail")

        print("— Créer mon espace : création d'un espace, d'un site, déclaration")
        page.click("#tb-actions [data-act=fermer]"); page.wait_for_timeout(300)
        check(page.locator("#sidebar [data-wgrp=accueil] .wm-it").first.get_attribute("data-wnav") == "assistant", "sans espace : « Créer mon espace » en tête du menu Accueil")
        page.click("#sidebar [data-wnav=assistant]")
        page.fill("[data-form=espace][data-k=organisation]", "Groupe Test (fictif)"); page.press("[data-form=espace][data-k=organisation]", "Tab")
        page.fill("[data-form=espace][data-k=sigle]", "tst"); page.press("[data-form=espace][data-k=sigle]", "Tab")
        page.fill("[data-fsite='0'][data-k=code]", "usine1"); page.press("[data-fsite='0'][data-k=code]", "Tab")
        page.fill("[data-fsite='0'][data-k=nom]", "Usine 1 (fictive)"); page.press("[data-fsite='0'][data-k=nom]", "Tab")
        page.wait_for_timeout(100)
        capture(page, "portail_creer_espace")
        check("SMSI_TST/" in page.inner_text("pre.arbo") and "USINE1/" in page.inner_text("pre.arbo"), "aperçu de l'arborescence (sigle et code en majuscules)")
        page.click("[data-act=creerEspace]"); connecter(page)
        page.wait_for_selector("h1:has-text('Groupe Test (fictif)')")
        g = json.loads(page.evaluate(LIRE, "SMSI/SMSI_TST/werbsmsi.groupe.json"))
        s = json.loads(page.evaluate(LIRE, "SMSI/SMSI_TST/sites/USINE1/werbsmsi.site.json"))
        check(g["format"] == "WERBSMSI-GROUPE" and g["data"]["sigle"] == "TST" and g["data"]["sites"][0]["code"] == "USINE1" and s["data"]["groupeId"] == g["data"]["groupeId"],
              "espace créé : werbsmsi.groupe.json et site USINE1 reliés par le groupeId")
        check("Droits d'accès" in page.evaluate(LIRE, "SMSI/SMSI_TST/DROITS.md"), "DROITS.md écrit")
        pubs = json.loads(page.evaluate(LIRE, "SMSI/SMSI_TST/publications/werbsmsi.json"))
        defaut = json.loads((RACINE / "portail" / "src" / "sources_defaut.json").read_text(encoding="utf-8"))["sources"]
        check(pubs["meta"]["module"] == "werbsmsi" and pubs["meta"]["groupeId"] == g["data"]["groupeId"] and len(pubs["data"]["sourcesPubliques"]) == len(defaut),
              f"sources publiques du groupe publiées à la création ({len(defaut)}, groupe:sourcesPubliques)")
        check("continuite" in DOSSIERS["groupe"] and "continuite" in DOSSIERS["site"]
              and all(page.evaluate(DOSSIER, [f"SMSI/SMSI_TST/groupe/{d}", "existe"]) for d in DOSSIERS["groupe"])
              and all(page.evaluate(DOSSIER, [f"SMSI/SMSI_TST/sites/USINE1/{d}", "existe"]) for d in DOSSIERS["site"] + ["publications"]),
              f"dossiers de rubrique tirés du registre (groupe : {', '.join(DOSSIERS['groupe'])} ; site : {', '.join(DOSSIERS['site'])})")
        # Espace créé avant la rubrique « continuite » : dossiers signalés, créés sur action explicite (charte §5.6)
        for d in ("SMSI/SMSI_TST/groupe/continuite", "SMSI/SMSI_TST/sites/USINE1/continuite"):
            page.evaluate(DOSSIER, [d, "supprimer"])
        page.click("#tb-actions [data-act=actualiser]")
        page.wait_for_timeout(300)
        alerte = page.locator(".warnbox:has([data-act=creerDossiers])")
        check(alerte.count() == 1 and "groupe/continuite/" in alerte.inner_text() and "sites/USINE1/continuite/" in alerte.inner_text(), "dossiers de rubrique absents signalés dans la vue groupe")
        page.click("[data-act=creerDossiers]")
        page.wait_for_timeout(300)
        check(page.evaluate(DOSSIER, ["SMSI/SMSI_TST/groupe/continuite", "existe"]) and page.evaluate(DOSSIER, ["SMSI/SMSI_TST/sites/USINE1/continuite", "existe"])
              and page.locator("[data-act=creerDossiers]").count() == 0, "📁 Créer les dossiers manquants : dossiers créés, alerte levée")
        page.click("#sidebar [data-wnav=bases]")
        page.click("[data-nav=ajoutSite]")
        page.fill("[data-form=site][data-k=code]", "usine2"); page.press("[data-form=site][data-k=code]", "Tab")
        page.fill("[data-form=site][data-k=nom]", "Usine 2 (fictive)"); page.press("[data-form=site][data-k=nom]", "Tab")
        page.wait_for_timeout(100)
        page.click("[data-act=creerSite]")
        page.wait_for_selector("h1:has-text('USINE2')")
        g = json.loads(page.evaluate(LIRE, "SMSI/SMSI_TST/werbsmsi.groupe.json"))
        check([x["code"] for x in g["data"]["sites"]] == ["USINE1", "USINE2"], "site USINE2 ajouté à l'espace ouvert")
        page.evaluate(ECRIRE, ["SMSI/SMSI_TST/sites/USINE2/exploitation/Exploitation_USINE2.werbexploitation.json", (DEMO / "sites/LYON/exploitation/Exploitation_LYON.werbexploitation.json").read_text(encoding="utf-8")])
        page.click("#tb-actions [data-act=actualiser]")
        page.click("#sidebar [data-wnav='site:USINE2']")
        page.click("[data-act=declarer]")
        page.wait_for_selector("td .badge:has-text('présente')")
        s = json.loads(page.evaluate(LIRE, "SMSI/SMSI_TST/sites/USINE2/werbsmsi.site.json"))
        check(s["data"]["bases"] == [{"module": "werbexploitation", "fichier": "exploitation/Exploitation_USINE2.werbexploitation.json", "libelle": "Exploitation USINE2"}], "base non déclarée déclarée depuis le portail")
        # 1.33.0 : une base déclarée dont le fichier a été supprimé (« absente ») se retire de la déclaration
        copie = "SMSI/SMSI_TST/sites/USINE2/exploitation/Copie_USINE2.werbexploitation.json"
        page.evaluate(ECRIRE, [copie, (DEMO / "sites/LYON/exploitation/Exploitation_LYON.werbexploitation.json").read_text(encoding="utf-8")])
        page.click("#tb-actions [data-act=actualiser]"); page.wait_for_timeout(300)
        page.click("[data-act=declarer][data-chemin$='Copie_USINE2.werbexploitation.json']"); page.wait_for_timeout(400)
        page.evaluate("""async chemin => { let d = await navigator.storage.getDirectory(); const p = chemin.split("/"), n = p.pop(); for (const x of p) d = await d.getDirectoryHandle(x); await d.removeEntry(n); }""", copie)
        page.click("#tb-actions [data-act=actualiser]"); page.wait_for_timeout(400)
        btn = page.locator("[data-act=retirerBase][data-chemin$='Copie_USINE2.werbexploitation.json']")
        check(btn.count() == 1 and page.locator("td .badge:has-text('absente')").count() >= 1, "base supprimée du disque : « absente », bouton Retirer")
        btn.click(); page.wait_for_timeout(500)
        s = json.loads(page.evaluate(LIRE, "SMSI/SMSI_TST/sites/USINE2/werbsmsi.site.json"))
        check([b["fichier"] for b in s["data"]["bases"]] == ["exploitation/Exploitation_USINE2.werbexploitation.json"] and page.locator("[data-act=retirerBase]").count() == 0, "Retirer : déclaration de la base absente retirée, l'autre base gardée")

        print("— Verrou des bases (charte §5.7)")
        chemin = "SMSI/SMSI_TST/sites/USINE2/exploitation/Exploitation_USINE2.werbexploitation.json"
        def verrouiller(il_y_a_h):
            j = json.loads(page.evaluate(LIRE, chemin))
            t = page.evaluate(f"new Date(Date.now() - {il_y_a_h} * 3600e3).toISOString()")
            j["verrou"] = {"par": "Carole PETIT", "depuis": t, "vu": t, "session": "autre-poste"}
            page.evaluate(ECRIRE, [chemin, json.dumps(j, ensure_ascii=False)])
            page.click("#tb-actions [data-act=actualiser]")
            page.wait_for_timeout(300)
        verrouiller(0)
        check(page.locator("td:has-text('🔒 Carole PETIT')").count() == 1, "vue du site : « Ouverte par » 🔒 Carole PETIT")
        page.click("#sidebar [data-wnav=groupe]")
        puce = page.locator(".tile:has(h3:has-text('WerbExploitation')) a.chip:has-text('USINE2')").first   # WerbExploitation : tuile au groupe et au site (1.19.0)
        check("🔒" in puce.inner_text() and "Ouverte par Carole PETIT depuis" in (puce.get_attribute("title") or ""), "puce de la base : cadenas et nom de la personne")
        verrouiller(13)
        check("🔒" not in puce.inner_text(), "verrou de plus de 12 h : plus de cadenas")
        page.click("#sidebar [data-wnav='site:USINE2']")
        check(page.locator("td:has-text('Carole PETIT (verrou expiré)')").count() == 1, "vue du site : verrou expiré signalé comme tel")
        csp = [c for c in console if "Content Security Policy" in c]
        check(not csp, "aucune violation de CSP" + (f" : {csp[:2]}" if csp else ""))
        check(not erreurs, "aucune erreur JavaScript" + (f" : {erreurs[:2]}" if erreurs else ""))
        ctx.close()
    srv.shutdown()
    ko = ok.count(False)
    print(f"\n{len(ok) - ko} contrôle(s) réussi(s), {ko} échec(s).")
    return 1 if ko else 0


if __name__ == "__main__":
    sys.exit(main())
