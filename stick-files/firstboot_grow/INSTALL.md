# Erstboot-Vergrößerung einrichten (einmalig beim Image-Bau)

Diese Dateien sorgen dafür, dass sich die ext4-Datenpartition beim **ersten
Boot** automatisch auf die volle Stickgröße vergrößert.

> **Automatischer Weg (empfohlen):** Die Infrastruktur-Dateien dieses Ordners
> werden vom zentralen Skript `stick-files/install-infrastruktur.sh` an ihre
> Zielorte kopiert und der Dienst aktiviert — ein Aufruf nach `git pull` im
> Master (`sudo bash stick-files/install-infrastruktur.sh`). Der
> Systempflege-Updater ruft es nach jedem CImbel-Update automatisch im
> Prüf-Modus und installiert bei Abweichung per `pkexec`. Die folgenden
> Einzelschritte sind die **Referenz-/Notfall-Dokumentation**.

## Was wohin gehört

Die Dateinamen sind **Repo und Ziel identisch** — beim Kopieren wird nichts
umbenannt (das verhindert divergierende Namen).

| Datei (Repo, in `stick-files/firstboot_grow/`) | Ziel auf dem Stick | Warum dorthin |
|---|---|---|
| `cimbel-firstboot-grow.sh` | `/usr/local/sbin/cimbel-firstboot-grow.sh` | **ext4-Systempartition**, NICHT `/mnt/daten` (Infrastruktur gehört nicht auf die bewegliche Datenpartition). |
| `cimbel-firstboot-grow.service` | `/etc/systemd/system/cimbel-firstboot-grow.service` | systemd-Unit-Verzeichnis. |

Die Repo-Kopien sind die **Pflege-Quelle** (versioniert). Sie laufen nicht von
dort — der Image-Bau kopiert sie namensgleich an die Zielorte oben.

## Paket-Voraussetzung

`growpart` steckt im Paket **`cloud-guest-utils`**; `resize2fs` ist Teil von
**`e2fsprogs`** (Debian-Basissystem, i.d.R. schon vorhanden). `ntfs-3g` wird
weiterhin für die kleine NTFS-Partition gebraucht (fstab-Mount + udisks2-
Härtung), nicht mehr fürs Vergrößern. Sicherheitshalber:

```
sudo apt install cloud-guest-utils e2fsprogs ntfs-3g
```

(`resize2fs`/`e2fsprogs` ist i.d.R. schon da; `growpart`
meist noch nicht — unbedingt mit aufnehmen.)

**Volume-Label `cimbeldaten` erforderlich.** Das Skript vergrößert nur eine
Partition, deren ext4-Label `cimbeldaten` ist (dritter Sicherheits-Riegel
neben „letzte Partition des Bootmediums" + „ext4"). Label prüfen/setzen
(ext4 erlaubt das auch gemountet):

```
sudo /sbin/e2label /dev/sdXN              # anzeigen
sudo /sbin/e2label /dev/sdXN cimbeldaten  # setzen, falls nötig
```

(`e2label` liegt in `/sbin` und ist im PATH eines normalen Users oft nicht
sichtbar — darum mit vollem Pfad aufrufen. Es ist Teil von `e2fsprogs`.)

> ⚠️ **ZWEI NAMEN PRO PARTITION — nicht verwechseln (hat schon Verwirrung
> gekostet).** Eine GPT-Partition trägt **zwei** unabhängige „Namen":
> - **Dateisystem-Label** (`e2label`/`ntfslabel`, in `lsblk` Spalte `LABEL`,
>   udev `ID_FS_LABEL`). **Nur dieses liest der Grow** (`lsblk -no LABEL`).
> - **GPT-Partitionsname** (in **gparted die Spalte „Name"**, `lsblk`
>   `PARTLABEL`, udev `ID_PART_ENTRY_NAME`). Das Skript liest es **nicht**.
>
> Falle: In gparted unter „Name" gesetzte Bezeichnungen landen im
> **GPT-Partitionsnamen**, **nicht** im FS-Label. Dann zeigt gparted den Namen
> an, aber `e2label`/`lsblk LABEL` sind leer → der Grow bricht mit „Label ''"
> ab. Beide auf denselben Wert setzen oder gezielt das FS-Label prüfen:
> `lsblk -o NAME,FSTYPE,LABEL,PARTLABEL /dev/sdX`.

