#!/usr/bin/env bash
#
# image-vorbereiten.sh
# --------------------
# Laeuft IM VM-Master ("CImbelUSB"), bevor das Auslieferungs-Image gebaut wird.
# Bereitet den Master vor: Desktop-Teil (Erinnerungen) und Konsolen-Teil
# (Aufraeumen, Pruefen, skel, SSH). Danach wird am Dev-Rechner aus dem VDI das
# kleine Download-Image gebaut (.scripts/wartung/stick-image-bauen.sh).
#
# ZWEI PHASEN -- das Skript erkennt selbst, wo es laeuft:
#
#   1) Im DESKTOP (XFCE-Sitzung aktiv): zeigt die Desktop-Checkliste (Dinge,
#      die nur mit laufendem Desktop gehen) und loescht NICHTS. Am Ende der
#      Hinweis: abmelden -> Strg+Alt+F2 -> Text-Konsole -> Skript erneut.
#
#   2) Auf der TEXT-KONSOLE (keine Sitzung): der eigentliche Lauf --
#      A) Aufraeumen  B) Pruefen  C) skel neu  Z) SSH kappen.
#      Keine laufende Sitzung, damit ~/.cache und skel ohne offene Dateien
#      sauber sind.
#
# Reihenfolge-Invarianten im Konsolen-Teil:
#   - C (skel neu) MUSS nach A laufen, sonst wandern geloeschte Daten ueber den
#     alten skel doch ins Image (skel = Kopie des home).
#   - Z (SSH kappen + Guest Additions deinstallieren) ist der ALLERLETZTE
#     Schritt, nach Snapshot-Bestaetigung; danach kein SSH mehr zur VM und keine
#     Guest Additions mehr (Master-Komfort nur noch im Snapshot).
#
# Danach: VM herunterfahren, dann am Dev-Rechner
#   sudo .scripts/wartung/stick-image-bauen.sh
#
# Pflege-Quelle in stick-files/ (versioniert, kommt per git pull auf den Stick).
# Lauf nur im VM-Master (systemd-detect-virt = oracle).
#
# Aufruf:                          bash image-vorbereiten.sh
# Nur ansehen, nichts aendern:     bash image-vorbereiten.sh --trockenlauf

set -uo pipefail

# ----- Konfiguration (verifiziert am Master CImbelUSB) ----------------------
HOME_CACHE="$HOME/.cache"
FF_BASE="$HOME/.config/mozilla/firefox"
INTERN_ROOT="/mnt/daten/cimbel-intern"
OPUS_ROOT="$INTERN_ROOT/opus"
OPUS_MIN_NAME="testsaetze-hagermann"          # einzige erlaubte Audio-Kategorie
EIRA_DATA="$HOME/.local/share/eira"
MOSAIC_DB="$HOME/.local/share/mosaic/cache.db"
TRASH_HOME="$HOME/.local/share/Trash"
TRASH_DATEN="/mnt/daten/.Trash-1000"
GROW_UNIT="cimbel-firstboot-grow.service"
GROW_MARKER="/var/lib/cimbel/firstboot-grow-done"
EFI_FALLBACK="/boot/efi/EFI/BOOT/BOOTX64.EFI"
DATEN_LABEL_SOLL="cimbeldaten"
RESET_CORE="$INTERN_ROOT/git/ci-sound-balancing/stick-files/Systempflege/reset_core.py"
SSH_HOSTKEYS_GLOB="/etc/ssh/ssh_host_*"

TROCKEN=0
[ "${1:-}" = "--trockenlauf" ] && TROCKEN=1

# ----- Helfer ---------------------------------------------------------------
log()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
ok()   { printf '\033[1;32m  OK  %s\033[0m\n' "$*"; }
info() { printf '\033[1;36m  -   %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m  !!  %s\033[0m\n' "$*" >&2; WARNUNGEN=$((WARNUNGEN+1)); }
die()  { printf '\033[1;31mFEHLER: %s\033[0m\n' "$*" >&2; exit 1; }
WARNUNGEN=0

