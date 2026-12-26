# -*- coding: utf-8 -*-
# WerbSMSI – Développé par @WerbHat
"""Page « WerbSavoir » du portail (1.40.0, 🛠️ Outils › WerbSavoir) dans Microsoft Edge (Playwright pour Python).

    python portail/tests/test_savoir.py [--visible]

Contrôles : menu Outils › WerbSavoir, sans espace ouvert (le recueil est indépendant de l'espace) ; accueil de la page : lien du dépôt,
« Sélectionner l'emplacement » ; dossier choisi (simulé) : fiches lues, lecture, lien [[ ]] cliquable ; l'état est gardé quand on quitte
la page puis qu'on y revient ; édition et enregistrement dans le dossier choisi ; aucun accès au stockage de l'espace ;
confort de lecture (1.41.0) : largeur, menu réductible, thèmes limités à la zone du recueil (contraste), favoris et fiches lues,
mémorisation ; aucune erreur JavaScript.
"""
import argparse
import functools
import http.server
import sys
import tempfile
import threading
from pathlib import Path

from playwright.sync_api import sync_playwright

RACINE = Path(__file__).resolve().parents[2]
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

SIMULATION = """window.showDirectoryPicker = async () => (await navigator.storage.getDirectory()).getDirectoryHandle("RECUEIL", { create: true });"""
ECRIRE = r"""async ([chemin, texte]) => {
  let d = await (await navigator.storage.getDirectory()).getDirectoryHandle("RECUEIL", { create: true });
  const parts = chemin.split("/"); const nom = parts.pop();
  for (const p of parts) d = await d.getDirectoryHandle(p, { create: true });
  const w = await (await d.getFileHandle(nom, { create: true })).createWritable(); await w.write(texte); await w.close();
}"""
LIRE = r"""async chemin => { let d = await (await navigator.storage.getDirectory()).getDirectoryHandle("RECUEIL"); const parts = chemin.split("/"); const nom = parts.pop();
  for (const p of parts) d = await d.getDirectoryHandle(p); return (await (await d.getFileHandle(nom)).getFile()).text(); }"""
ENTETE = "---\ntitre: {t}\ndomaine: x\nniveau: Essentiel\npublic: débutant\nstatut: Brouillon\nversion: 1\ndate_verification: 2026-12-26\n---\n"

# Contraste (WCAG) du texte réellement affiché sur son fond effectif : fiche, menu, bandeau
CONTRASTE = r"""() => { const rgb = c => (c.match(/[\d.]+/g) || []).map(Number), lum = c => { const [r, g, b] = c.map(v => (v /= 255) <= .03928 ? v / 12.92 : ((v + .055) / 1.055) ** 2.4); return .2126 * r + .7152 * g + .0722 * b; };
  const fond = e => { for (; e; e = e.parentElement) { const s = getComputedStyle(e), g = /gradient/.test(s.backgroundImage) && s.backgroundImage.match(/rgb\([^)]+\)/g); if (g) return g.map(rgb); const c = rgb(s.backgroundColor); if (c.length === 3 || c[3] > 0) return [c.slice(0, 3)]; } return [[255, 255, 255]]; };
  let min = 99, ou = ""; document.querySelectorAll(".sv *, .ws-outils, .ws-outils *").forEach(e => { if (!e.checkVisibility() || e.disabled || e.tagName === "OPTION" || ![...e.childNodes].some(n => n.nodeType === 3 && n.data.trim())) return;
    const t = lum(rgb(getComputedStyle(e).color).slice(0, 3)); fond(e).forEach(f => { const l = lum(f), k = (Math.max(t, l) + .05) / (Math.min(t, l) + .05); if (k < min) { min = k; ou = e.tagName + "." + e.className + " " + e.textContent.trim().slice(0, 25); } }); });
  return { min: Math.round(min * 100) / 100, ou, fond: getComputedStyle(document.querySelector(".sv-fiche")).backgroundColor + getComputedStyle(document.body).backgroundColor }; }"""


