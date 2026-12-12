// Unterdrückt history.pushState während Initialisierung und popstate-Restaurierung
let _suppressHashPush = false;

// ============================================================
// SUBTABS
// ============================================================
function switchSubtab(parent, subtab) {
  // BA 173: Sperr-Guard L2 — taube Seite blockiert Vergleichstests
  const deaf = evalDeafState();
  const subs = LOCKED_SUBTABS_L2[parent] || [];
  if (deaf.hasDeaf && subs.indexOf(subtab) !== -1) {
    if (typeof tabLockShowModal === "function") tabLockShowModal("sideDeaf");
    return;
  }
  // BA 629: Sperr-Guard L1b — Implantat-Angaben unvollstaendig sperrt
  // alle Sub-Reiter ausser Sprachtest. Modal-Grund = aktueller L1-Reason.
  if (typeof isSubtabLockedL1b === "function" && isSubtabLockedL1b(parent, subtab)) {
    if (typeof tabLockShowModal === "function") {
      const st = (typeof evalTabLockState === "function") ? evalTabLockState() : null;
      tabLockShowModal(st ? st.reason : null);
    }
    return;
  }
  _switchSubtabInternal(parent, subtab);
}

function _switchSubtabInternal(parent, subtab) {
  // Subtab-Buttons
  document.querySelectorAll(`.subtab[data-parent="${parent}"]`).forEach((b) => {
    b.classList.toggle("active", b.dataset.subtab === subtab);
  });
  // Subpanels
  document.querySelectorAll(`[id^="subpanel-${parent}-"]`).forEach((p) => {
    const name = p.id.replace(`subpanel-${parent}-`, "");
    p.classList.toggle("active", name === subtab);
  });
  // Callbacks
  if (parent === "ergebnisse" && subtab === "elektrodenlautstaerke") ELL_renderResults();
  if (parent === "ergebnisse" && subtab === "stereobalance") {
    STB_checkData();
    STB_drawChart();
  }
  if (parent === "ergebnisse" && subtab === "freqmatch") {
    FRQ_renderResults();
  }
  if (parent === "ergebnisse" && subtab === "latenz") {
    if (typeof LTZ_renderResults === "function") LTZ_renderResults();
  }
  if (parent === "ergebnisse" && subtab === "sprachtest") {
    if (typeof SNR_renderResults === "function") SNR_renderResults();
  }
  if (parent === "messungen" && subtab === "stereobalance") {
    STB_checkData();
  }
  if (parent === "messungen" && subtab === "freqmatch") {
    if (typeof FRQ_applyLang === "function") FRQ_applyLang();
    if (typeof _FRQ_refreshTabState === "function") _FRQ_refreshTabState();
  }
  // Sub-Tab-Wechsel weg vom Latenz-Tab: Test stoppen
  if (parent === "messungen" && subtab !== "latenz") {
    if (typeof LTZ_active !== "undefined" && LTZ_active
        && typeof LTZ_stopTest === "function") {
      LTZ_stopTest();
      if (typeof LTZ_updateButtonStates === "function") LTZ_updateButtonStates();
      if (typeof updateTabLockState === "function") updateTabLockState();
    }
  }
  if (parent === "intro") {
    _introRenderMd(subtab);
  }
  // BA 163: pro Browser-Tab
  try { sessionStorage.setItem("ci-lb-subtab-" + parent, subtab); } catch (e) {}
  if (!_suppressHashPush) history.pushState(null, "", "#" + parent + ":" + subtab);
}

// ============================================================
// BA 172: TAB-SPERRE L1
// ------------------------------------------------------------
// Sperrt Haupt-Reiter, wenn die Implantat-Angaben unzureichend
// sind. Sperr-Schwelle und Tab-Liste sind hier zentral.
// ============================================================
// BA 629: "messungen" und "ergebnisse" sind NICHT mehr pauschal
// L1-gesperrt — sie bleiben erreichbar, damit der Sprachtest-Sub-Reiter
// immer zugaenglich ist. Die Sperre wandert auf ihre Sub-Reiter (alle
// ausser "sprachtest"), siehe isSubtabLockedL1b / subtabLockApplyL1b unten.
const LOCKED_TABS_L1 = ["kurven", "schieber", "frequenzbaender", "verlaufsanalyse"];

