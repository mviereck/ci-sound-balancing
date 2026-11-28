// ============================================================
// MARKDOWN-DOKUMENTE (Architektur: 00-markdown-dokumente-architektur.md)
// Einzige Stelle, die Markdown laedt, rendert und cimbel:-Links aufloest.
// ============================================================

// Bekannte Haupt-Reiter-Schluessel (data-tab in index.html). Wird benutzt, um
// bei einem cimbel:-Link zwischen Reiter-Sprung und Dokument zu unterscheiden.
const MDDOC_TAB_KEYS = [
  "intro", "setup", "messungen", "ergebnisse", "verlaufsanalyse",
  "kurven", "schieber", "frequenzbaender", "player", "file",
  "unterstuetzung", "links",
];

// Ordner der Markdown-Dokumente und aktuelle Sprache -> Dateiname.
// Fallback auf .de.md, wenn die Sprachdatei fehlt.
function _mddocUrl(name, lang) {
  return "doku/" + name + "." + lang + ".md";
}

// Laedt ein Dokument lazy: versucht die aktuelle Sprache, faellt auf Deutsch
// zurueck. Gibt den Markdown-Text zurueck (oder wirft bei komplettem Fehlschlag).
async function _mddocFetch(name) {
  // Sprache: die modulglobale `lang` aus i18n.js (dort `let lang = "de"`,
  // gesetzt in applyLang). Fallback auf das langSelect-Element.
  const curLang = (typeof lang === "string" && lang) ? lang
    : (document.getElementById("langSelect")
       ? document.getElementById("langSelect").value : "de");
  const tryLangs = (curLang === "de") ? ["de"] : [curLang, "de"];
  let lastErr = null;
  for (const l of tryLangs) {
    try {
      const resp = await fetch(_mddocUrl(name, l));
      if (resp.ok) return await resp.text();
      lastErr = new Error("HTTP " + resp.status + " fuer " + _mddocUrl(name, l));
    } catch (e) {
      lastErr = e;
    }
  }
  throw lastErr || new Error("Dokument nicht ladbar: " + name);
}

// Rendert ein Dokument in ein Ziel-Element. name = Dokumentname ohne Sprache
// und Endung (z.B. "usb-anleitung"). targetEl = DOM-Element.
// Lazy: erst beim Aufruf wird geladen und gerendert.
async function mdRenderDoc(name, targetEl) {
  if (!targetEl) return;
  // Typografie-Klasse fuer das gerenderte Markdown (stellt die vom globalen
  // Reset entfernten Abstaende/Einrueckungen wieder her, CImbel.css .md-content).
  targetEl.classList.add("md-content");
  try {
    const md = await _mddocFetch(name);
    targetEl.innerHTML = marked.parse(md);
    _mddocWireLinks(targetEl);
  } catch (e) {
    targetEl.innerHTML = '<p style="color:var(--danger,#c00)">'
      + "Dokument konnte nicht geladen werden: " + name + "</p>";
    if (typeof console !== "undefined") console.error("mdRenderDoc", name, e);
  }
}

// Nach dem Rendern: alle <a href="cimbel:..."> auf den internen Resolver
// umbiegen. Externe Links (http/https) bleiben unberuehrt, bekommen aber
// target=_blank + rel, falls nicht gesetzt.
function _mddocWireLinks(rootEl) {
  rootEl.querySelectorAll("a[href]").forEach((a) => {
    const href = a.getAttribute("href") || "";
    if (href.indexOf("cimbel:") === 0) {
      const ziel = href.slice("cimbel:".length);
      a.setAttribute("href", "#");
      a.addEventListener("click", (ev) => {
        ev.preventDefault();
        mddocResolve(ziel);
      });
    } else if (href.indexOf("http://") === 0 || href.indexOf("https://") === 0) {
      if (!a.getAttribute("target")) a.setAttribute("target", "_blank");
      a.setAttribute("rel", "noopener");
    }
  });
}

// Dokument-Viewer: oeffnet ein Nicht-Reiter-Dokument im Panel panel-doku.
// Merkt sich den vorher aktiven Reiter fuer den Zurueck-Weg.
let _mddocPrevTab = "intro";
function mddocOpenViewer(name) {
  const aktiv = document.querySelector(".tab.active");
  if (aktiv && aktiv.dataset.tab) _mddocPrevTab = aktiv.dataset.tab;
  // Panel direkt aktivieren (panel-doku hat keinen Reiter-Button).
  document.querySelectorAll(".panel").forEach((p) => {
    p.classList.toggle("active", p.id === "panel-doku");
  });
  document.querySelectorAll(".tab").forEach((t) => t.classList.remove("active"));
  const el = document.getElementById("dokuViewerMd");
  if (el) mdRenderDoc(name, el);
  if (typeof window !== "undefined") window.scrollTo(0, 0);
}

// Zurueck zum vorher aktiven Reiter.
function mddocViewerBack() {
  if (typeof switchTab === "function") switchTab(_mddocPrevTab);
}

// Loest ein cimbel:-Ziel auf. Reiter -> switchTab/switchSubtab.
// Sonst -> Dokument im Dokument-Viewer (mddocOpenViewer, kommt in BA 728;
// hier Fallback-Warnung, falls noch nicht vorhanden).
function mddocResolve(ziel) {
  const slash = ziel.indexOf("/");
  const haupt = (slash === -1) ? ziel : ziel.slice(0, slash);
  if (MDDOC_TAB_KEYS.indexOf(haupt) !== -1) {
    if (typeof switchTab === "function") switchTab(haupt);
    if (slash !== -1 && typeof switchSubtab === "function") {
      const sub = ziel.slice(slash + 1);
      switchSubtab(haupt, sub);
    }
    if (typeof window !== "undefined") window.scrollTo(0, 0);
    return;
  }
  // Kein Reiter -> Dokument. Viewer kommt in BA 728.
  if (typeof mddocOpenViewer === "function") {
    mddocOpenViewer(ziel);
  } else if (typeof console !== "undefined") {
    console.warn("mddocResolve: Dokument-Viewer noch nicht vorhanden:", ziel);
  }
}
