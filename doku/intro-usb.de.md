[cimbel:owntab]
# Anleitung für CImbel USB Stick Einrichtung
Ziel des USB Sticks ist es, eine eindeutige Meßumgebung für CImbel bereitzustellen.

#### Kernbestandteile
- USB Stick mit Linux System (Debian). Von dem wird gebootet statt von Festplatte. Geht auch auf Windows PC, aber eher nicht auf Apple.
- Bluetooth Sender (Raspberry Pico 2W oder Edimax BT-8530).

#### Bonus
- Der Stick kann auch universell als Betriebssystem für unterwegs genutzt werden, um z. B. auf Computern von Freunden mit eigenem Betriebssystem arbeiten zu können.
- Man kann [eira](https://dcig-forum.de/forum/index.php?thread/7041-eira-stereo-streamen-mit-ci-h%C3%B6rger%C3%A4t-und-kopfh%C3%B6rer/) testen, das sonst primär für den Raspberry Pi entwickelt ist. eira bietet viele Möglichkeiten, Audiogeräte mit CI zu verbinden.

#### Entwicklungsstand
- Es wird noch viel am USB-Stick-Image gearbeitet. Wer schon einmal testen möchte, kann schon jetzt ausprobieren. Grundsätzlich ist das System funktionsfähig. 
- Es könnte später sinnvoll oder nötig sein, das USB-Stick-Image erneut auf den USB Stick aufzuspielen.

[[toc]]

## Teil A: Hardware besorgen

### 1. USB Stick
Empfohlen: "Raspberry Pi SC2140 USB-Stick Retail 128 GB" (schneller Boot, schnelle Programmstarts).
- Alternativ: Externe SSD Festplatte an USB 3 (genauso schnell, nur sperriger)
- Alternativ: USB 3 Stick, mindestens 32 GB, besser 64 GB (langsamer, billiger).
- Alternativ: Irgendeine externe USB 3 Festplatte. (langsamer, sperriger)
- Nicht empfohlen: USB 2 Stick (zu langsam)
- Preise bei 30-40 Euro für empfohlenen Raspberry USB Stick. Anbieter z.B. [Reichelt](https://www.reichelt.de/de/de/shop/produkt/raspberry_pi_-_usb_3_0_128_gb-422298), [Voelkner](https://www.voelkner.de/products/13329792/Raspberry-Pi-SC2140-USB-Stick-Retail-128GB-Silber-SC2140-USB-A-USB-3.0.html), [BerryBase](https://www.berrybase.de/raspberry-pi-flash-drive-usb-3.0-stick-128gb)
- Preise ab 10 Euro für irgendeinen USB 3 Stick mit 64 GB, Anbieter z.B. [Reichelt](https://www.reichelt.de/de/de/shop/produkt/usb-stick_usb_3_2_gen_1x1_64_gb_speed_line-158165), [Voelkner](https://www.voelkner.de/products/9298160/PNY-Elite-Steel-USB-Stick-64-GB-Silber-FD64GESTEEL31G-EF-USB-A-USB-3.1-Gen-1.html?offer=9ebed8d769fc1ae3e4c372cab42defab), [BerryBase](https://www.berrybase.de/sandisk-cruzer-ultra-usb-3.0-stick-64gb), [Amazon](https://www.amazon.de/Intenso-Speed-Line-Speicherstick-schwarz/dp/B00YMZBPKI)

### 2. Bluetooth Überträger
Es gibt 2 Bluetooth Geräte, die sich für Übertragung eignen.
Kurz gesagt, für MED-EL und Cochlear empfehle ich den Pico, für AB den Edimax. Bei 2 CI von AB am Besten gleich 2 Edimax holen.

Detailwissen:
- Raspberry Pico mit PicoASHA: Kann sich mit einem oder 2 CI verbinden. Geeignet für MED-EL und Cochlear.
- Edimax BT-8530: Kann sich derzeit (über eira) mit nur 1 CI verbinden. Geeignet für Advanced Bionics, MED-EL und Cochlear.
- Für CI Träger mit 2 Advanced Bionics CI: Um auch den Frequenzabgleich mit CImbel messen zu können, für den beide Seiten gebraucht werden, werden 2 Edimax gebraucht.
- Der Unterschied: Pico überträgt nur mit Bluetooth ASHA, Edimax wahlweise mit ASHA oder Bluetooth A2DP. Cochlear und MED-EL können nur ASHA, AB kann nur A2DP.
- Von anderen Bluetooth Überträgern wie z. B. Audiolink rate ich vorsichtshalber ab, weil nicht sicher ist, ob sie die Töne unverändert übertragen. Die kontrollierte Übertragung ist nur mit dem CImbel USB Stick und den hier genannten Bluetooth Überträgern gesichert.
- Eine Alternative unter Vorbehalt ist ein Studiokopfhörer mit linearem Frequenzgang, siehe Punkt 5.

#### 2a. Raspberry Pico 2W (MED-EL, Cochlear)
- Wichtig ist die Angabe "2W", es gibt auch Picos ohne das. Nur "2" oder nur "W" reicht nicht.
- Geht auch: "Raspberry Pico 2W H". Das H bedeutet, daß zusätzlich Metallpins zum Anlöten angebracht sind, die wir nicht brauchen.
- Nach der Ersteinrichtung kann der Pico auch unter Windows zum Musik hören genutzt werden.
- Preise zwischen 7,50 und 15 Euro. Anbieter z. B. [Reichelt](https://www.reichelt.de/de/de/shop/produkt/raspberry_pi_pico_2_w_rp235x_cortex-m33_wifi_microusb-390453), [Voelkner](https://www.voelkner.de/products/11574188/Raspberry-Pi-Pico-2W-Mikrocontroller-PICO-2W.html), [Amazon](https://www.amazon.de/Raspberry-Pi%C2%AE-Pico-Mikrocontroller-PICO/dp/B0DNZKYGWP), [BerryBase](https://www.berrybase.de/raspberry-pi-pico-2w-rp2350-wlan-bluetooth-mikrocontroller-board)

#### 2b. Edimax BT-8530 (Advanced Bionics)
- Der Edimax kann dank eira mit Advanced Bionics, aber auch mit MED-EL und Cochlear verbunden werden, aber dann nur auf dem USB Stick oder mit dem eira-Pi. Geht vermutlich nicht ohne weiteres direkt auf Windows.
- Preise bei 15 Euro. Anbieter z. B. [Reichelt](https://www.reichelt.de/de/de/shop/produkt/bluetooth_5_4_nano_usb_adapter-423190), [Voelkner](https://www.voelkner.de/products/12896319/Edimax-BT-8530-Kabellos-USB-Bluetooth-3-Mbit-s-Schwarz.html?offer=97892b83f68d0b5a9e83f2c96f2dc822), [Amazon](https://www.amazon.de/Edimax-BT-8530-Bluetooth-Nano-Adapter/dp/B0FZY1FFLL)

### 3. USB-Kabel

#### 3a. USB-Kabel für Pico
USB A zu Micro-USB Datenkabel. Wichtig, es muß ein Datenkabel sein, nicht nur Ladekabel.
- Preise ab ca. 2 Euro. Anbieter z.B.: 
  - Offizielles Raspberry Pi Micro-USB-Kabel: [BerryBase](https://www.berrybase.de/offizielles-raspberry-pi-micro-usb-kabel-rot-1-0m)
  - Irgendein Micro-USB-Kabel: [Reichelt](https://www.reichelt.de/de/de/shop/produkt/raspberry_pi_-_kabel_micro-usb_m_auf_usb_typ_a_m_100cm_ro-316285), [Amazon](https://www.amazon.de/BIGtec-Mico-B-USB-Datenkabel-Smartphone-kompatibel/dp/B0FCWJB5DV)

#### 3b. USB-Kabel für Edimax
Der Edimax kann direkt in einen USB Port gesteckt werden, ein USB Kabel wird nicht zwingend gebraucht. Es kann aber vorteilhaft sein, ein USB-A-Verlängerungskabel zu haben, falls es Empfangsstörungen gibt; dann kann man den Stick anders positionieren und dadurch die Empfangsqualität beeinflussen.
- Ein USB 2 Kabel reicht, USB 3 geht auch.
- Preise ab 1 Euro, Anbieter z. B. [Reichelt](https://www.reichelt.de/de/de/shop/produkt/usb_2_0_hi-speed_verlaengerungskabel_0_6_m_weiss-249993), [Amazon](https://www.amazon.de/AmazonBasics-7GV4-Stecker-Buchse-Verl%C3%A4ngerungskabel/dp/B00NH11R3I/), [BerryBase](https://www.berrybase.de/usb-2.0-hi-speed-verlaengerungskabel-a-stecker-a-buchse-weiss/laenge-0-60-m)
  
### 4. Optional: Schutzhülle für Pico
- Acrylgehäuse: [BerryBase](https://www.berrybase.de/acryl-gehaeuse-fuer-raspberry-pi-pico), [Amazon](https://www.amazon.de/Doppelseitiger-Tastenkappe-Stiftleisten-Anschl%C3%BCsse-Zug%C3%A4nglich/dp/B09D9GF42K)
- Passen nur für "2W", aber nicht "2W H":
  - [Schutzhülle passend für Pico 2W (Amazon)](https://www.amazon.de/dp/B0F6YJ5LPN)
  - [Adafruit Snap-Gehäuse für Raspberry Pico (Amazon)](https://www.amazon.de/Adafruit-Snap-Geh%C3%A4use-Raspberry-6252/dp/B0F7BZMJVB)

### 5. Optional oder später: Studiokopfhörer mit linearem Frequenzgang
Generell halte ich den Bluetooth Weg für die zuverlässigste Messung, unter dem nicht gesicherten Vorbehalt, daß die CI Prozessoren über Bluetooth empfangene Signale genauso verarbeiten wie solche über Mikrofon.

Zu Unterscheiden sind Lautstärkemessungen (Vergleich der Elektrodenlautstärke innerhalb eines CI) und Frequenzabgleich (Seitenvergleich der Tonhöhen links und rechts).

#### Nutzen von Kopfhörern
Wer nur auf einer Seite ein CI trägt, und auf der anderen Seite noch natürliches Gehör hat (wenn auch vielleicht schwerhörig), kann mit Hilfe eines Kopfhörers den beidseitigen Frequenzabgleich machen. Tonhöhen/Frequenzen werden, anders als Lautstärke, in der Regel von Kopfhörern nicht verfälscht. Zur Sicherheit sollte man für Frequenzmessung dennoch einen hochwertigen Kopfhörer nehmen.

#### Studiokopfhörer mit linearem Frequenzgang für Messung Elektrodenlautstärke
- Eine Alternative zu Bluetooth ist ein "Studiokopfhörer mit linearem Frequenzgang". Er ist dafür optimiert, einen gleich lauten Ton auf allen Frequenzen auch gleich laut wiederzugeben.
- Die meisten Kopfhörer jeder Preislage sind nicht linear, sondern haben "Klangoptimierung" z. B. für volleren Bass. Nichtlineare Kopfhörer sind völlig ungeeignet für Lautstärkemessung.

#### Studiokopfhörer mit linearem Frequenzgang für Messung Frequenzabgleich/Tonhöhen
- Tonhöhen/Frequenzen werden von Kopfhörern in aller Regel nicht zu hoch oder zu tief wiedergegeben. Insofern sollte jeder hinreichend hochwertige Kopfhörer für Frequenzabgleich theoretisch geeignet sein.
- Wie hoch oder tief ein Ton psychoakustisch wahrgenommen wird, hängt aber auch davon ab, wie laut er abgespielt wird. Sicherheitshalber empfehle ich hier einen "Studiokopfhörer mit linearem Frequenzgang".

##### Schwachpunkte Studiokopfhörer
- Auch mit Angabe "linearer Frequenzgang" können Studiokopfhörer je nach Frequenzbereich z. B. um die 5 Dezibel zu laut oder zu leise. Das ist für präzise Lautstärkenmessung nicht akzeptabel.

#### Schwachpunkte Kopfhörer allgemein
- Kopfhörer sind für die Position auf dem natürlichen Ohr optimiert. Das CI Mikrofon sitzt aber gewöhnlich irgendwo anders. Das kann dazu führen, daß hohe Töne zu leise wahrgenommen werden und hängt von der zufälligen Position des Mikrofons ab.
- Die Mikrofonabdeckung des CI setzt sich mit der Zeit zu, und der Klang wird dumpf. Diese Verfälschung wirkt entsprechend auch auf Kopfhörer. Bluetooth ist davon nicht betroffen, weil es das Mikrofon umgeht.

#### Empfehlung
- Vermutlich eine gute Wahl ist "Sennheiser HD280Pro".


## Teil B: USB Stick flashen (Betriebssystem aufspielen)

1. Programm balena-etcher installieren: [https://etcher.balena.io/](https://etcher.balena.io/)

2. Auf USB Stick flashen:
   - Neuen USB Stick an einen USB 3 Port einstecken (oft innen blau). (Andere USB Sticks ggf. raus)
   - balena-etcher starten.
   - *Flash from URL* wählen.
   - Adresse https://ci-sound-balancing.org/usb-stick/cimbel-usb.img.gz eintragen.
   - *Select target* anklicken und USB Stick auswählen. (Der Raspberry-USB-Stick wird hier angezeigt mit "General SU_BEMO...R".)
   - *Flash* anklicken. (Es werden 3 Gigabyte heruntergeladen, das dauert einige Zeit.)

(Alternativ: Erst selbst herunterladen, dann *Flash from file* auswählen.)


## Teil C: Von USB booten

### Bootmenü aufrufen
   - Beim Hochfahren des Rechners: Ins Bootmenü wechseln. Geht meist mit F12 oder F10 oder ESC. Gewöhnlich wird kurz angezeigt, mit welcher Taste es geht. (Nicht verwechseln mit den umfangreicheren BIOS Einstellungen.)
   - USB Stick auswählen
   - Nach dem Booten sollte der Linux Desktop von CImbel zu sehen sein.
   - Optional: Man kann im BIOS Menü einstellen, daß immer von USB gebootet wird, wenn ein USB Stick eingesteckt ist. (Bootreihenfolge)

### Mögliche Probleme beim Booten von USB
   - Auf Apple geht es vermutlich gar nicht.

   - Auf MS-Windows: Falls "fastboot" aktiviert ist, kommt man beim Hochfahren nicht ins Bootmenü.
     Lösungen:
     - a) nur einmalig: Windows hochfahren, dann *Neu starten* statt *Herunterfahren* wählen. Dann sollte beim Neustart das Bootmenü erreichbar sein.
     - b) dauerhaft: Windows fastboot abschalten: (KI generierte Anleitung)
       - b1. Drücken Sie Win + R, geben Sie "control" ein und öffnen Sie die Systemsteuerung.
       - b2. Ändern Sie die Ansicht in der oberen rechten Ecke auf *Große Symbole* oder *Kleine Symbole* und klicken Sie auf Energieoptionen.
       - b3. Klicken Sie im linken Menü auf Auswählen, *was beim Drücken von Netzschaltern geschehen soll*.
       - b4. Klicken Sie oben auf *Einige Einstellungen sind momentan nicht verfügbar (erfordert Administratorrechte)*.
       - b5. Deaktivieren Sie im Abschnitt *Einstellungen für das Herunterfahren* das Kontrollkästchen *Schnellstart aktivieren (empfohlen)*.
       - b6. Klicken Sie auf Änderungen speichern und starten Sie den Computer neu, damit die Änderungen wirksam werden.

   - Secure Boot: Eventuell wird das Booten von USB wegen "Secure Boot" verweigert.
     Normalerweise sollte der CImbel USB Stick auch mit aktiven Secure Boot laufen. Falls es doch Probleme gibt:
     Secure Boot abschalten: (KI generierte Anleitung):
     - s1. BIOS/UEFI öffnen: Computer neu starten und beim Start wiederholt die BIOS-Taste drücken (meist F1, F2, Entf, F12 oder Esc).
     - s2. Im BIOS (ggf. erst in den erweiterten Modus wechseln) nach Security, Boot oder Authentication suchen.
     - s3. Secure Boot deaktivieren: Die Option Secure Boot (oder Secure Boot Control) von Enabled auf Disabled stellen. Bei manchen PCs: OS Type von Windows UEFI mode auf Other OS ändern.
     - s4. Mit F10 speichern und beenden, Änderung bestätigen.


## Teil D: PicoASHA flashen
PicoASHA verbindet sich nur mit MED-EL oder Cochlear. Für AB den Edimax nehmen.

PicoASHA auf Raspberry Pico flashen:
   - Micro-USB-Kabel in Pico einstecken.
   - Im vom USB Stick laufenden System: Pico in USB einstecken.
   - Auf dem Desktop *Systempflege* starten.
   - In Zeile *PicoASHA* Button *Neu flashen* auswählen. Die weiteren einfachen Schritte werden dort erklärt. 

## Teil E: Bluetooth-Verbindung herstellen

### Mit PicoASHA
   - Der Pico hat eine LED. Blinkt sie, ist nicht verbunden. Leuchtet sie durchgehend, steht die Verbindung.
   - PicoASHA hat eine Funktion zum automatischen verbinden. Pico in USB einstecken, CI in Pairing Modus versetzen.
   - Bei 2 CI beide CI in Pairing Modus versetzen. PicoASHA erkennt selbst die richtigen Seiten.
   - Wenn es Probleme gibt, *PicoASHA Gui* auf dem CImbel Desktop starten und dort manuell mit *Pair* verbinden.

### Mit Edimax
   - Edimax Bluetooth Adapter in USB einstecken.
   - Auf dem Linux Desktop CImbel starten. Es erscheint Firefox.
   - In der Lesezeichenleiste eira anklicken.
   - In eira kann man mit Klick auf das eira Logo zwischen *Audio Routing* und *Adapters* wechseln.
   - Auf eira *Adapters* gehen. Der Edimax sollte dort erscheinen.
   - Edimax *Output* auf *On* stellen. (Ist es gewöhnlich schon.)
   - Neben *On* auf den kleinen Pfeil klicken.
   - In der Zeile *A2DP | LE Audio | ASHA* auf *A2DP* klicken für Advanced Bionics, oder auf *ASHA* für Cochlear und MED-EL.
   - CI in Pairing Modus versetzen und in eira auf *Scan to add device* klicken.
   - Das CI sollte nach ein paar Sekunden angezeigt werden. Auf *Connect* klicken.
   - Wenn alles funktioniert hat, sollte ein grüner Punkt und das Wort *Streaming* erscheinen. 
   
### Nach erfolgreicher Verbindung: eira Audio Routing
  - In eira auf *Audio Routing* wechseln. (Klick auf eira Icon.)
  - Bei Input sollte *Desktop Audio* stehen.
  - Bei *Left Output* und/oder *Right Output* das CI auswählen (Edimax), oder PicoASHA.
   
## Teil F: Sonstiges

### CImbel starten
   - CImbel Desktop Icon starten. CImbel erscheint im Firefox Browser.

### eira ausprobieren
   - In den Lesezeichen von Firefox wird auch eira angezeigt.
   - Über das Icon von eira kann man zwischen *Adapters* und *Routing* hin- und herschalten.
   - Einfach mal ausprobieren. Man kann viele Eingabegeräte und Ausgabegeräte kombinieren.
   - Siehe auch [DCIG Forum eira Thread](https://dcig-forum.de/forum/index.php?thread/7041-eira-stereo-streamen-mit-ci-h%C3%B6rger%C3%A4t-und-kopfh%C3%B6rer/)

### Paßwort ändern
   - *Systempflege* vom Desktop starten und *Paßwort ändern* auswählen. Das voreingestellte Paßwort ist *cimbel*.

### Internetverbindung herstellen (Optional, geht auch ohne)
   - Ganz oben links das zweite kleine Icon anklicken. WLAN Netzwerk auswählen und WLAN Paßwort eingeben.
   - Alternativ mit Netzwerkkabel verbinden.

### Audios herunterladen (Optional)
   - Um im CImbel Player auch ohne Internet Audios anhören zu können, *Audios verwalten* auswählen. Es werden etliche Audiopakete mit Beschreibung zum Download angeboten.

### Updates (braucht Internet)
   - Jetzt und später immer mal wieder die Updates in *Systempflege* ausführen.