// Liefert den aktuellen Sperr-Zustand:
//   { locked: false, reason: null }                 — frei
//   { locked: true,  reason: "unconfigured" }       — fehlende Angaben
//   { locked: true,  reason: "bothAcoustic" }       — beide Seiten akustisch
function evalTabLockState() {
  const lC = (sideData.left  && sideData.left.config)  || "unknown";
  const rC = (sideData.right && sideData.right.config) || "unknown";
  const isAc = (c) => c === "normal" || c === "shoh";
  if (isAc(lC) && isAc(rC)) return { locked: true, reason: "bothAcoustic" };
  if (lC === "unknown" || rC === "unknown") return { locked: true, reason: "unconfigured" };
  const lMfr = sideData.left  && sideData.left.manufacturer;
  const rMfr = sideData.right && sideData.right.manufacturer;
  const validMfr = (m) => !!m && m !== "unknown";
  // Jede CI-Seite muss einen Hersteller haben — sonst Sperre,
  // auch wenn die andere Seite vollständig konfiguriert ist.
  if (lC === "ci" && !validMfr(lMfr)) return { locked: true, reason: "unconfigured" };
  if (rC === "ci" && !validMfr(rMfr)) return { locked: true, reason: "unconfigured" };
  const lCI = lC === "ci" && validMfr(lMfr);
  const rCI = rC === "ci" && validMfr(rMfr);
  if (!lCI && !rCI) return { locked: true, reason: "unconfigured" };
  return { locked: false, reason: null };
}

// Visuelle Sperre setzen und ggf. den aktuellen Tab zurückwechseln,
// falls er nun gesperrt wäre.
function tabLockApply() {
  const state = evalTabLockState();
  window._tabLockState = state;
  LOCKED_TABS_L1.forEach((name) => {
    const btn = document.querySelector('.tab[data-tab="' + name + '"]');
    if (btn) btn.classList.toggle("tab-locked", state.locked);
  });
  if (state.locked) {
    // Wenn der User aktuell auf einem nun gesperrten Tab steht, sanft auf
    // den Implantat-Reiter zurückwechseln, damit kein inkonsistenter
    // Inhalt sichtbar bleibt. KEIN Modal in diesem Fall — der User
    // ändert ja gerade die Implantat-Angaben.
    const activeTabEl = document.querySelector(".tab.active");
    const activeName  = activeTabEl ? activeTabEl.dataset.tab : null;
    if (activeName && LOCKED_TABS_L1.indexOf(activeName) !== -1) {
      _switchTabInternal("setup");
    }
  }
  // BA 173: Sub-Tab- und Player-Bereich-Sperre L2/L3 mit nachziehen
  if (typeof subtabLockApply === "function") subtabLockApply();
  // BA 629: Sub-Reiter-Sperre L1b (alle ausser Sprachtest bei L1-Sperre)
  if (typeof subtabLockApplyL1b === "function") subtabLockApplyL1b();
  // BA387: playerLockApply entfaellt -> die drei Button-Sperren direkt rufen.
  if (typeof plUpdBalLock  === "function") plUpdBalLock();
  if (typeof plUpdLatLock  === "function") plUpdLatLock();
  if (typeof plUpdWarpLock === "function") plUpdWarpLock();
}

// Zeigt das Sperr-Modal mit der zur Reason passenden Variante.
function tabLockShowModal(reason) {
  const modal = document.getElementById("tabLockModal");
  if (!modal) return;
  const titleEl = modal.querySelector(".tab-lock-title");
  const bodyEl  = modal.querySelector(".tab-lock-body");
  if (reason === "bothAcoustic") {
    if (titleEl) titleEl.textContent = t("tabLockTitleBothAc");
    if (bodyEl)  bodyEl.innerHTML    = t("tabLockBodyBothAc");
  } else if (reason === "sideDeaf") {
    if (titleEl) titleEl.textContent = t("tabLockTitleSideDeaf");
    if (bodyEl)  bodyEl.innerHTML    = t("tabLockBodySideDeaf");
  } else {
    if (titleEl) titleEl.textContent = t("tabLockTitleStd");
    if (bodyEl)  bodyEl.innerHTML    = t("tabLockBodyStd");
  }
  modal.classList.add("active");
}

function tabLockHideModal() {
  const modal = document.getElementById("tabLockModal");
  if (modal) modal.classList.remove("active");
}

