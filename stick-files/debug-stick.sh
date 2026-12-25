#!/usr/bin/env bash
#
# debug-stick.sh
# --------------
# Diagnose fuer den GEBOOTETEN Offline-Stick (echte Hardware). Prueft die fuenf
# bekannten USB-Boot-Problemfelder und meldet je Punkt Ist-Zustand + Bewertung
# (OK / PROBLEM / INFO). Rein lesend -- veraendert NICHTS (growpart nur
# --dry-run).
#
# Aufruf auf dem gebooteten Stick (am besten mit root, dann auch Journal/dmesg):
#   sudo bash /mnt/daten/cimbel-intern/git/ci-sound-balancing/stick-files/debug-stick.sh
# Ohne sudo laeuft es auch -- die root-pflichtigen Teile werden dann markiert
# uebersprungen.
set -uo pipefail

# ----- Farb-/Melde-Helfer ---------------------------------------------------
sec()  { printf '\n\033[1;34m========== %s ==========\033[0m\n' "$*"; }
ok()   { printf '  \033[1;32mOK     \033[0m%s\n' "$*"; }
bad()  { printf '  \033[1;31mPROBLEM\033[0m %s\n' "$*"; PROBLEME=$((PROBLEME+1)); }
inf()  { printf '  \033[1;36mINFO   \033[0m%s\n' "$*"; }
sub()  { printf '    %s\n' "$*"; }
PROBLEME=0
IS_ROOT=0; [ "$(id -u)" -eq 0 ] && IS_ROOT=1
# journalctl/dmesg/growpart brauchen root; ohne sudo markieren wir das.
R() { if [ "$IS_ROOT" -eq 1 ]; then "$@"; else sudo -n "$@" 2>/dev/null || { echo "(root noetig -- mit sudo erneut starten)"; return 1; }; fi; }

# ----- Boot-Medium bestimmen (wie firstboot-grow) ---------------------------
ROOT_SRC="$(findmnt -n -o SOURCE / 2>/dev/null || true)"
DISK_NAME="$(lsblk -no PKNAME "$ROOT_SRC" 2>/dev/null | head -n1 || true)"
DISK="/dev/${DISK_NAME:-?}"
REPO="/mnt/daten/cimbel-intern/git/ci-sound-balancing"

sec "0. UMGEBUNG"
VIRT="$(systemd-detect-virt 2>/dev/null || true)"; VIRT_RC=$?
inf "systemd-detect-virt = '${VIRT:-<leer>}' (Exit $VIRT_RC)"
if [ "$VIRT" = "none" ] || [ -z "$VIRT" ]; then
  ok "laeuft auf echter Hardware (kein VM-Hypervisor)"
else
  inf "laeuft in Virtualisierung '$VIRT' -- einige Bewertungen gelten nur auf echter Hardware"
fi
inf "Boot-Medium: Root=$ROOT_SRC  Disk=$DISK"

# ============================================================================
sec "1. GROW (Datenpartition auf voller Stickgroesse?)"
DATEN_DEV="$(findmnt -no SOURCE /mnt/daten 2>/dev/null || true)"
inf "Datenpartition: ${DATEN_DEV:-<nicht gemountet>}  (Label-Soll: cimbeldaten)"
lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT "$DISK" 2>/dev/null | sed 's/^/    /'
if [ -n "$DATEN_DEV" ]; then
  sub "Belegung: $(df -h /mnt/daten 2>/dev/null | awk 'NR==2{print $2" gesamt, "$4" frei"}')"
fi
# Freier Platz HINTER der Partition? growpart --dry-run (root). NOCHANGE = gewachsen.
PART_NUM="$(lsblk -no PARTN "$DATEN_DEV" 2>/dev/null | tr -d '[:space:]' || true)"
if [ -n "$PART_NUM" ] && command -v growpart >/dev/null 2>&1; then
  GP="$(R growpart --dry-run "$DISK" "$PART_NUM" 2>&1 || true)"
  if echo "$GP" | grep -qi "NOCHANGE"; then
    ok "kein freier Platz hinter der Datenpartition -> bereits auf volle Groesse gewachsen"
  elif echo "$GP" | grep -qi "CHANGE"; then
    bad "growpart meldet noch freien Platz -> Partition NICHT gewachsen:"
    echo "$GP" | sed 's/^/        /'
  else
    inf "growpart-Ausgabe (bewerten): $GP"
  fi
fi
if [ -e /var/lib/cimbel/firstboot-grow-done ]; then
  ok "Grow-Marker vorhanden (Dienst hat einmal abgeschlossen)"
else
  inf "kein Grow-Marker (Dienst noch nicht erfolgreich durch -- bei frischem Boot normal)"
fi
sub "Grow-Dienst-Log (letzter Boot):"
R journalctl -b 0 -u cimbel-firstboot-grow.service --no-pager 2>/dev/null | sed 's/^/        /' | tail -15

# ============================================================================
sec "2. VIRTUALBOX-GUEST (keine Fehlermeldung auf echter Hardware?)"
if pgrep -u "${SUDO_USER:-$USER}" -x VBoxClient >/dev/null 2>&1 || pgrep -x VBoxClient >/dev/null 2>&1; then
  bad "VBoxClient laeuft -> auf echter Hardware unerwuenscht (Guard/detect-virt pruefen)"
else
  ok "kein VBoxClient-Prozess"
fi
for u in vboxadd.service vboxadd-service.service; do
  ACT="$(systemctl is-active "$u" 2>/dev/null || true)"
  if [ "$VIRT" = "none" ] || [ -z "$VIRT" ]; then
    if [ "$ACT" = "active" ]; then
      bad "$u ist active -> ConditionVirtualization=vm greift nicht"
    else
      ok "$u = $ACT (auf echter Hardware korrekt uebersprungen)"
    fi
  else
    inf "$u = $ACT (in VM erwartet active)"
  fi
