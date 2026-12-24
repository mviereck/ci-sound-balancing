# Offline-Stick: Auslieferungs-Image bauen — Ablaufliste

Wiederkehrender Weg vom laufenden VM-Master zum kleinen Download-Image. Zwei
Umgebungen, nicht verwechseln:

- **VM-Master** (`CImbelUSB`, in VirtualBox): hier wird aufgeräumt und geprüft.
- **Dev-Rechner** (`p50`): hier wird das Image aus dem VDI gebaut.

Verifizierter Master-Stand: `/dev/sda4` ext4 Label `cimbeldaten` (Datenpartition,
`/mnt/daten`), `/dev/sda3` NTFS Label `ntfs_backup_messung` (klein, nur
Ergebnis-Kopien, `/mnt/ntfs_backup_messung`), Grow-Dienst `enabled` ohne Marker,
skel-Quelle `/usr/local/share/cimbel-skel`, EFI-Fallback `BOOTX64.EFI` vorhanden.

---

## Schritt 1 — image-vorbereiten.sh (zwei Phasen, Skript erkennt die Umgebung)

Das Skript läuft zweimal, in zwei Umgebungen — es erkennt selbst, wo es ist:

```bash
cd /mnt/daten/cimbel-intern/git/ci-sound-balancing/stick-files/image-vorbereiten
bash image-vorbereiten.sh --trockenlauf   # erst ansehen
bash image-vorbereiten.sh                 # dann scharf
```

**Phase 1 — im Desktop (XFCE läuft):** Das Skript löscht nichts, sondern zeigt
eine Checkliste mit dem, was nur mit laufendem Desktop geht:
- **Systempflege-Updates** alle ausführen (CImbel, eira, Pico-ASHA, Audios,
  System) — das Aufräum-Skript installiert/aktualisiert nichts, Updates müssen
  vorher manuell gezogen sein.
- **Thunar „Verborgene Dateien anzeigen" ausschalten** (Strg+H).

Danach abmelden → **Strg+Alt+F2** (Text-Konsole) → als `cimbel` einloggen →
Skript erneut starten. (Grund für die Konsole: Phase 2 leert `~/.cache` und
erzeugt den skel; eine laufende XFCE-Sitzung hielte Cache-Dateien offen und
würde sie in den skel kopieren.)

**Phase 2 — auf der Text-Konsole (keine Sitzung):**

- **A) Aufräumen:** journal → 1 MB · `apt clean` · `autoremove` (nur wenn
  wirklich Pakete anstehen — zeigt dann die echte Liste und fragt; bei 0 wird
  kommentarlos übersprungen) · `~/.cache` ganz · Firefox-Profil
  `security_state`+`storage` (Profil bleibt) · `__pycache__` ·
  `~/.bash_history` · beide Papierkörbe (home ext4 + Datenpartition ext4) ·
  `~/.local/share/eira` (BT-Keys/CI-MAC) · mosaic-Cache.
- **B) Prüfen:** Grow-Dienst+Marker · ext4-Label `cimbeldaten` · EFI-Fallback ·
  Opus = **nur** das Minimum `testsaetze-hagermann` (jede weitere Audio-Kategorie
  wird als Ballast gemeldet) · Passwort-Hinweis `cimbel` · kein Firefox.
  **Offene Warnung stoppt vor Schritt C.**
- **C) skel neu erzeugen** (Abfrage j/n; bei j ruft das Skript
  `reset_core.py skel-erzeugen` selbst auf — kein Terminalwechsel) —
  **zwingend nach A**, sonst wandern die gelöschten Daten über den alten skel
  doch ins Image. Läuft bei **jedem** Image-Bau erneut, weil A das home jedesmal
  verändert.
- **Z) SSH kappen** (allerletzter Schritt) — Snapshot-Tor, dann Host-Keys löschen
  + `openssh-server` purgen. **Vorher VM-Snapshot!** Danach kein SSH mehr.

## Schritt 2 — VM herunterfahren

Muss aus sein, sonst inkonsistentes Dateisystem im Image
(`stick-image-bauen.sh` bricht sonst ab).

## Schritt 3 — Image bauen (Dev-Rechner)

```bash
sudo /home/lauscher/git/ci-sound-balancing/.scripts/wartung/stick-image-bauen.sh
```

VDI → RAW (Original nur gelesen), **freien Platz nullen** (zerofree ext4 p2+p4,
Nullfile FAT p1); die kleine NTFS p3 wird komplett verworfen und frisch, leer
angelegt (`mkntfs` + Serial auf fstab-Wert); `pigz -9`. Ergebnis:
`CImbel-Stick-NTFS_<datum>.img.gz` in
`/mnt/xbox/lauscher/cimbel-stick-image`. Das Nullen drückt nur *freien* Platz
auf nichts — die Verkleinerung kommt aus dem Aufräumen in Schritt 1.

## Schritt 4 — Auf einen Stick schreiben

```bash
zcat CImbel-Stick-NTFS_<datum>.img.gz | sudo dd of=/dev/sdX bs=4M status=progress conv=fsync
```

`/dev/sdX` **sorgfältig** prüfen. Beim ersten Boot auf echter Hardware wächst die
Datenpartition automatisch auf volle Stickgröße (Erstboot-Grow).

---

## Einmalige Master-Einrichtung (bereits erledigt, NICHT im Skript)

Diese Punkte sind Konfiguration (kein Aufräumen) und wurden einmalig direkt am
Master gesetzt. Sie liegen im home bzw. in `/etc` und wandern über skel/Image
mit. Hier dokumentiert, damit sie bei einem Master-Neuaufbau nicht vergessen
werden:

- **XDG-Benutzerordner** (`~/.config/user-dirs.dirs`): Download/Dokumente/Musik/
  Bilder/Videos zeigen auf `$HOME/<Ordner>` (Symlinks → ext4-Datenpartition,
  `/mnt/daten/Nutzerdaten`). Desktop = `$HOME/Schreibtisch`.
- **Templates + PublicShare entfernt** — aus `~/.config/user-dirs.dirs` **und**
  aus `/etc/xdg/user-dirs.defaults` (sonst legt `xdg-user-dirs-update` sie beim
  Login neu an). Login-fest verifiziert.
- **mosaic Download-Ziel:** `mosaic config --download-dir ~/Dokumente/mosaic-papers`
  → `~/.config/mosaic/config.toml` (folgt dem Symlink auf die ext4-Datenpartition).

## Was bewusst im Image bleibt

- **Audios:** Minimum `opus/testsaetze-hagermann` (~69 MB).
- **audio.bundle** (~254 MB) — bleibt.
- **Firefox-Profil** (Lesezeichen, Konfiguration) — bleibt; nur Cache
  (`~/.cache/mozilla`) und `security_state`/`storage` werden entfernt.

## Notizen

- **clipman-Zwischenablage:** liegt in `~/.cache/xfce4/clipman` und ist damit
  über das Leeren von `~/.cache` (Schritt A) abgedeckt — kein eigener Schritt.
  Falls der clipman-Pfad künftig außerhalb `.cache` wandert, hier nachziehen.
- **/tmp** wird NICHT aufgeräumt: tmpfs (RAM), beim Herunterfahren ohnehin leer,
  landet nie im Image; enthält lebende Sockets laufender Dienste.

## Hintergrund

- Erstboot-Grow: `stick-files/firstboot_grow/INSTALL.md`.
- Gesamtkonzept: `.docs/konzepte/Konzept_Offline_Stick.md`, „Herstellung /
  Skalierung" und „Offene Punkte" Nr. 9.
- EFI-Fallback neu erzeugen, falls er fehlt: `grub-install --removable`.