// BA 172: Close-Handler für Tab-Sperr-Modal
document.addEventListener("DOMContentLoaded", function () {
  const closeBtn = document.getElementById("tabLockCloseBtn");
  if (closeBtn) closeBtn.addEventListener("click", tabLockHideModal);
});

// ============================================================
// BA 173: SUB-TAB-SPERRE L2 — eine Seite taub
// ------------------------------------------------------------
// Sperrt Sub-Reiter in „Messungen", wenn mindestens eine Seite
// auf „Taub" steht (config === "deaf"). Die betroffenen Tests
// vergleichen beide Seiten und sind dann nicht sinnvoll.
// ============================================================
const LOCKED_SUBTABS_L2 = {
  messungen: ["stereobalance", "latenz", "freqmatch"],
};

// Liefert {hasDeaf, deafSide}. deafSide ist die zuerst gefundene
// taube Seite (left vor right) und wird aktuell nicht weiter genutzt;
// das Feld bleibt für mögliche Wortlaut-Erweiterungen reserviert.
function evalDeafState() {
  const lC = (sideData.left  && sideData.left.config)  || "unknown";
  const rC = (sideData.right && sideData.right.config) || "unknown";
  if (lC === "deaf") return { hasDeaf: true, deafSide: "left" };
  if (rC === "deaf") return { hasDeaf: true, deafSide: "right" };
  return { hasDeaf: false, deafSide: null };
}

function subtabLockApply() {
  const deaf = evalDeafState();
  Object.keys(LOCKED_SUBTABS_L2).forEach(function (parent) {
    const subs = LOCKED_SUBTABS_L2[parent];
    subs.forEach(function (sub) {
      const btn = document.querySelector(
        '.subtab[data-parent="' + parent + '"][data-subtab="' + sub + '"]'
      );
      if (btn) btn.classList.toggle("tab-locked", deaf.hasDeaf);
    });
    if (deaf.hasDeaf) {
      const activeSubBtn = document.querySelector(
        '.subtab.active[data-parent="' + parent + '"]'
      );
      const activeSub = activeSubBtn ? activeSubBtn.dataset.subtab : null;
      if (activeSub && subs.indexOf(activeSub) !== -1) {
        // Auto-Rückwechsel auf den ersten freien Sub-Reiter „test"
        // (Elektrodenlautstärke). Kein Modal — der User ändert
        // gerade die Implantat-Angaben.
        if (typeof _switchSubtabInternal === "function") {
          _switchSubtabInternal(parent, "test");
        }
      }
    }
  });
}

// ============================================================
// BA 629: SUB-TAB-SPERRE L1b — Implantat-Angaben unvollstaendig
// ------------------------------------------------------------
// Wenn die L1-Sperre greift (evalTabLockState().locked), sind
// "messungen" und "ergebnisse" NICHT mehr als Ganzes gesperrt,
// damit der Sprachtest erreichbar bleibt. Stattdessen werden alle
// ihre Sub-Reiter AUSSER "sprachtest" gesperrt.
//
// Eigener Grund, absichtlich getrennt von der L2-Sperre (taube
// Seite): anderer Ausloeser, andere Frei-Liste.
// ============================================================

// Die Eltern-Reiter, deren Sub-Reiter bei L1-Sperre betroffen sind.
const L1B_PARENTS = ["messungen", "ergebnisse"];
// Sub-Reiter, der bei L1-Sperre IMMER frei bleibt.
const L1B_FREE_SUBTAB = "sprachtest";

// Ist der Sub-Reiter (parent/subtab) durch die L1b-Sperre blockiert?
function isSubtabLockedL1b(parent, subtab) {
  if (L1B_PARENTS.indexOf(parent) === -1) return false;
  if (subtab === L1B_FREE_SUBTAB) return false;
  return evalTabLockState().locked;
}

