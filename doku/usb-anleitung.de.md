# Anleitung für CImbel USB Stick

Ziel des USB Sticks ist es, eine eindeutige Meßumgebung herzustellen, mit CImbel auf einem Linux-System, das von USB bootet, und PicoASHA auf einem Raspberry Pico für die Bluetooth ASHA Verbindung.

Auf dem Stick ist außerdem eira installiert, das CI Trägern helfen kann, unterschiedlichste Geräte mit dem CI zu verbinden.
Insgesamt ist das System auf dem Stick darauf ausgelegt, auch als Betriebssystem für unterwegs genutzt werden zu können.
Man kann mit dem Stick im Gepäck auf allen Computern (außer Apple) booten und hat so seine Dateien und Programme immer dabei.


## Teil A: Hardware besorgen

### 1. USB Stick

- Empfohlen: "Raspberry Pi SC2140 USB-Stick Retail 128 GB" (schneller Boot, schnelle Programmstarts).
- Alternativ: Externe SSD Festplatte an USB 3 (genauso schnell, nur sperriger)
- Alternativ: USB 3 Stick, mindestens 32 GB, besser 64 GB (langsamer, billiger). Preise ab 10 Euro.
- Nicht empfohlen: USB 2 Stick (zu langsam)
- Preise bei 30-40 Euro für empfohlenen Raspberry USB Stick. Anbieter z.B.:
  - [Raspberry Pi USB-Stick 128 GB (Reichelt)](https://www.reichelt.de/de/de/shop/produkt/raspberry_pi_-_usb_3_0_128_gb-422298)
  - [Raspberry Pi USB-Stick 128 GB (Voelkner)](https://www.voelkner.de/products/13329792/Raspberry-Pi-SC2140-USB-Stick-Retail-128GB-Silber-SC2140-USB-A-USB-3.0.html)
  - [Raspberry Pi USB-Stick 128 GB (BerryBase)](https://www.berrybase.de/raspberry-pi-flash-drive-usb-3.0-stick-128gb)
- Preise ab 10 Euro für irgendeinen USB 3 Stick mit 64 GB, z.B.:
  - [USB 3 Stick 64 GB (Reichelt)](https://www.reichelt.de/de/de/shop/produkt/usb-stick_usb_3_2_gen_1x1_64_gb_speed_line-158165)
  - [PNY Elite Steel 64 GB (Voelkner)](https://www.voelkner.de/products/9298160/PNY-Elite-Steel-USB-Stick-64-GB-Silber-FD64GESTEEL31G-EF-USB-A-USB-3.1-Gen-1.html?offer=9ebed8d769fc1ae3e4c372cab42defab)
  - [SanDisk Cruzer Ultra 64 GB (BerryBase)](https://www.berrybase.de/sandisk-cruzer-ultra-usb-3.0-stick-64gb)
  - [Intenso Speed Line 64 GB (Amazon)](https://www.amazon.de/Intenso-Speed-Line-Speicherstick-schwarz/dp/B00YMZBPKI)

### 2. Raspberry Pico 2W

- Gebraucht wird ein "Raspberry Pico 2W". Wichtig ist die Angabe "2W", es gibt auch Picos ohne das. Nur "2" oder nur "W" reicht nicht.
- Geht auch: "Raspberry Pico 2W H". Das H bedeutet, daß zusätzlich Metallpins zum Anlöten angebracht sind, die wir nicht brauchen.
- Preise zwischen 7,50 und 15 Euro. Anbieter z. B.:
  - [Raspberry Pi Pico 2W (Reichelt)](https://www.reichelt.de/de/de/shop/produkt/raspberry_pi_pico_2_w_rp235x_cortex-m33_wifi_microusb-390453)
  - [Raspberry Pi Pico 2W (Voelkner)](https://www.voelkner.de/products/11574188/Raspberry-Pi-Pico-2W-Mikrocontroller-PICO-2W.html)
  - [Raspberry Pi Pico 2W (Amazon)](https://www.amazon.de/Raspberry-Pi%C2%AE-Pico-Mikrocontroller-PICO/dp/B0DNZKYGWP)
  - [Raspberry Pi Pico 2W (BerryBase)](https://www.berrybase.de/raspberry-pi-pico-2w-rp2350-wlan-bluetooth-mikrocontroller-board)

### 3. USB-Kabel

- USB A zu Micro-USB Datenkabel. Wichtig, es muß ein Datenkabel sein, nicht nur Ladekabel.
- Preise ab ca. 2 Euro. Anbieter z.B.:
  - [Micro-USB Datenkabel 100cm (Reichelt)](https://www.reichelt.de/de/de/shop/produkt/raspberry_pi_-_kabel_micro-usb_m_auf_usb_typ_a_m_100cm_ro-316285)
  - [BIGtec Micro-B USB Datenkabel (Amazon)](https://www.amazon.de/BIGtec-Mico-B-USB-Datenkabel-Smartphone-kompatibel/dp/B0FCWJB5DV)
  - [Offizielles Raspberry Pi Micro-USB-Kabel rot (Voelkner)](https://www.voelkner.de/products/11774170/offizielles-Raspberry-Pi-Micro-USB-Kabel-rot-1-0m.html)
  - [Offizielles Raspberry Pi Micro-USB-Kabel rot (BerryBase)](https://www.berrybase.de/offizielles-raspberry-pi-micro-usb-kabel-rot-1-0m)

### 4. Optional: Schutzhülle für Pico

- Passen nur für "2W", aber nicht "2W H".
- Mögliche Schutzhüllen:
  - [Schutzhülle für Pico 2W (Amazon)](https://www.amazon.de/dp/B0F6YJ5LPN)
  - [Adafruit Snap-Gehäuse für Raspberry Pico (Amazon)](https://www.amazon.de/Adafruit-Snap-Geh%C3%A4use-Raspberry-6252/dp/B0F7BZMJVB)


## Teil B: USB Stick flashen (Betriebssystem aufspielen)

1. Programm balena-etcher installieren: [https://etcher.balena.io/](https://etcher.balena.io/)

2. Auf USB Stick flashen:
   - Neuen USB Stick an einen USB 3 Port einstecken (oft innen blau). (Andere USB Sticks ggf. raus)
   - balena-etcher starten.
   - "Flash from URL" wählen.
   - Adresse https://ci-sound-balancing.org/usb-stick/cimbel-usb.img eintragen.
   - "Select target" anklicken und USB Stick auswählen. (Der Raspberry-USB-Stick wird hier angezeigt mit "General SU_BEMO...R".)
   - "Flash" anklicken. (Es werden 3 Gigabyte heruntergeladen, das dauert einige Zeit.)

(Alternativ: Erst selbst herunterladen, dann "Flash from file" auswählen.)


## Teil C: Von USB booten

1. Von USB booten:
   - Beim Hochfahren des Rechners: Ins Bootmenü wechseln. Geht meist mit F12 oder F10 oder ESC. (Nicht verwechseln mit den umfangreicheren BIOS Einstellungen.)
   - USB Stick auswählen
   - Nach dem Booten sollte der Linux Desktop von CImbel zu sehen sein.

2. Mögliche Probleme beim Booten von USB:
   - Auf Apple geht es vielleicht gar nicht.

   - Auf MS-Windows: Falls "fastboot" aktiviert ist, kommt man beim Hochfahren nicht ins Bootmenü.
     Lösungen:
     - a) nur einmalig: Windows hochfahren, dann "Neustarten" statt "Herunterfahren" wählen. Dann sollte beim Neustart das Bootmenü erreichbar sein.
     - b) dauerhaft: Windows fastboot abschalten: (KI generierte Anleitung)
       - b1. Drücken Sie Win + R, geben Sie "control" ein und öffnen Sie die Systemsteuerung.
       - b2. Ändern Sie die Ansicht in der oberen rechten Ecke auf „Große Symbole" oder „Kleine Symbole" und klicken Sie auf Energieoptionen.
       - b3. Klicken Sie im linken Menü auf Auswählen, "was beim Drücken von Netzschaltern geschehen soll".
       - b4. Klicken Sie oben auf "Einige Einstellungen sind momentan nicht verfügbar (erfordert Administratorrechte)".
       - b5. Deaktivieren Sie im Abschnitt „Einstellungen für das Herunterfahren" das Kontrollkästchen "Schnellstart aktivieren (empfohlen)".
       - b6. Klicken Sie auf Änderungen speichern und starten Sie den Computer neu, damit die Änderungen wirksam werden.

   - Auf MS Windows, Secure Boot: Eventuell wird das Booten von USB wegen "Secure Boot" verweigert.
     Normalerweise sollte der CImbel USB Stick auch mit aktiven Secure Boot laufen. Falls es doch Probleme gibt:
     Secure Boot abschalten: (KI generierte Anleitung):
     - s1. BIOS/UEFI öffnen: Computer neu starten und beim Start wiederholt die BIOS-Taste drücken (meist F1, F2, Entf, F12 oder Esc).
     - s2. Im BIOS (ggf. erst in den erweiterten Modus wechseln) nach Security, Boot oder Authentication suchen.
     - s3. Secure Boot deaktivieren: Die Option Secure Boot (oder Secure Boot Control) von Enabled auf Disabled stellen.
       Bei manchen PCs: OS Type von Windows UEFI mode auf Other OS ändern.
     - s4. Mit F10 speichern und beenden, Änderung bestätigen.


## Teil D: PicoASHA einrichten

1. PicoASHA auf Raspberry Pico flashen:
   - Micro-USB-Kabel in Pico einstecken.
   - Im vom USB Stick laufenden System: Pico in USB einstecken.
   - Auf dem Desktop "Systempflege" starten.
   - In Zeile "PicoASHA" Button "Neu flashen" auswählen. Die weiteren einfachen Schritte werden dort erklärt.

2. PicoASHA mit CI verbinden:
   - Der Pico hat eine LED. Blinkt sie, ist nicht verbunden. Leuchtet sie durchgehend, steht die Verbindung.
   - PicoASHA hat eine Funktion zum automatischen verbinden. Pico in USB einstecken, CI in Pairing Modus versetzen.
   - Bei 2 CI beide CI in Pairing Modus versetzen. PicoASHA erkennt selbst die richtigen Seiten.
   - Wenn es Probleme gibt, PicoASHA Gui auf CImbel Desktop starten und dort manuell mit "Pair" verbinden.


## Teil E: Sonstiges

1. CImbel starten
   - CImbel Desktop Icon starten. CImbel erscheint im Firefox Browser.

2. eira ausprobieren
   - In den Lesezeichen von Firefox wird auch eira angezeigt.
   - Über das Icon von eira kann man zwischen "Adapters" und "Routing" hin- und herschalten.
   - Einfach mal ausprobieren. Man kann viele Eingabegeräte und Ausgabegeräte kombinieren.
   - Siehe auch [eira-Forum-Beitrag](https://dcig-forum.de/forum/index.php?thread/7041-eira-stereo-streamen-mit-ci-h%C3%B6rger%C3%A4t-und-kopfh%C3%B6rer/)

3. Paßwort ändern
   - "Systempflege" vom Desktop starten und "Paßwort ändern" auswählen. Das voreingestellte Paßwort ist "cimbel".

4. Internetverbindung herstellen (Optional, geht auch ohne)
   - Ganz oben links das zweite kleine Icon anklicken. WLAN Netzwerk auswählen und WLAN Paßwort eingeben.
   - Alternativ mit Netzwerkkabel verbinden.

5. Audios herunterladen (Optional)
   - Um im CImbel Player auch ohne Internet Audios anhören zu können, "Audios verwalten" auswählen. Es werden etliche Audiopakete mit Beschreibung zum Download angeboten.

6. Updates (braucht Internet)
   - Jetzt und später immer mal wieder die Updates in "Systempflege" ausführen.