do_rm() {
  if [ "$TROCKEN" -eq 1 ]; then printf '  [trocken] rm -rf %s\n' "$*"; else rm -rf "$@"; fi
}
run_root() {
  if [ "$TROCKEN" -eq 1 ]; then printf '  [trocken] sudo %s\n' "$*"; else sudo "$@"; fi
}
manuelles_tor() {
  local titel="$1" text="$2" antwort=""
  printf '\n\033[1;35m--- Manueller Schritt: %s ---\033[0m\n' "$titel"
  printf '%s\n' "$text"
  if [ "$TROCKEN" -eq 1 ]; then printf '  [trocken] (keine Bestaetigung noetig)\n'; return 0; fi
  while true; do
    printf '\033[1;35mErledigt / fortfahren? [j = ja / n = abbrechen] \033[0m'
    read -r antwort </dev/tty
    case "$antwort" in
      j|J|ja|Ja) ok "bestaetigt: $titel"; return 0 ;;
      n|N|nein)  return 1 ;;
      *) printf '  bitte j oder n\n' ;;
    esac
  done
}

# ----- 0. Nur im VM-Master --------------------------------------------------
VIRT="$(systemd-detect-virt 2>/dev/null || echo unknown)"
[ "$VIRT" = "oracle" ] || die "Nicht im VM-Master (systemd-detect-virt='$VIRT', erwartet 'oracle'). \
Dieses Skript bereitet den MASTER vor und darf nie auf einem ausgelieferten Stick laufen."
ok "VM-Master erkannt (systemd-detect-virt=oracle)"

# ----- Phasen-Erkennung: Desktop-Sitzung aktiv? -----------------------------
if pgrep -u "$USER" -x xfce4-session >/dev/null 2>&1 || [ -n "${DISPLAY:-}" ]; then
  DESKTOP_AKTIV=1
else
  DESKTOP_AKTIV=0
fi

# ===========================================================================
# PHASE 1 -- DESKTOP: nur Checkliste/Erinnerungen, nichts loeschen
# ===========================================================================
if [ "$DESKTOP_AKTIV" -eq 1 ]; then
  log "PHASE 1 (Desktop) -- Checkliste; es wird NICHTS geloescht"
  cat <<'EOF'

Diese Dinge jetzt im Desktop erledigen (sie gehen NUR mit laufendem Desktop):

  [ ] 1. Systempflege oeffnen und ALLE Updates ausfuehren:
         CImbel, eira, Pico-ASHA, Audios, System.
         (Das Aufraeum-Skript installiert/aktualisiert nichts -- Updates
          muessen vorher manuell gezogen sein.)

  [ ] 2. Dateimanager Thunar: Ansicht -> "Verborgene Dateien anzeigen"
         AUSschalten (Strg+H). Der Auslieferungszustand zeigt keine
         versteckten Dateien.

Wenn alles erledigt ist:
  -> ABMELDEN, dann Strg+Alt+F2 (Text-Konsole), als cimbel einloggen,
     und dieses Skript dort ERNEUT starten. Dann laeuft der Aufraeum-,
     Pruef- und skel-Teil.
EOF
  exit 0
fi

# ===========================================================================
# PHASE 2 -- TEXT-KONSOLE: Aufraeumen / Pruefen / skel / SSH
# ===========================================================================
ok "keine Desktop-Sitzung aktiv (Text-Konsole) -- Phase 2"
[ "$TROCKEN" -eq 1 ] && log "TROCKENLAUF -- es wird nichts geloescht/geaendert, nichts gefragt"

# ----- A) Aufraeumen --------------------------------------------------------
log "A) Aufraeumen"

# A1 journal
log "A1  journal eindampfen (--vacuum-size=1M)"
run_root journalctl --vacuum-size=1M

# A2 apt clean (immer) + autoremove (nur wenn wirklich etwas ansteht)
log "A2  apt-Cache leeren"
run_root apt-get clean
log "A2b apt autoremove (nur falls Pakete anstehen)"
if [ "$TROCKEN" -eq 1 ]; then
  printf '  [trocken] sudo apt-get autoremove --dry-run; bei >0 zu entfernen: Liste + Bestaetigung + -y\n'
