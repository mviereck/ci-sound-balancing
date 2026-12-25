#!/usr/bin/env bash
#
# install-infrastruktur.sh
# ------------------------
# EIN Befehl, der ALLE Stick-Infrastruktur aus dem Repo an ihre Systemorte
# bringt -- die frueher ueber mehrere INSTALL.md verstreuten, von Hand
# auszufuehrenden "cp"-Schritte an einer Stelle, idempotent und pruefbar.
#
# WARUM ES DAS GIBT:
# Die laufenden Kopien (/usr/local/sbin, /usr/local/bin, /etc/systemd, ...)
# sind NICHT automatisch mit der Repo-Pflege-Quelle (stick-files/) verbunden.
# Ein Fix im Repo wirkte frueher nur, wenn jemand daran dachte, ihn von Hand
# an den Zielort zu kopieren -- sonst kam das Image mit der alten Datei. Dieses
# Skript schliesst diese Luecke: nach jedem "git pull" EIN Aufruf, und alle
# Zielorte sind auf dem Repo-Stand.
#
# ZWEI MODI:
#   --pruefen   (OHNE root): vergleicht jede Quelle mit ihrem Ziel (sha256)
#               und prueft die Nicht-Datei-Zustaende (Dienst enabled,
#               update-alternatives gesetzt). Gibt die Abweichungen aus.
#               Exit 0 = alles auf Repo-Stand, Exit 1 = etwas weicht ab/fehlt.
#               Der Systempflege-Updater ruft diesen Modus nach jedem
#               CImbel-Update und startet bei Exit 1 den scharfen Lauf per
#               pkexec (Passwortabfrage nur, wenn wirklich etwas zu tun ist).
#   (ohne Arg)  SCHARF (braucht root): kopiert/installiert alles und zieht die
#               Dienst-/Alternatives-Zustaende nach.
#
# Aufruf:
#   bash stick-files/install-infrastruktur.sh --pruefen     # nur melden
#   sudo bash stick-files/install-infrastruktur.sh          # installieren
set -uo pipefail

# Repo-Wurzel aus dem Skript-Ort ableiten (stick-files/ -> Repo-Root).
SF="$(cd "$(dirname "$0")" && pwd)"
REPO="$(cd "$SF/.." && pwd)"

MODE_PRUEFEN=0
[ "${1:-}" = "--pruefen" ] && MODE_PRUEFEN=1

# ----- Ausgabe-Helfer -------------------------------------------------------
ABWEICHUNGEN=0
log()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
ok()   { printf '\033[1;32m  OK  %s\033[0m\n' "$*"; }
chg()  { printf '\033[1;33m  !!  %s\033[0m\n' "$*"; ABWEICHUNGEN=$((ABWEICHUNGEN+1)); }
die()  { printf '\033[1;31mFEHLER: %s\033[0m\n' "$*" >&2; exit 1; }

# ----- Datei-Zuordnung (systemweit, root-eigen) -----------------------------
# Format je Zeile: QUELLE|ZIEL|RECHTE
DATEIEN=(
  "$SF/firstboot_grow/cimbel-firstboot-grow.sh|/usr/local/sbin/cimbel-firstboot-grow.sh|755"
  "$SF/firstboot_grow/cimbel-firstboot-grow.service|/etc/systemd/system/cimbel-firstboot-grow.service|644"
  "$SF/firstboot_grow/mount_options.conf|/etc/udisks2/mount_options.conf|644"
  "$SF/vboxclient-vm-only/vboxclient-vm-guard|/usr/local/bin/vboxclient-vm-guard|755"
  "$SF/vboxclient-vm-only/vboxadd-vmonly.conf|/etc/systemd/system/vboxadd.service.d/override.conf|644"
  "$SF/vboxclient-vm-only/vboxadd-vmonly.conf|/etc/systemd/system/vboxadd-service.service.d/override.conf|644"
  "$SF/Caddyfile|/etc/caddy/Caddyfile|644"
  "$REPO/assets/images/CImbel_USB_bg4.png|/usr/share/images/desktop-base/cimbel-background.png|644"
)

# home-/skel-gebundene Datei (user-eigen): QUELLE|REL_IM_HOME
HG_QUELLE="$SF/vboxclient-vm-only/vboxclient.desktop"
HG_REL=".config/autostart/vboxclient.desktop"
SKEL="/usr/local/share/cimbel-skel"
HOME_CIMBEL="/home/cimbel"
USER_CIMBEL="cimbel"

# Hintergrund-Alternative (Nicht-Datei-Zustand)
BG_ZIEL="/usr/share/images/desktop-base/cimbel-background.png"
GROW_UNIT="cimbel-firstboot-grow.service"
# Nach erfolgreichem Grow setzt der Dienst diesen Marker UND disabled sich
# selbst -- "nicht enabled" ist dann der gewollte Endzustand (s. Block 3).
GROW_MARKER="/var/lib/cimbel/firstboot-grow-done"