function subtabLockApplyL1b() {
  const locked = evalTabLockState().locked;
  L1B_PARENTS.forEach(function (parent) {
    document
      .querySelectorAll('.subtab[data-parent="' + parent + '"]')
      .forEach(function (btn) {
        const sub = btn.dataset.subtab;
        const lock = locked && sub !== L1B_FREE_SUBTAB;
        btn.classList.toggle("tab-locked", lock);
      });
    // Nur den SICHTBAREN Eltern-Reiter zurechtschalten. Ein verstecktes
    // Umschalten wuerde per _switchSubtabInternal -> pushState faelschlich
    // die Adresszeile auf z.B. #ergebnisse:sprachtest setzen, obwohl der
    // Nutzer auf der Intro-Seite steht. Versteckte Eltern-Reiter werden
    // ohnehin beim Eintritt von _switchTabInternal versorgt.
    const parentPanelVisible = (function () {
      const panel = document.getElementById("panel-" + parent);
      return !!(panel && panel.classList.contains("active"));
    })();
    if (locked && parentPanelVisible) {
      // Steht der User auf einem nun gesperrten Sub-Reiter dieses
      // Eltern-Reiters, auf den Sprachtest wechseln. Kein Modal —
      // der User aendert gerade die Implantat-Angaben.
      const activeSubBtn = document.querySelector(
        '.subtab.active[data-parent="' + parent + '"]'
      );
      const activeSub = activeSubBtn ? activeSubBtn.dataset.subtab : null;
      if (activeSub && activeSub !== L1B_FREE_SUBTAB) {
        if (typeof _switchSubtabInternal === "function") {
          _switchSubtabInternal(parent, L1B_FREE_SUBTAB);
        }
      }
    }
  });
}

// ============================================================
// TABS
// ============================================================
function switchTab(n) {
  // Guard: Verhindere Tab-Wechsel während aktiver Test
  const anyTestRunning = ELL_testAct
    || (typeof STB_running !== "undefined" && STB_running)
    || (typeof FRQ_running !== "undefined" && FRQ_running)
    || (typeof LTZ_active !== "undefined" && LTZ_active);
  if (anyTestRunning && n !== "messungen") {
    return; // Tab-Wechsel blockiert
  }
  // BA 172: Sperr-Guard L1 — bei gesperrtem Tab Modal zeigen statt zu wechseln
  const lockState = window._tabLockState;
  if (lockState && lockState.locked && LOCKED_TABS_L1.indexOf(n) !== -1) {
    tabLockShowModal(lockState.reason);
    return;
  }
  _switchTabInternal(n);
}

// BA 172: interner Tab-Wechsel ohne Sperr-Check. Wird von switchTab und von
// tabLockApply (Rückwechsel auf Implantat-Tab) genutzt.
function _switchTabInternal(n) {
  document
    .querySelectorAll(".tab")
    .forEach((t) => t.classList.toggle("active", t.dataset.tab === n));
  document
    .querySelectorAll(".panel")
    .forEach((p) => p.classList.toggle("active", p.id === "panel-" + n));
  // BA 629: Bei aktiver L1-Sperre auf "messungen"/"ergebnisse" direkt
  // den Sprachtest zeigen — die anderen Sub-Reiter sind gesperrt.
  if ((n === "messungen" || n === "ergebnisse")
      && typeof evalTabLockState === "function"
      && evalTabLockState().locked) {
    const activeSubBtn = document.querySelector(
      '.subtab.active[data-parent="' + n + '"]'
    );
    const activeSub = activeSubBtn ? activeSubBtn.dataset.subtab : null;
    if (activeSub !== "sprachtest" && typeof _switchSubtabInternal === "function") {
      _switchSubtabInternal(n, "sprachtest");
    }
  }
  if (n === "ergebnisse") {
    // Aktiven Sub-Tab prüfen; falls keiner aktiv oder aktiver leer, sinnvollen wählen
    const activeSubtab = document.querySelector('.subtab[data-parent="ergebnisse"].active');
    const currentName = activeSubtab ? activeSubtab.dataset.subtab : null;
    // Snapshot-Trennung: Meszauswertung lesen, nicht ELL_raw roh.
    const hasBal = typeof ELL_testData === "function"
      && ELL_testData().gemessen.some(Boolean);
    const hasFR = typeof FRQ_eval !== "undefined" && FRQ_eval.length > 0;
    const hasLR = typeof STB_testData === "function" && STB_testData().value !== null;
    if (!currentName || currentName === "elektrodenlautstaerke") {
      // Default-Auswahl: Tab mit Daten bevorzugen
      // BA 251: hasJdg entfaellt; reine Bal/FR-Logik bleibt.
      if (!hasBal && hasFR) {
        switchSubtab("ergebnisse", "freqmatch");
        return;
      }
    }
    ELL_renderResults();
    if (currentName === "freqmatch") FRQ_renderResults();
  }
  if (n === "player") {
    plCheck();
  }
  if (n === "frequenzbaender") {
    // Oberen Glaettungsgraphen beim Reiter-Eintritt neu zeichnen: der
    // Init-Render (init.js) lief bei verstecktem Reiter -> clientWidth ~0
    // -> gestaucht, bis der Tooltip-Handler ihn spaeter neu zeichnet.
    // Jetzt ist der Reiter sichtbar; Breite stimmt (auch fuer den Druck).
    if (typeof _frqGlaettUpdate === "function") _frqGlaettUpdate();
    if (typeof FRQ_renderBaenderTab === "function") FRQ_renderBaenderTab();
  }
  if (n === "kurven") {
    kurvenELLTabelleBauen();
    kurvenELLChartZeichnen();
  }
  if (n === "schieber") {
    if (typeof schieberELLRebuild === "function") schieberELLRebuild();
  }
  if (n === "verlaufsanalyse") {
    // Reiter-Eintritt: bei verstecktem Panel war clientWidth ~0 -> Heatmap/
    // Trend/Kurve gestaucht. Jetzt sichtbar, Breite stimmt -> neu zeichnen
    // (gleiche Falle wie frequenzbaender oben).
    if (typeof window.zaRedraw === "function") window.zaRedraw();
  }
  // BA 163: pro Browser-Tab
  try { sessionStorage.setItem("ci-lb-activeTab", n); } catch (e) {}
  if (!_suppressHashPush) history.pushState(null, "", "#" + n);
}

