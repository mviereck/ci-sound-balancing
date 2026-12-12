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
// und Endung (z.B. "intro-usb"). targetEl = DOM-Element.
// Lazy: erst beim Aufruf wird geladen und gerendert.
// imViewer=true: Aufruf aus dem eigenstaendigen Dokument-Tab (doku-viewer.html)
// -- dann wird der [cimbel:owntab]-Marker unterdrueckt (man ist schon im
// eigenen Tab; ein Selbst-Link waere sinnlos).
async function mdRenderDoc(name, targetEl, imViewer) {
  if (!targetEl) return;
  // Typografie-Klasse fuer das gerenderte Markdown (stellt die vom globalen
  // Reset entfernten Abstaende/Einrueckungen wieder her, CImbel.css .md-content).
  targetEl.classList.add("md-content");
  try {
    const md = await _mddocFetch(name);
    targetEl.innerHTML = marked.parse(md);
    _mddocBuildToc(targetEl);
    _mddocBuildOwnTab(targetEl, name, imViewer);
    _mddocWireLinks(targetEl);
  } catch (e) {
    targetEl.innerHTML = '<p style="color:var(--danger,#c00)">'
      + "Dokument konnte nicht geladen werden: " + name + "</p>";
    if (typeof console !== "undefined") console.error("mdRenderDoc", name, e);
  }
}

// Nach dem Rendern: alle <a href="cimbel:..."> auf den internen Resolver
// umbiegen. Externe Links (http/https) bleiben unberuehrt, bekommen aber
// target=_blank + rel, falls nicht gesetzt. Reine #anker-Links (Inhalts-
// verzeichnis) scrollen in-page, OHNE den location.hash zu aendern -- sonst
// faengt CImbels Reiter-Hash-Navigation (tabs-eq.js popstate/init-Restore)
// den Anker als Reiternamen ab und zeigt eine leere Seite.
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
    } else if (href.indexOf("#") === 0 && href.length > 1) {
      // In-Page-Anker (TOC): selbst scrollen, Hash nicht setzen.
      const id = href.slice(1);
      a.addEventListener("click", (ev) => {
        ev.preventDefault();
        const ziel = rootEl.querySelector("#" + CSS.escape(id))
                  || document.getElementById(id);
        if (ziel) ziel.scrollIntoView({ behavior: "smooth", block: "start" });
      });
    } else if (href.indexOf("http://") === 0 || href.indexOf("https://") === 0) {
      if (!a.getAttribute("target")) a.setAttribute("target", "_blank");
      a.setAttribute("rel", "noopener");
    }
  });
}

// Ueberschriftstext -> ID-Slug: Umlaute aufloesen, Kleinbuchstaben, nur
// a-z0-9 und Bindestrich. Beispiel: "Teil A: Hardware" -> "teil-a-hardware".
function _mddocSlug(text) {
  return (text || "")
    .toLowerCase()
    .replace(/ä/g, "ae").replace(/ö/g, "oe").replace(/ü/g, "ue")
    .replace(/ß/g, "ss")
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "");
}

// Inhaltsverzeichnis: Wenn im gerenderten Dokument ein Absatz mit genau dem
// Text "[[toc]]" steht, wird er durch eine Navigation aus den h2/h3-Ueber-
// schriften ersetzt. Jede h2/h3 bekommt eine eindeutige id (Kollision -> -2,
// -3 ...). Ohne Marker passiert nichts. Anker-Sprunglinks sind native
// #id-Links (von _mddocWireLinks unangetastet gelassen).
function _mddocBuildToc(rootEl) {
  // Marker-Absatz suchen (marked rendert "[[toc]]" als <p>[[toc]]</p>).
  let marker = null;
  rootEl.querySelectorAll("p").forEach((p) => {
    if (!marker && p.textContent.trim() === "[[toc]]") marker = p;
  });
  if (!marker) return;

  // IDs an alle h2/h3 vergeben (eindeutig).
  const benutzt = {};
  const heads = rootEl.querySelectorAll("h2, h3");
  heads.forEach((h) => {
    let slug = _mddocSlug(h.textContent) || "abschnitt";
    if (benutzt[slug]) {
      benutzt[slug] += 1;
      slug = slug + "-" + benutzt[slug];
    } else {
      benutzt[slug] = 1;
    }
    h.id = slug;
  });

  // Navigation aufbauen.
  const nav = document.createElement("nav");
  nav.className = "md-toc";
  const titel = (typeof t === "function") ? t("mdTocTitle") : "Inhalt";
  const h = document.createElement("div");
  h.className = "md-toc-title";
  h.textContent = titel;
  nav.appendChild(h);
  const ul = document.createElement("ul");
  heads.forEach((head) => {
    const li = document.createElement("li");
    li.className = (head.tagName === "H3") ? "md-toc-l3" : "md-toc-l2";
    const a = document.createElement("a");
    a.setAttribute("href", "#" + head.id);
    a.textContent = head.textContent;
    li.appendChild(a);
    ul.appendChild(li);
  });
  nav.appendChild(ul);
  marker.replaceWith(nav);
}