# ----- Vergleichs-/Kopier-Helfer --------------------------------------------
hash_of() { [ -f "$1" ] && sha256sum "$1" 2>/dev/null | cut -d' ' -f1 || echo "FEHLT"; }

# Prueft/installiert eine systemweite Datei.
datei_sync() {
  local src="$1" dst="$2" mode="$3"
  [ -f "$src" ] || die "Quelle fehlt im Repo: $src"
  if [ "$(hash_of "$src")" = "$(hash_of "$dst")" ]; then
    ok "aktuell: $dst"
    return 0
  fi
  if [ "$MODE_PRUEFEN" -eq 1 ]; then
    chg "weicht ab/fehlt: $dst"
    return 0
  fi
  install -D -m "$mode" "$src" "$dst"
  ok "installiert: $dst"
}

main_pruefen_oder_scharf() {
  log "Stick-Infrastruktur $( [ "$MODE_PRUEFEN" -eq 1 ] && echo 'PRUEFEN' || echo 'INSTALLIEREN' )"

  # 1) systemweite Dateien
  local zeile src dst mode
  for zeile in "${DATEIEN[@]}"; do
    IFS='|' read -r src dst mode <<<"$zeile"
    datei_sync "$src" "$dst" "$mode"
  done

  # 2) home-/skel-Datei (skel + laufendes home)
  local skel_dst="$SKEL/$HG_REL" home_dst="$HOME_CIMBEL/$HG_REL"
  if [ "$(hash_of "$HG_QUELLE")" = "$(hash_of "$skel_dst")" ]; then
    ok "aktuell: $skel_dst"
  elif [ "$MODE_PRUEFEN" -eq 1 ]; then
    chg "weicht ab/fehlt: $skel_dst"
  else
    install -D -m 644 "$HG_QUELLE" "$skel_dst"
    ok "installiert: $skel_dst"
  fi
  if [ "$(hash_of "$HG_QUELLE")" = "$(hash_of "$home_dst")" ]; then
    ok "aktuell: $home_dst"
  elif [ "$MODE_PRUEFEN" -eq 1 ]; then
    chg "weicht ab/fehlt: $home_dst"
  else
    install -D -m 644 -o "$USER_CIMBEL" -g "$USER_CIMBEL" "$HG_QUELLE" "$home_dst"
    ok "installiert: $home_dst"
  fi

  # 3) Grow-Dienst enabled? Nur relevant, SOLANGE der Grow noch nicht lief.
  # Nach erfolgreichem Grow setzt der Dienst den Marker und disabled sich selbst
  # -- dann ist "nicht enabled" korrekt und darf KEINE Abweichung sein (sonst
  # meldet --pruefen bei jedem Update eine Schein-Abweichung -> pkexec-Prompt).
  if [ -e "$GROW_MARKER" ]; then
    ok "Grow bereits erledigt (Marker) -- Dienst-Disable korrekt"
  elif [ -L "/etc/systemd/system/multi-user.target.wants/$GROW_UNIT" ]; then
    ok "Dienst enabled: $GROW_UNIT"
  elif [ "$MODE_PRUEFEN" -eq 1 ]; then
    chg "Dienst NICHT enabled: $GROW_UNIT"
  else
    systemctl enable "$GROW_UNIT" && ok "enabled: $GROW_UNIT"
  fi

  # 4) Hintergrund-Alternative aktiv auf CImbel-Bild?
  if [ "$(readlink -f /etc/alternatives/desktop-background 2>/dev/null)" = "$BG_ZIEL" ]; then
    ok "Hintergrund-Default = CImbel-Bild"
  elif [ "$MODE_PRUEFEN" -eq 1 ]; then
    chg "Hintergrund-Default zeigt NICHT auf CImbel-Bild"
  else
    update-alternatives --set desktop-background "$BG_ZIEL" \
      && ok "Hintergrund-Default auf CImbel-Bild gesetzt"
  fi
}

# ----- scharfer Lauf: root-Pflicht + Nachzieh-Schritte ----------------------
if [ "$MODE_PRUEFEN" -eq 0 ]; then
  [ "$(id -u)" -eq 0 ] || die "Scharfer Lauf braucht root:  sudo $0   (oder per pkexec)"
fi

main_pruefen_oder_scharf

if [ "$MODE_PRUEFEN" -eq 0 ]; then
  log "systemd + Dienste nachziehen"
  systemctl daemon-reload || true
  # vboxadd-Drop-ins wirken erst nach daemon-reload; Caddy neu laden, falls aktiv.
  systemctl reload caddy.service 2>/dev/null || true
  ok "daemon-reload erledigt"
fi

# ----- Abschluss ------------------------------------------------------------
if [ "$MODE_PRUEFEN" -eq 1 ]; then
  if [ "$ABWEICHUNGEN" -eq 0 ]; then
    echo; ok "Alles auf Repo-Stand -- nichts zu tun."
    exit 0
  else
    echo; chg "$ABWEICHUNGEN Abweichung(en) -- scharfer Lauf noetig (sudo/pkexec)."
    exit 1
  fi
fi
echo; ok "Infrastruktur installiert."
exit 0
