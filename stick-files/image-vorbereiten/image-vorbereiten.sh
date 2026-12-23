#!/usr/bin/env bash
#
# image-vorbereiten.sh
# --------------------
# Laeuft IM VM-Master ("CImbelUSB"), bevor das Auslieferungs-Image gebaut wird.
# Raeumt den Master auf, prueft die Boot-/Dienst-Voraussetzungen und fuehrt
# durch die wenigen manuellen Schritte, damit das spaeter am Dev-Rechner aus
# dem VDI gebaute Image (.scripts/wartung/stick-image-bauen.sh) klein ist und
# beim Nutzer korrekt anwaechst.
#
# WICHTIG -- von der TEXT-KONSOLE ausfuehren, NICHT im laufenden Desktop:
#   Erst abmelden, dann mit Strg+Alt+F2 auf eine Text-Konsole wechseln, als
#   cimbel einloggen und dieses Skript starten. Grund: Es leert ~/.cache und
#   erzeugt danach die skel-Werkskopie; eine laufende XFCE-Sitzung haelt
#   Cache-Dateien offen und wuerde in den skel kopiert. Das Skript VERWEIGERT
#   sich, solange eine Desktop-Sitzung laeuft.
#
# Reihenfolge ist sicherheitsrelevant:
#   A) Aufraeumen  -> schafft freien Platz; raeumt u.a. eira-BT-Keys aus dem home.
#   B) Pruefen     -> Boot-/Dienst-Voraussetzungen; offene Warnung stoppt vor C.
#   C) skel neu    -> MUSS nach A laufen, sonst wandern geloeschte Daten ueber
#                     den skel doch ins Image (skel = Kopie des home).
#   Z) SSH/openssh -> ALLERLETZTER Schritt, nach Snapshot-Bestaetigung; kappt
#                     den SSH-Zugang zur VM unwiderruflich.
#
# Danach: VM herunterfahren, dann am Dev-Rechner
#   sudo .scripts/wartung/stick-image-bauen.sh
#
# Pflege-Quelle in stick-files/ (versioniert, kommt per git pull auf den Stick).
# Lauf nur im VM-Master (systemd-detect-virt = oracle).
#
# Aufruf (auf der Text-Konsole):   bash image-vorbereiten.sh
# Nur ansehen, nichts aendern:     bash image-vorbereiten.sh --trockenlauf

set -uo pipefail

# ----- Konfiguration (verifiziert am Master CImbelUSB) ----------------------
HOME_CACHE="$HOME/.cache"
FF_BASE="$HOME/.config/mozilla/firefox"
INTERN_ROOT="/mnt/daten/cimbel-intern"
EIRA_DATA="$HOME/.local/share/eira"
MOSAIC_DB="$HOME/.local/share/mosaic/cache.db"
TRASH_HOME="$HOME/.local/share/Trash"
TRASH_NTFS="/mnt/daten/.Trash-1000"
GROW_UNIT="cimbel-firstboot-grow.service"
GROW_MARKER="/var/lib/cimbel/firstboot-grow-done"
EFI_FALLBACK="/boot/efi/EFI/BOOT/BOOTX64.EFI"
DATEN_LABEL_SOLL="cimbeldaten"
OPUS_MIN="$INTERN_ROOT/opus/testsaetze-hagermann"
RESET_CORE="$INTERN_ROOT/git/ci-sound-balancing/stick-files/Systempflege/reset_core.py"
SSH_HOSTKEYS_GLOB="/etc/ssh/ssh_host_*"

TROCKEN=0
[ "${1:-}" = "--trockenlauf" ] && TROCKEN=1

# ----- Helfer ---------------------------------------------------------------
log()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
ok()   { printf '\033[1;32m  OK  %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m  !!  %s\033[0m\n' "$*" >&2; WARNUNGEN=$((WARNUNGEN+1)); }
die()  { printf '\033[1;31mFEHLER: %s\033[0m\n' "$*" >&2; exit 1; }
WARNUNGEN=0