// Eigener-Tab-Marker: Steht im Dokument ein Absatz mit genau dem Text
// "[cimbel:owntab]", wird er durch einen Link ersetzt, der das Dokument allein
// in einem neuen Browser-Tab oeffnet (doku-viewer.html?doc=<name>&lang=<lang>).
// So kann der Nutzer zwischen Lesen und CImbel-Bedienung wechseln. Der Link
// ersetzt den Marker an seiner Stelle im Text. imViewer=true unterdrueckt den
// Link (man ist schon im eigenen Tab) und entfernt nur den Marker-Absatz.
function _mddocBuildOwnTab(rootEl, name, imViewer) {
  let marker = null;
  rootEl.querySelectorAll("p").forEach((p) => {
    if (!marker && p.textContent.trim() === "[cimbel:owntab]") marker = p;
  });
  if (!marker) return;
  if (imViewer) { marker.remove(); return; }

  const curLang = (typeof lang === "string" && lang) ? lang : "de";
  const a = document.createElement("a");
  a.className = "md-owntab";
  a.setAttribute("href",
    "doku-viewer.html?doc=" + encodeURIComponent(name)
    + "&lang=" + encodeURIComponent(curLang));
  a.setAttribute("target", "_blank");
  a.setAttribute("rel", "noopener");
  a.textContent = (typeof t === "function")
    ? t("mdOwnTab") : "Diesen Text in einem neuen Reiter öffnen";
  const wrap = document.createElement("p");
  wrap.className = "md-owntab-p";
  wrap.appendChild(a);
  marker.replaceWith(wrap);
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

// Optionaler Dokument-Navigations-Hook. Ist er gesetzt, uebernimmt er im
// Resolver den Dokument-Zweig (Nicht-Reiter-Ziel) statt des In-App-Viewers
// mddocOpenViewer. Der eigenstaendige Dokument-Tab (doku-viewer.html) setzt
// ihn, um interne Dokument-Links im selben Tab neu zu rendern -- dort gibt es
// kein panel-doku. Eine Resolver-Stelle, zwei Kontexte.
let _mddocDocNav = null;

// Loest ein cimbel:-Ziel auf. Reiter -> switchTab/switchSubtab.
// Nicht-Reiter -> Dokument: im Viewer-Kontext ueber _mddocDocNav, sonst im
// In-App-Dokument-Viewer (mddocOpenViewer).
// Zwei Kontexte, eine Regel: In der App ist "<reiter>/<sub>" ein Reiter-Sprung;
// in der eigenstaendigen Dokumentenansicht (kein switchTab) gibt es keine
// Reiter, dort IST dasselbe Ziel das Dokument "<reiter>-<sub>" (z.B.
// "intro/lang" -> Datei intro-lang). Dokumentname folgt mechanisch aus dem
// Ziel (Bindestrich statt Schraegstrich), keine Abbildungstabelle.
function mddocResolve(ziel) {
  const slash = ziel.indexOf("/");
  const haupt = (slash === -1) ? ziel : ziel.slice(0, slash);
  if (MDDOC_TAB_KEYS.indexOf(haupt) !== -1) {
    if (typeof switchTab === "function") {
      switchTab(haupt);
      if (slash !== -1 && typeof switchSubtab === "function") {
        switchSubtab(haupt, ziel.slice(slash + 1));
      }
      if (typeof window !== "undefined") window.scrollTo(0, 0);
      return;
    }
    // Kein switchTab (Dokumentenansicht): Reiter-Ziel als Dokument deuten.
    if (slash !== -1 && typeof _mddocDocNav === "function") {
      _mddocDocNav(haupt + "-" + ziel.slice(slash + 1));
    }
    return;
  }
  // Kein Reiter -> Dokument.
  if (typeof _mddocDocNav === "function") {
    _mddocDocNav(ziel);
  } else if (typeof mddocOpenViewer === "function") {
    mddocOpenViewer(ziel);
  } else if (typeof console !== "undefined") {
    console.warn("mddocResolve: kein Dokument-Ziel-Handler:", ziel);
  }
}