class Silencieux(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a):
        pass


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
        pg.evaluate("() => { const b = document.querySelector(\"[data-act=debutComplet]\"); if (b) b.click(); }")
        pg.wait_for_selector("h1:has-text('WerbSMSI')"); pg.wait_for_timeout(200)
        pg.locator("#ident-fen [data-act=identFermer]").click() if pg.locator("#ident-fen").count() else None; pg.wait_for_timeout(150)
        if pg.locator("#demo-fen").count():
            pg.click("#demo-fen [data-act=demoFermer]")
        attendre = lambda ms=250: pg.wait_for_timeout(ms)

        print("Menu et accueil de la page (aucun espace ouvert)")
        ok(pg.locator("#sidebar [data-wnav=savoir]").count() == 1, "menu Outils › WerbSavoir")
        pg.click("#sidebar [data-wnav=savoir]"); attendre()
        t = pg.inner_text("#main")
        ok("hors de l'espace" in t and "Sélectionner l'emplacement" in t and "github.com/werbhat/WerbSavoir" in t, "accueil : recueil hors de l'espace, lien du dépôt, bouton de sélection")

        print("Dossier choisi")
        pg.evaluate(ECRIRE, ["savoir.json", '{"produit":"WerbSavoir","version":"0.1.0","domaines":[{"dossier":"01_Reseaux","titre":"Réseaux"}]}'])
        pg.evaluate(ECRIRE, ["01_Reseaux/Fondamentaux/Modele_OSI.md", ENTETE.format(t="Modèle OSI") + "# Modèle OSI\n\nSept couches. Voir [[Pare_feu]].\n"])
        pg.evaluate(ECRIRE, ["01_Reseaux/Routage_filtrage/Pare_feu.md", ENTETE.format(t="Pare-feu") + "# Pare-feu\n\nRetour : [[Modele_OSI]].\n"])
        pg.click("[data-sv=choisir]"); attendre(700)
        ok("2 fiche(s)" in pg.inner_text(".sv-nav") and "Réseaux" in pg.inner_text(".sv-nav"), "fiches lues, domaines nommés par savoir.json")
        pg.click('[data-sv-fiche$="Modele_OSI.md"]'); attendre()
        ok("Sept couches" in pg.inner_text(".sv-corps") and pg.locator(".sv-corps a.wg-int").count() == 1, "fiche lue, [[ ]] cliquable")
        pg.click(".sv-corps a.wg-int"); attendre()
        ok("Retour" in pg.inner_text(".sv-corps"), "lien suivi vers l'autre fiche")

        print("État conservé en quittant la page")
        pg.click("#sidebar [data-wnav=modeles]"); attendre()
        pg.click("#sidebar [data-wnav=savoir]"); attendre()
        ok(pg.locator(".sv-nav").count() == 1 and "Retour" in pg.inner_text(".sv-corps"), "retour sur la page : même dossier, même fiche, sans nouvelle sélection")

        print("Confort de lecture : largeur, menu, thèmes")
        pg.evaluate("""() => { const e = document.createElement("pre"); e.className = "wg-code"; e.id = "large"; e.textContent = "x".repeat(600); document.querySelector(".sv-corps").append(e); }""")
        deborde = []
        for largeur in (1600, 1280, 1000, 700):
            pg.set_viewport_size({"width": largeur, "height": 900}); attendre(80)
            if pg.evaluate("() => { const m = document.querySelector('#main'); return m.scrollWidth > m.clientWidth + 1; }"):
                deborde.append(largeur)
        pg.set_viewport_size({"width": 1400, "height": 900}); pg.evaluate("document.getElementById('large').remove()"); attendre(80)
        ok(not deborde, f"ligne de code très longue : la page garde sa largeur ({deborde})")
        large = pg.locator(".sv-fiche").bounding_box()["width"]
        pg.click(".ws-reduire"); attendre()
        ok(pg.locator(".sv-fiche").bounding_box()["width"] > large + 150 and not pg.locator("[data-sv-q]").is_visible() and pg.get_attribute(".ws-reduire", "aria-expanded") == "false", "menu du recueil réduit : la fiche s'élargit")
        themes = pg.eval_on_selector_all("[data-ws-theme] option", "l => l.map(o => o.value)")
        ok(len(themes) == 11 and themes[0] == "", "11 choix : comme le portail, et dix thèmes")
        bandeau = pg.evaluate("getComputedStyle(document.body).backgroundColor"); pg.click(".ws-reduire"); attendre()
        for sombre in (False, True):
            if sombre:
                pg.click("button.werb-theme"); pg.click("button.werb-theme"); attendre()
            fonds = set()
            faibles = []
            for th in themes:
                pg.select_option("[data-ws-theme]", th); attendre(30); c = pg.evaluate(CONTRASTE); fonds.add(c["fond"])
                if c["min"] < 4.5:
                    faibles.append((th, c["min"], c["ou"]))
            ok(not faibles and len(fonds) == 11, f"portail {'sombre' if sombre else 'clair'} : chaque thème est lisible (contraste ≥ 4,5) {faibles}")
            if not sombre:
                ok(pg.evaluate("getComputedStyle(document.body).backgroundColor") == bandeau, "le reste du portail garde ses couleurs")
        pg.click("button.werb-theme"); pg.select_option("[data-ws-theme]", "nord")

        print("Favoris et fiches lues")
        avant = pg.evaluate(LIRE, "01_Reseaux/Routage_filtrage/Pare_feu.md")
        ok("0 lue(s) sur 2" in pg.inner_text(".ws-avance"), "aucune fiche marquée au départ")
        pg.click('[data-suivi="favoris"]'); pg.click('[data-suivi="lus"]'); attendre()
        ok("★ Favoris (1)" in pg.inner_text(".ws-favoris") and "1 lue(s) sur 2" in pg.inner_text(".ws-avance"), "favori en haut du menu, avancement")
        pg.select_option(".ws-suivi", "nonlus"); attendre()
        ok(pg.eval_on_selector_all("[data-sv-arbre] a.sv-f", "l => l.filter(a => a.checkVisibility()).length") == 1, "filtre Non lues")
        pg.select_option(".ws-suivi", "")
        ok(pg.evaluate(LIRE, "01_Reseaux/Routage_filtrage/Pare_feu.md") == avant, "fiche jamais modifiée par le suivi")
        ok(all(k.startswith("werbsavoir.") for k in pg.evaluate("Object.keys(localStorage)")), "navigateur : seulement les clés werbsavoir. (charte §5.6)")
        pg.click("[data-sv=modifier]"); attendre(); c = pg.evaluate(CONTRASTE)
        ok(c["min"] >= 4.5, f"éditeur lisible avec un thème de lecture ({c['min']} {c['ou']})"); pg.click("[data-sv=annuler]"); attendre()

        print("Édition")
        pg.click("[data-sv=modifier]"); attendre()
        pg.fill("#svTexte", pg.input_value("#svTexte") + "\nAjout depuis le portail.\n"); attendre()
        ok("Ajout depuis le portail" in pg.inner_text("#svApercu"), "éditeur commun : l'aperçu suit la frappe")
        pg.click("[data-sv=enregistrer]"); attendre(600)
        ok("Ajout depuis le portail" in pg.evaluate(LIRE, "01_Reseaux/Routage_filtrage/Pare_feu.md") and "Ajout depuis le portail" in pg.inner_text(".sv-corps"), "fiche enregistrée dans le dossier choisi")
        pg.reload(); pg.wait_for_selector("#sidebar [data-wnav=savoir]", state="attached"); attendre(600)
        pg.evaluate("document.querySelector('#sidebar [data-wnav=savoir]').click()"); attendre(900)
        ok(pg.get_attribute(".ws", "data-lecture") == "nord" and "★ Favoris (1)" in pg.inner_text(".ws-favoris"), "thème, favori et dossier retrouvés après rechargement")
        ok(not erreurs, f"aucune erreur JavaScript ({erreurs[:3]})")
        ctx.close()
    print(f"\n{'Succès' if not echecs else 'Échec'} : {len(echecs)} contrôle(s) en échec.")
    return 1 if echecs else 0


if __name__ == "__main__":
    sys.exit(main())