else
  AR_DRY="$(sudo apt-get autoremove --dry-run 2>/dev/null)"
  # Zusammenfassungszeile: "... N zu entfernen ..." (de) bzw. "N to remove" (en)
  AR_N="$(printf '%s\n' "$AR_DRY" | grep -oE '[0-9]+ (zu entfernen|to remove)' | grep -oE '^[0-9]+' | head -n1)"
  AR_N="${AR_N:-0}"
  if [ "$AR_N" -eq 0 ]; then
    info "nichts zu entfernen -- uebersprungen"
  else
    echo "  autoremove wuerde $AR_N Paket(e) entfernen:"
    printf '%s\n' "$AR_DRY" | grep -E '^ ' | sed 's/^/   /'
    if manuelles_tor "apt autoremove ausfuehren? ($AR_N Paket(e))" "Entfernt die oben gelisteten, nicht mehr benoetigten Pakete."; then
      sudo apt-get autoremove -y
    else
      warn "autoremove uebersprungen (nicht bestaetigt)."
    fi
  fi
fi

# A3 ~/.cache komplett
log "A3  ~/.cache komplett leeren"
do_rm "$HOME_CACHE"/*

# A3b Firefox-Profil: security_state + storage (Profil selbst bleibt)
log "A3b Firefox-Profil: security_state + storage entfernen (Profil bleibt)"
shopt -s nullglob
FF_GEFUNDEN=0
for prof in "$FF_BASE"/*.default-esr "$FF_BASE"/*.default; do
  [ -d "$prof" ] || continue
  FF_GEFUNDEN=1
  do_rm "$prof/security_state" "$prof/storage"
done
shopt -u nullglob
[ "$FF_GEFUNDEN" -eq 1 ] || warn "kein Firefox-Profil (*.default-esr) in $FF_BASE -- uebersprungen."

# A4 __pycache__ unter cimbel-intern
log "A4  __pycache__ unter $INTERN_ROOT entfernen"
if [ "$TROCKEN" -eq 1 ]; then
  find "$INTERN_ROOT" -name __pycache__ -type d 2>/dev/null | sed 's/^/  [trocken] rm -rf /'
else
  find "$INTERN_ROOT" -name __pycache__ -type d -prune -exec rm -rf {} + 2>/dev/null || true
fi

# A6 bash-History
log "A6  ~/.bash_history entfernen"
do_rm "$HOME/.bash_history"

# A8 Papierkorb home
log "A8  Papierkorb home leeren ($TRASH_HOME)"
do_rm "$TRASH_HOME/files"/* "$TRASH_HOME/info"/*

# A9 Papierkorb der Datenpartition (ext4, /mnt/daten)
log "A9  Papierkorb Datenpartition leeren ($TRASH_DATEN)"
do_rm "$TRASH_DATEN/files"/* "$TRASH_DATEN/info"/*

# A18 eira-Laufzeitdaten
log "A18 eira-Daten entfernen ($EIRA_DATA) -- persoenliche BT-Keys/CI-MAC"
do_rm "$EIRA_DATA"

# A19 mosaic-Cache
log "A19 mosaic-Cache entfernen ($MOSAIC_DB)"
do_rm "$MOSAIC_DB"

# ----- B) Pruefen + melden --------------------------------------------------
log "B) Voraussetzungen pruefen"

# B1 Grow-Dienst + Marker
if systemctl is-enabled "$GROW_UNIT" >/dev/null 2>&1; then
  ok "Grow-Dienst enabled ($GROW_UNIT)"
else
  warn "Grow-Dienst NICHT enabled. Beheben: sudo systemctl enable $GROW_UNIT"
fi
if [ -e "$GROW_MARKER" ]; then
  warn "Grow-Marker vorhanden ($GROW_MARKER) -> Image waechst nicht. \
Beheben: sudo rm -f $GROW_MARKER && sudo systemctl enable $GROW_UNIT"
else
  ok "kein Grow-Marker"
fi

# B2 ext4-Label der Datenpartition (/mnt/daten). Der Grow-Dienst erkennt die
# zu vergroessernde Partition u.a. am Label "cimbeldaten" -- stimmt es nicht,
# waechst der Stick nicht.
DATEN_DEV="$(findmnt -no SOURCE /mnt/daten 2>/dev/null || true)"
DATEN_LABEL="$(lsblk -no LABEL "$DATEN_DEV" 2>/dev/null | head -n1 || true)"
if [ "$DATEN_LABEL" = "$DATEN_LABEL_SOLL" ]; then
  ok "ext4-Label = '$DATEN_LABEL_SOLL' ($DATEN_DEV)"
else
  warn "ext4-Label ist '$DATEN_LABEL' statt '$DATEN_LABEL_SOLL'. \
Beheben (gemountet moeglich): sudo e2label $DATEN_DEV $DATEN_LABEL_SOLL"
fi

# B3 EFI-Fallback (root-only; "nicht pruefbar" != "fehlt")
EFI_PRUEF="$(sudo sh -c "test -e '$EFI_FALLBACK' && echo DA || echo FEHLT" 2>/dev/null)"
case "$EFI_PRUEF" in
  DA)    ok "EFI-Fallback vorhanden ($EFI_FALLBACK)" ;;
  FEHLT) warn "EFI-Fallback FEHLT ($EFI_FALLBACK). Beheben: grub-install --removable ..." ;;
  *)     warn "EFI-Fallback nicht pruefbar. Von Hand: sudo test -e $EFI_FALLBACK" ;;
esac

# B4 Opus: Minimum vorhanden UND nicht mehr als das Minimum
if [ ! -d "$OPUS_ROOT/$OPUS_MIN_NAME" ]; then
  warn "Opus-Minimum FEHLT ($OPUS_ROOT/$OPUS_MIN_NAME) -- pruefen."
else
  # jede WEITERE Kategorie (Unterordner) neben dem Minimum ist unnoetiger Ballast
  EXTRA="$(find "$OPUS_ROOT" -maxdepth 1 -mindepth 1 -type d ! -name "$OPUS_MIN_NAME" 2>/dev/null)"
  if [ -n "$EXTRA" ]; then
    warn "Opus enthaelt MEHR als das Minimum -- unnoetiger Ballast im Image:"
    printf '%s\n' "$EXTRA" | sed 's/^/        /' >&2
    warn "Diese zusaetzlichen Audio-Kategorien vor dem Bau entfernen (Platz)."
  else
    ok "Opus = nur Minimum ($OPUS_MIN_NAME), kein Ballast"
  fi
fi

# B5 Passwort-Hinweis (nur Erinnerung)
log "B5  Passwort-Hinweis"
info "Login-Passwort muss ab Werk 'cimbel' sein. Falls geaendert: 'passwd' zuruecksetzen."

# B6 kein Firefox
if pgrep -u "$USER" -x firefox >/dev/null 2>&1; then
  warn "Firefox laeuft noch -> beenden."
else
  ok "kein Firefox-Prozess"
fi

# Stopp vor C, falls Warnungen offen
if [ "$WARNUNGEN" -gt 0 ] && [ "$TROCKEN" -eq 0 ]; then
  warn "$WARNUNGEN Warnung(en) aus Block B offen. Bitte beheben, dann erneut starten."
  die "Abbruch vor skel-Erzeugen und SSH-Entfernen (offene Warnungen)."
fi

# ----- C) skel neu erzeugen (nach A!) ---------------------------------------
# Das Skript ruft reset_core.py skel-erzeugen nach Bestaetigung SELBST auf
# (kein Terminalwechsel). Muss nach Block A laufen, sonst traegt der skel den
# alten, unbereinigten home-Stand (inkl. eira-Keys) ins Image.
log "C) skel-Werkskopie"
if manuelles_tor "skel-Werkskopie jetzt neu erzeugen?" \
"Erzeugt die Werks-Kopie aus dem GERADE aufgeraeumten home-Stand (ohne
eira-Keys/Caches, mit korrigierter XDG-/mosaic-Config). Das Skript ruft dafuer
  python3 $RESET_CORE skel-erzeugen
selbst auf. Muss NACH dem Aufraeumen passieren, sonst landen die geloeschten
Daten ueber den alten skel doch wieder im Image."; then
  # skel-erzeugen schreibt nach /usr/local/share/cimbel-skel (root) -> sudo.
  # HOME ist in reset_core.py fest /home/cimbel, daher unter sudo korrekt.
  if [ "$TROCKEN" -eq 1 ]; then
    printf '  [trocken] sudo python3 %s skel-erzeugen\n' "$RESET_CORE"
  else
    log "skel wird erzeugt ..."
    if sudo python3 "$RESET_CORE" skel-erzeugen; then
      ok "skel-Werkskopie neu erzeugt"
    else
      warn "skel-erzeugen fehlgeschlagen -- Ausgabe oben pruefen!"
    fi
  fi
else
  warn "skel NICHT neu erzeugt -- Image traegt evtl. alten home-Stand!"
fi

# ----- Z) SSH kappen + Guest Additions entfernen (allerletzter Schritt) ------
# Beides hinter DERSELBEN Snapshot-Bestaetigung: nach dem Snapshot ist die VM
# "verbraucht" (kein SSH, keine Additions), der Snapshot ist der einzige
# Rueckweg -- so bleibt der Master-Komfort (Aufloesung/Clipboard) im Snapshot
# erhalten, das ausgelieferte Image traegt aber weder SSH noch Guest Additions.
log "Z) SSH-Zugang UND Guest Additions entfernen (allerletzter Schritt)"
if manuelles_tor "VM-Snapshot gemacht? Danach KEIN SSH + keine Guest Additions mehr!" \
"Jetzt in VirtualBox einen Snapshot der VM erstellen -- einziger Rueckweg.
Gleich werden SSH-Host-Keys geloescht, openssh-server entfernt UND die
VirtualBox Guest Additions deinstalliert (sonst melden sie sich beim Login auf
echter Hardware). Der Master-Komfort bleibt NUR ueber den Snapshot erhalten.
Bestaetige NUR, wenn der Snapshot existiert."; then
  log "Z1  SSH-Host-Keys loeschen"
  if [ "$TROCKEN" -eq 1 ]; then
    printf '  [trocken] sudo rm -f %s\n' "$SSH_HOSTKEYS_GLOB"
  else
    sudo sh -c "rm -f $SSH_HOSTKEYS_GLOB" && ok "Host-Keys geloescht"
  fi
  log "Z2  openssh-server entfernen (purge)"
  run_root apt-get purge -y openssh-server

  log "Z3  VirtualBox Guest Additions deinstallieren (ISO-Installer-uninstall)"
  # Per Oracle-ISO installiert -> KEIN apt-Paket. Der Installer legt
  # /opt/VBoxGuestAdditions-<ver>/uninstall.sh an (stoppt die vboxadd-Dienste
  # und loescht alle Additions-Dateien samt Paket-Autostart). Versions-Glob,
  # nicht hartkodiert.
  GA_UNINST="$(ls -d /opt/VBoxGuestAdditions-*/uninstall.sh 2>/dev/null | head -n1)"
  if [ -z "$GA_UNINST" ]; then
    info "keine Guest-Additions-uninstall.sh gefunden -- schon entfernt, uebersprungen."
  elif [ "$TROCKEN" -eq 1 ]; then
    printf '  [trocken] sudo sh %s  (+ VM-Guard-Reste entfernen)\n' "$GA_UNINST"
  else
    if sudo sh "$GA_UNINST"; then
      ok "Guest Additions deinstalliert"
    else
      warn "Guest-Additions-uninstall meldete Fehler -- Ausgabe oben pruefen."
    fi
    # Reste des frueheren VM-Guard-/Gate-Konzepts (durch die Deinstallation
    # gegenstandslos) mitnehmen, damit kein toter VBox-Autostart zurueckbleibt.
    sudo rm -f /usr/local/bin/vboxclient-vm-guard \
               /etc/xdg/autostart/vboxclient.desktop \
               "$HOME/.config/autostart/vboxclient.desktop" \
               /usr/local/share/cimbel-skel/.config/autostart/vboxclient.desktop 2>/dev/null
    sudo rm -rf /etc/systemd/system/vboxadd.service.d \
                /etc/systemd/system/vboxadd-service.service.d 2>/dev/null
    ok "VM-Guard-Reste entfernt"
  fi
else
  warn "SSH-/Additions-Entfernen uebersprungen -- Image traegt noch openssh-server \
(offener Port) UND die Guest Additions (Login-Meldung auf echter Hardware)!"
fi

# ----- Abschluss ------------------------------------------------------------
log "Zusammenfassung"
if [ "$WARNUNGEN" -eq 0 ]; then ok "Keine Warnungen."; else warn "$WARNUNGEN Warnung(en) -- oben pruefen."; fi

cat <<'EOF'

Naechste Schritte:
  1. VM herunterfahren.
  2. Am Dev-Rechner: sudo .scripts/wartung/stick-image-bauen.sh

Vollstaendiger Ablauf: stick-files/image-vorbereiten/image-bau-ablauf.md
EOF

exit 0