done
sub "Guard-Datei: $(ls -l /usr/local/bin/vboxclient-vm-guard 2>/dev/null || echo FEHLT)"

# ============================================================================
sec "3. HINTERGRUNDBILD (CImbel, monitorunabhaengig?)"
BG_SOLL="/usr/share/images/desktop-base/cimbel-background.png"
ALT="$(readlink -f /etc/alternatives/desktop-background 2>/dev/null || true)"
if [ "$ALT" = "$BG_SOLL" ]; then
  ok "System-Default (update-alternatives) = CImbel-Bild"
else
  bad "System-Default zeigt auf '$ALT' statt CImbel-Bild"
fi
[ -f "$BG_SOLL" ] && ok "CImbel-Bild vorhanden ($BG_SOLL)" || bad "CImbel-Bild FEHLT ($BG_SOLL)"
# aktueller Monitorname + dessen last-image (nur mit laufender Sitzung sinnvoll)
if command -v xfconf-query >/dev/null 2>&1 && [ -n "${DISPLAY:-}" ]; then
  MON="$(xrandr --listmonitors 2>/dev/null | awk 'NR>1{print $NF}' | head -n1)"
  inf "aktiver Monitor (xrandr): ${MON:-<keiner>}"
  xfconf-query -c xfce4-desktop -l 2>/dev/null | grep 'last-image$' | while read -r p; do
    sub "$p = $(xfconf-query -c xfce4-desktop -p "$p" 2>/dev/null)"
  done
else
  inf "keine Desktop-Sitzung sichtbar (DISPLAY leer) -- xfconf-Monitorzweige nicht pruefbar"
fi

# ============================================================================
sec "4. FREMDE PARTITIONEN (werden Nicht-Stick-Platten angezeigt?)"
sub "Alle Block-Geraete:"
lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINT 2>/dev/null | sed 's/^/        /'
if pgrep -f 'gvfs-udisks2-volume-monitor' >/dev/null 2>&1; then
  ok "gvfs-udisks2-volume-monitor laeuft (Thunar-Geraeteerkennung aktiv)"
else
  bad "gvfs-udisks2-volume-monitor laeuft NICHT -> Thunar zeigt keine Geraete"
fi
if command -v udisksctl >/dev/null 2>&1; then
  sub "udisksctl status:"; udisksctl status 2>&1 | sed 's/^/        /'
fi
if command -v gio >/dev/null 2>&1 && [ -n "${DISPLAY:-}" ]; then
  sub "gio mount -l (gvfs-Sicht, gekuerzt):"; gio mount -l 2>/dev/null | grep -iE 'Volume|Drive|Mount' | sed 's/^/        /' | head -20
fi

# ============================================================================
sec "5. WLAN / FIRMWARE (jede Hardware?)"
if command -v nmcli >/dev/null 2>&1; then
  sub "nmcli radio:"; nmcli radio 2>&1 | sed 's/^/        /'
  sub "nmcli device status:"; nmcli device status 2>&1 | sed 's/^/        /'
  if nmcli -t -f DEVICE,TYPE device status 2>/dev/null | grep -q ':wifi$'; then
    ok "mindestens ein WLAN-Geraet von NetworkManager erkannt"
  else
    bad "kein WLAN-Geraet in NetworkManager -> Treiber/Firmware fehlt oder rfkill"
  fi
fi
sub "WLAN-Hardware (lspci/lsusb):"
{ lspci 2>/dev/null | grep -iE 'network|wireless'; lsusb 2>/dev/null | grep -iE 'wlan|wireless|802\.11'; } | sed 's/^/        /'
sub "rfkill:"; rfkill list 2>/dev/null | sed 's/^/        /'
sub "Firmware-Ladefehler im Kernel-Log (leer = gut):"
# iwl-debug-yoyo.bin ist eine OPTIONALE iwlwifi-Debug-Firmware, die regulaer
# fehlt und nichts bewirkt (die eigentliche *.ucode laedt trotzdem) -> kein
# echtes Problem, darum ausfiltern.
FWERR="$(R dmesg 2>/dev/null | grep -iE 'firmware.*fail|failed to load .*ucode|Direct firmware load.*failed' | grep -viE 'yoyo' | tail -15)"
if [ -n "$FWERR" ]; then
  bad "Firmware-Ladefehler vorhanden:"; echo "$FWERR" | sed 's/^/        /'
else
  ok "keine Firmware-Ladefehler im Kernel-Log (oder root noetig)"
fi

# ============================================================================
sec "6. INFRASTRUKTUR-ABGLEICH (stick-files == Zielorte?)"
INFRA="$REPO/stick-files/install-infrastruktur.sh"
if [ -x "$INFRA" ] || [ -f "$INFRA" ]; then
  bash "$INFRA" --pruefen 2>&1 | sed 's/^/    /'
else
  inf "install-infrastruktur.sh nicht gefunden ($INFRA)"
fi

# ============================================================================
sec "ZUSAMMENFASSUNG"
if [ "$PROBLEME" -eq 0 ]; then
  ok "Keine automatisch erkannten Probleme. INFO-Zeilen trotzdem durchsehen."
else
  bad "$PROBLEME Problem(e) oben markiert -- bitte die PROBLEM-Zeilen durchgehen."
fi
[ "$IS_ROOT" -eq 1 ] || printf '\n\033[1;33mHinweis: ohne root -- fuer Journal/dmesg/growpart mit  sudo bash %s  erneut starten.\033[0m\n' "$0"
exit 0