// Funktion zum Sperren/Entsperren der Tabs und Side-Select während Test
// Delegiert an lockTestTabs (test-ui.js) für einheitliche Handhabung
function updateTabLockState() {
  const locked = ELL_testAct || (typeof STB_running !== "undefined" && STB_running)
                          || (typeof FRQ_running !== "undefined" && FRQ_running)
                          || (typeof LTZ_active !== "undefined" && LTZ_active);
  var activeTestId = null;
  if (ELL_testAct) activeTestId = 'elektrodenlautstaerke';
  else if (typeof STB_running !== "undefined" && STB_running) activeTestId = 'stereobalance';
  else if (typeof FRQ_running !== "undefined" && FRQ_running) activeTestId = 'freqmatch';
  else if (typeof LTZ_active !== "undefined" && LTZ_active) activeTestId = 'latenz';
  lockTestTabs(locked, activeTestId);
  // BA 249: lockedHint liegt in der neuen API unter els.header.lockedHint,
  // nicht direkt auf els. _buildTestPanelNew setzt das DOM-Flag beim
  // Start/Stop selbst (test-ui.js: Start = hidden=false, Stop = hidden=true);
  // diese Schleife synchronisiert nur den Querzustand (z.B. nach Tab-Wechsel).
  if (typeof ELL_testEls !== "undefined" && ELL_testEls
      && ELL_testEls.header && ELL_testEls.header.lockedHint) {
    ELL_testEls.header.lockedHint.hidden = !ELL_testAct;
  }
  if (typeof STB_els !== "undefined" && STB_els
      && STB_els.header && STB_els.header.lockedHint) {
    STB_els.header.lockedHint.hidden = !(typeof STB_running !== "undefined" && STB_running);
  }
  if (typeof FRQ_els !== "undefined" && FRQ_els
      && FRQ_els.header && FRQ_els.header.lockedHint) {
    FRQ_els.header.lockedHint.hidden = !(typeof FRQ_running !== "undefined" && FRQ_running);
  }
  if (typeof LTZ_els !== "undefined" && LTZ_els
      && LTZ_els.header && LTZ_els.header.lockedHint) {
    LTZ_els.header.lockedHint.hidden = !(typeof LTZ_active !== "undefined" && LTZ_active);
  }
  // ciSideSelect auch sperren
  const sideSelect = document.getElementById("ciSideSelect");
  if (sideSelect) sideSelect.disabled = locked;
}

// ============================================================
// EQ TOGGLE BUTTON
// ============================================================

// BA385: Einheitlicher Toggle-Button-Stil fuer die Player-Einstellungen-Box.
// Erzeugt dynamisch "checkmark Name AN" (aktiv, gruen) bzw. "Name AUS"
// (inaktiv, grau) aus EINEM Name-Key. Keine doppelten i18n-Keys mehr pro Toggle.
function styleToggleBtn(btnId, active, nameKey) {
  const btn = document.getElementById(btnId);
  if (!btn) return;
  const name = t(nameKey);
  btn.textContent = active ? ("✓ " + name + " " + t("toggleOn"))
                           : (name + " " + t("toggleOff"));
  btn.classList.toggle("is-active", active);
}