# Loeschen mit Trockenlauf-Anzeige. Nimmt beliebig viele Pfade/Globs.
do_rm() {
  if [ "$TROCKEN" -eq 1 ]; then
    printf '  [trocken] rm -rf %s\n' "$*"
  else
    rm -rf "$@"
  fi
}

# root-Befehl mit Trockenlauf-Anzeige.
run_root() {
  if [ "$TROCKEN" -eq 1 ]; then
    printf '  [trocken] sudo %s\n' "$*"
  else
    sudo "$@"
  fi
}

# Manuelles Tor: Titel + Text zeigen, auf Bestaetigung warten. Rueckgabe 0 = ja.
# Im Trockenlauf nur Hinweis, keine Wartezeit.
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

# ----- 0a. Nur im VM-Master -------------------------------------------------
VIRT="$(systemd-detect-virt 2>/dev/null || echo unknown)"
[ "$VIRT" = "oracle" ] || die "Nicht im VM-Master (systemd-detect-virt='$VIRT', erwartet 'oracle'). \
Dieses Skript raeumt den MASTER auf und darf nie auf einem ausgelieferten Stick laufen."
ok "VM-Master erkannt (systemd-detect-virt=oracle)"

# ----- 0b. Keine laufende Desktop-Sitzung (sonst ~/.cache/skel unsauber) ----
if pgrep -u "$USER" -x xfce4-session >/dev/null 2>&1 || [ -n "${DISPLAY:-}" ]; then
  die "Es laeuft eine Desktop-Sitzung (xfce4-session / DISPLAY gesetzt).
Bitte ABMELDEN, dann mit Strg+Alt+F2 auf eine Text-Konsole wechseln, als
cimbel einloggen und dieses Skript dort erneut starten. Nur ohne Desktop
sind ~/.cache und der skel sauber (keine offenen Dateien)."
fi
ok "keine Desktop-Sitzung aktiv (Text-Konsole)"

[ "$TROCKEN" -eq 1 ] && log "TROCKENLAUF -- es wird nichts geloescht/geaendert, nichts gefragt"

# ===========================================================================
# A) AUFRAEUMEN -- freien Platz schaffen, persoenliche Spuren entfernen
# ===========================================================================
log "A) Aufraeumen"

# A1 systemd-journal eindampfen (groesster Posten)
log "A1  journal eindampfen (--vacuum-size=1M)"
run_root journalctl --vacuum-size=1M

# A2 apt: Cache leeren (auto) + autoremove (dry-run zeigen, dann bestaetigen)
log "A2  apt-Cache leeren + autoremove"
run_root apt-get clean
if [ "$TROCKEN" -eq 1 ]; then
  printf '  [trocken] sudo apt-get autoremove --dry-run  (dann auf Bestaetigung -y)\n'
else
  echo "  autoremove -- Vorschau, was entfernt wuerde:"
  sudo apt-get autoremove --dry-run 2>/dev/null | grep -E 'entfernt|REMOVE|Entf' || echo "  (nichts zu entfernen)"
  if manuelles_tor "apt autoremove ausfuehren?" "Entfernt die oben angezeigten, nicht mehr benoetigten Pakete."; then
    sudo apt-get autoremove -y
  else
    warn "autoremove uebersprungen (nicht bestaetigt)."
  fi
fi