## Einrichtung (als root auf dem Master)

```
# Quellordner (im Repo)
SRC=/mnt/daten/cimbel-intern/git/ci-sound-balancing/stick-files/firstboot_grow

# 1. Skript auf die Systempartition kopieren (namensgleich) und ausführbar machen
sudo cp "$SRC/cimbel-firstboot-grow.sh" /usr/local/sbin/cimbel-firstboot-grow.sh
sudo chmod 755 /usr/local/sbin/cimbel-firstboot-grow.sh

# 2. systemd-Unit kopieren (namensgleich)
sudo cp "$SRC/cimbel-firstboot-grow.service" /etc/systemd/system/cimbel-firstboot-grow.service

# 3. Dienst aktivieren (läuft beim nächsten Boot)
sudo systemctl daemon-reload
sudo systemctl enable cimbel-firstboot-grow.service
```

## Marker vor dem Image-Bau — meist automatisch sauber

Der Grow setzt nach Erfolg den Marker `/var/lib/cimbel/firstboot-grow-done`
**und** self-disabled den Dienst. Damit das Image nicht mit gesetztem Marker
ausgeliefert wird (sonst vergrößert sich beim Nutzer nichts), prüft das Skript
als **allererstes** `systemd-detect-virt`: In der Master-VM (VirtualBox →
`oracle`) steigt es scharf **ohne** Marker aus. Solange der Master eine VM ist,
muss also **nichts** von Hand entfernt werden — der VM-Check hält das Image
automatisch sauber.

**Nur falls du den Dienst scharf auf echter Hardware getestet hast** (dann
`systemd-detect-virt` = `none` → Marker kann gesetzt/Dienst disabled sein),
vor dem Image-Bau zurücksetzen:

```
sudo rm -f /var/lib/cimbel/firstboot-grow-done
sudo systemctl enable cimbel-firstboot-grow.service   # self-disable rückgängig
```

Prüfen, dass der Dienst aktiviert und kein Marker da ist:

```
systemctl is-enabled cimbel-firstboot-grow.service    # -> enabled
test -e /var/lib/cimbel/firstboot-grow-done && echo "MARKER DA (entfernen!)" || echo "kein Marker, gut"
```

## Vorab testen (ohne etwas zu verändern)

Trockenlauf — zeigt Zielpartition und ob/wie vergrößert würde, ändert nichts:

```
sudo bash /usr/local/sbin/cimbel-firstboot-grow.sh --trockenlauf
```

## Verhalten beim Nutzer

- Läuft **einmal**, unsichtbar, vor dem Desktop-Login.
- Vergrößert nur, wenn hinter der Datenpartition freier Platz ist (sonst
  No-Op → auf einem exakt passenden 32-GB-Stick passiert nichts).
- Danach: Marker gesetzt **und** Dienst self-disabled → kein erneuter Lauf.
- Fehlschlag blockiert den Boot nicht (Stick bleibt nutzbar, nur evtl. mit
  weniger Platz).

## NTFS-Treiber: ntfs-3g statt ntfs3

Die kleine NTFS-Partition (`/mnt/ntfs_backup_messung`, nur Ergebnis-Kopien)
und alle vom Nutzer geöffneten internen Windows-Platten werden bewusst über
**`ntfs-3g`** (FUSE) statt den Kernel-Treiber `ntfs3` gemountet — `ntfs3`
(6.12) hat Datenkorruption verursacht. Die große Datenpartition ist ext4 und
nicht betroffen. Zwei Konfigurationsstellen, Einrichtung und Begründung in
**`MOUNT_HAERTUNG.md`**; die udisks2-Muster-Datei liegt als
`mount_options.conf` in diesem Ordner.