function updPlSrcButtons() {
  styleToggleBtn("plSrcMeasBtn",   plSrcMeas,   "plSrcMeas");
  styleToggleBtn("plSrcLevelsBtn", plSrcLevels, "plSrcLevels");
  styleToggleBtn("plSrcCurvesBtn", plSrcCurves, "plSrcCurves");
  // Sync hidden legacy select (best effort)
  const sel = document.getElementById("plSrc");
  if (sel) {
    if (plSrcMeas && (plSrcLevels || plSrcCurves)) sel.value = "both";
    else if (plSrcMeas) sel.value = "measured";
    else if (plSrcLevels || plSrcCurves) sel.value = "levels";
    else sel.value = "measured";
  }
  // Faktor-Dropdown mit gespeichertem Wert synchronisieren
  const fSel = document.getElementById("plSrcMeasFactorSel");
  if (fSel && typeof plSrcMeasFactor !== "undefined") {
    fSel.value = parseFloat(plSrcMeasFactor).toFixed(1);
  }
  updEqToggleBtn();
}
function updEqToggleBtn() {
  styleToggleBtn("plEqToggle", plEqOn, "plEqName");
  // BA385: Sichtbarkeit aller vom Master gesteuerten Box-Zeilen mitschalten.
  if (typeof plUpdMasterVisibility === "function") plUpdMasterVisibility();
}

function updBalApplyBtn() {
  const btn = document.getElementById("plBalApplyBtn");
  if (!btn) return;
  // Grund-Beschriftung (AN/AUS). Sperr-Zustand (Taub ODER seitenweise
  // Absenkung), Ausgrauen, Hinweistext und Dropdown-Sichtbarkeit liegen
  // ausschliesslich in plUpdBalLock (player.js) — eine Schreibstelle.
  styleToggleBtn("plBalApplyBtn", plApplyBalance, "plBalName");
  const sel = document.getElementById("plBalModeSelect");
  if (sel) sel.value = (typeof plBalanceMode !== "undefined") ? plBalanceMode : "sym";
  if (typeof plUpdBalLock === "function") plUpdBalLock();
}

function updLatApplyBtn() {
  const btn = document.getElementById("plLatApplyBtn");
  if (!btn) return;
  // Beschriftung; Sperre/opacity/cursor liegen ausschliesslich in
  // plUpdLatLock (player.js) — eine Schreibstelle.
  if (typeof plApplyLatency === "undefined") return;
  styleToggleBtn("plLatApplyBtn", plApplyLatency, "plLatName");
  if (typeof plUpdLatLock === "function") plUpdLatLock();
}

// ============================================================
// INTRO-SUB-REITER: MARKDOWN LAZY RENDERN
// ============================================================
const _introMdDone = {};
function _introRenderMd(subtab) {
  if (_introMdDone[subtab]) return;
  // Dokumentname folgt mechanisch aus dem Sub-Reiter ("intro-" + subtab,
  // Dateien doku/intro-<subtab>.<lang>.md); nur die DOM-Element-ID ist
  // unregelmaessig und bleibt tabelliert.
  const elId = { kurz: "introKurzMd", lang: "introLangMd", usb: "introUsbMd" }[subtab];
  if (!elId) return;
  const el = document.getElementById(elId);
  if (el && typeof mdRenderDoc === "function") {
    mdRenderDoc("intro-" + subtab, el);
    _introMdDone[subtab] = true;
  }
}

function _introMdInvalidate() {
  const vorher = Object.keys(_introMdDone);
  for (const k of vorher) delete _introMdDone[k];
  const aktiv = document.querySelector('.subtab.active[data-parent="intro"]');
  if (aktiv) _introRenderMd(aktiv.dataset.subtab);
}

// ============================================================
// URL-HASH: BACK/FORWARD-NAVIGATION
// ============================================================
window.addEventListener("popstate", () => {
  const hash = location.hash.slice(1);
  if (!hash) return;
  const [tab, sub] = hash.split(":");
  _suppressHashPush = true;
  if (tab) switchTab(tab);
  if (sub) switchSubtab(tab, sub);
  _suppressHashPush = false;
});