# A3 Benutzer-Cache komplett (Firefox-Cache, thumbnails, mesa, clipman-Historie)
log "A3  ~/.cache komplett leeren"
do_rm "$HOME_CACHE"/*

# A3b Firefox-Profil: nur security_state + storage (regenerierbar; Profil bleibt)
log "A3b Firefox-Profil: security_state + storage entfernen (Profil bleibt erhalten)"
shopt -s nullglob
FF_PROFILE_GEFUNDEN=0
for prof in "$FF_BASE"/*.default-esr "$FF_BASE"/*.default; do
  [ -d "$prof" ] || continue
  FF_PROFILE_GEFUNDEN=1
  do_rm "$prof/security_state" "$prof/storage"
done
shopt -u nullglob
[ "$FF_PROFILE_GEFUNDEN" -eq 1 ] || warn "kein Firefox-Profil (*.default-esr) in $FF_BASE gefunden -- uebersprungen."

# A4 Python-Bytecode-Caches unter cimbel-intern
log "A4  __pycache__ unter $INTERN_ROOT entfernen"
if [ "$TROCKEN" -eq 1 ]; then
  find "$INTERN_ROOT" -name __pycache__ -type d 2>/dev/null | sed 's/^/  [trocken] rm -rf /'
else
  find "$INTERN_ROOT" -name __pycache__ -type d -prune -exec rm -rf {} + 2>/dev/null || true
fi

# A6 bash-History
log "A6  ~/.bash_history entfernen"
do_rm "$HOME/.bash_history"

# A8 Papierkorb home (ext4): Inhalt leeren, Ordner bleiben
log "A8  Papierkorb home leeren ($TRASH_HOME)"
do_rm "$TRASH_HOME/files"/* "$TRASH_HOME/info"/*

# A9 Papierkorb NTFS /mnt/daten: Inhalt leeren
log "A9  Papierkorb NTFS leeren ($TRASH_NTFS)"
do_rm "$TRASH_NTFS/files"/* "$TRASH_NTFS/info"/*

# A18 eira-Laufzeitzustand (BT-Keys, CI-MAC, Config, Logs) -- ganzer Ordner
log "A18 eira-Daten entfernen ($EIRA_DATA) -- persoenliche BT-Keys/CI-MAC"
do_rm "$EIRA_DATA"

# A19 mosaic-Cache-DB (persoenliche Recherche-Spuren; legt sich neu an)
log "A19 mosaic-Cache entfernen ($MOSAIC_DB)"
do_rm "$MOSAIC_DB"

# ===========================================================================
# B) PRUEFEN + MELDEN -- offene Warnung stoppt vor Block C
# ===========================================================================
log "B) Voraussetzungen pruefen"

# B1 Erstboot-Grow: Dienst enabled UND kein Marker
if systemctl is-enabled "$GROW_UNIT" >/dev/null 2>&1; then
  ok "Grow-Dienst enabled ($GROW_UNIT)"
else
  warn "Grow-Dienst NICHT enabled -> Datenpartition waechst beim Nutzer nicht. \
Beheben: sudo systemctl enable $GROW_UNIT"
fi
if [ -e "$GROW_MARKER" ]; then
  warn "Grow-Marker vorhanden ($GROW_MARKER) -> Image wuerde NICHT anwachsen. \
Beheben: sudo rm -f $GROW_MARKER && sudo systemctl enable $GROW_UNIT"
else
  ok "kein Grow-Marker"
fi

# B2 NTFS-Label der Datenpartition
DATEN_DEV="$(findmnt -no SOURCE /mnt/daten 2>/dev/null || true)"
DATEN_LABEL="$(lsblk -no LABEL "$DATEN_DEV" 2>/dev/null | head -n1 || true)"
if [ "$DATEN_LABEL" = "$DATEN_LABEL_SOLL" ]; then
  ok "NTFS-Label = '$DATEN_LABEL_SOLL' ($DATEN_DEV)"
else
  warn "NTFS-Label ist '$DATEN_LABEL' statt '$DATEN_LABEL_SOLL' -> Grow greift nicht. \
Beheben (ungemountet): sudo ntfslabel $DATEN_DEV $DATEN_LABEL_SOLL"
fi

# B3 EFI-Fallback (root-only; "nicht pruefbar" != "fehlt")
EFI_PRUEF="$(sudo sh -c "test -e '$EFI_FALLBACK' && echo DA || echo FEHLT" 2>/dev/null)"
case "$EFI_PRUEF" in
  DA)    ok "EFI-Fallback vorhanden ($EFI_FALLBACK)" ;;
  FEHLT) warn "EFI-Fallback FEHLT ($EFI_FALLBACK) -> Stick bootet evtl. nur am Build-Rechner. \
Beheben: grub-install --removable ... (s. image-bau-ablauf.md)" ;;
  *)     warn "EFI-Fallback nicht pruefbar (kein root-Zugriff). Von Hand: sudo test -e $EFI_FALLBACK" ;;
esac

# B4 Opus-Minimum unangetastet
if [ -d "$OPUS_MIN" ]; then
  ok "Opus-Minimum vorhanden ($OPUS_MIN) -- bleibt"
else
  warn "Opus-Minimum FEHLT ($OPUS_MIN) -- pruefen."
fi

# B5 Login-Passwort soll Auslieferungs-Default 'cimbel' sein (nur Hinweis)
#    Echttest ohne Klartext: passwd -S zeigt nur Status, nicht das Passwort.
#    Darum kein harter Test -- nur Erinnerung.
log "B5  Passwort-Hinweis"
ok "Login-Passwort muss ab Werk 'cimbel' sein. Falls geaendert: 'passwd' zuruecksetzen."

# B6 Kein Firefox-Prozess (auf der Konsole ohnehin erfuellt)
if pgrep -u "$USER" -x firefox >/dev/null 2>&1; then
  warn "Firefox laeuft noch -> beenden (kein Profil-Lock ins Image)."
else
  ok "kein Firefox-Prozess"
fi

# Stopp vor Block C, falls Warnungen offen sind
if [ "$WARNUNGEN" -gt 0 ] && [ "$TROCKEN" -eq 0 ]; then
  warn "$WARNUNGEN Warnung(en) aus Block B offen. Bitte oben beheben, dann erneut starten."
  die "Abbruch vor skel-Erzeugen und SSH-Entfernen (offene Warnungen)."
fi

# ===========================================================================
# C) skel-Werkskopie neu erzeugen -- MUSS nach dem Aufraeumen (Block A) laufen
# ===========================================================================
log "C) skel-Werkskopie"
manuelles_tor "skel-Werkskopie neu erzeugen (nach dem Aufraeumen!)" \
"Jetzt (als cimbel) ausfuehren, damit der skel den aufgeraeumten home-Stand
traegt (ohne eira-Keys, ohne Caches, mit korrigierter XDG-/mosaic-Config):

    python3 $RESET_CORE skel-erzeugen

Ohne diesen Schritt NACH dem Aufraeumen landen die geloeschten Daten ueber
den alten skel doch wieder im Image." || warn "skel NICHT neu erzeugt -- Image traegt evtl. alten home-Stand!"

# ===========================================================================
# Z) ALLERLETZTER SCHRITT -- Snapshot, dann SSH kappen (unwiderruflich)
# ===========================================================================
log "Z) SSH-Zugang entfernen (allerletzter Schritt)"
if manuelles_tor "VM-Snapshot gemacht? Danach KEIN SSH mehr moeglich!" \
"Jetzt in VirtualBox einen Snapshot der VM erstellen -- er ist der einzige
Rueckweg, denn gleich werden SSH-Host-Keys geloescht und openssh-server
entfernt. Ohne Snapshot kommst du nicht mehr per SSH in die VM.

Bestaetige NUR, wenn der Snapshot existiert."; then
  log "Z1  SSH-Host-Keys loeschen"
  if [ "$TROCKEN" -eq 1 ]; then
    printf '  [trocken] sudo rm -f %s\n' "$SSH_HOSTKEYS_GLOB"
  else
    sudo sh -c "rm -f $SSH_HOSTKEYS_GLOB" && ok "Host-Keys geloescht"
  fi
  log "Z2  openssh-server entfernen (purge)"
  run_root apt-get purge -y openssh-server
else
  warn "SSH-Entfernen uebersprungen -- das Image traegt noch openssh-server (offener Port)!"
fi

# ===========================================================================
log "Zusammenfassung"
if [ "$WARNUNGEN" -eq 0 ]; then
  ok "Keine Warnungen."
else
  warn "$WARNUNGEN Warnung(en) -- oben pruefen."
fi

cat <<'EOF'

Naechste Schritte:
  1. VM herunterfahren.
  2. Am Dev-Rechner: sudo .scripts/wartung/stick-image-bauen.sh

Vollstaendiger Ablauf: stick-files/image-vorbereiten/image-bau-ablauf.md
EOF

exit 0
