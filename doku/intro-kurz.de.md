[cimbel:owntab]
# CImbel - CI Sound Balancing Tool für Cochlea Implantat Träger (Kurzanleitung)

Dieses Tool soll CI Trägern zu besserem Hören verhelfen.

Zwei Messungen sind zentral:
- Messen der Elektrodenlautstärken auf einer Seite.
- Frequenzvergleich (Tonhöhen) links und rechts je Elektrode.

Ziele:
- Ausgeglichene Lautstärke aller Elektroden.
- Gleiche Frequenzwahrnehmung (Tonhöhen) links und rechts.
- Insgesamt möglichst natürliches Hören

Kerngedanken:
- Gut ausgeglichene Elektrodenlautstärke ist wesentliche Ausgangsbasis für gutes Hören.
- Gleiche Tonhöhenwahrnehmung links und rechts trägt wesentlich zu harmonischer Wahrnehmung bei.
- Beides zusammen ist ein großer Gewinn für Klangqualität, oft auch für Sprachverständnis.

Dies ist eine Kurzanleitung. Es gibt auch eine [ausführlichere Anleitung für CImbel](cimbel:intro/lang).

Im [DCIG Forum](https://dcig-forum.de/forum/index.php?thread/6838-tool-f%C3%BCr-sound-balancing-test/) können Sie Fragen zu CImbel stellen.

## Meßumgebung

CImbel läuft im Browser und kann deshalb ohne Umstände direkt auf sehr vielen Geräten getestet werden.
Jedoch haben viele Geräte und Systeme eine "Klangoptimierung", die Meßergebnisse
verfälschen kann. [CImbel stellt deshalb ein eigenes Betriebssystem zur Verfügung,
das von USB gestartet werden kann und eine standardisierte Meßumgebung bietet.](cimbel:intro/usb).
Verwenden Sie für möglichst sichere Meßergebnisse bitte dieses System und die dort empfohlene Hardware.

## Meßprogramm im CI Prozessor
Verwenden Sie möglichst ein CI-Programm ohne Sprachfilter, das ansonsten
Ihrem Hauptprogramm entspricht. Sprachfilter neigen dazu, Töne zu
verfälschen und die Messung zu erschweren.

## Wie ist der Ablauf?

**1. Seitenwahl** – Wählen Sie oben zwischen den Seiten LINKS und RECHTS.

**2. Reiter Implantat** – Tragen Sie auf CI Seite(n) Ihren Hersteller ein.
Falls bekannt, korrigieren Sie die Frequenzbandeinträge pro Elektrode.
Standardwerte sind voreingestellt. **Wichtig:** Deaktivierte Elektroden müssen
in Spalte „Aktiv" abgehakt werden.

**3. Reiter Implantat: Andere Seite** – Machen Sie auch dort Einträge. Wenn Sie
dort kein CI tragen, geben Sie an, wie Sie dort hören (Normal, schwerhörig,
taub).

**4. Lautstärke** – Stellen Sie die Lautstärke ihres PC oder Smartphone auf
100% ein. Machen Sie Lautstärkeeinstellungen nur in CImbel selbst.

**5. Messung** – Wählen Sie die CI Seite und starten Sie eine Testreihe in
*Messungen → Elektrodenlautstärke*. Das
Tool spielt Tonpaare ab; Sie stellen ein, bis beide gleich laut klingen. Bei 2
CI machen Sie die Messung für beide Seiten.

**6. Player** – Laden Sie eine Musikdatei und hören Sie den Unterschied mit und
ohne Korrektur.

**7. Stereo-Balance** – In
*Messungen → Stereo-Balance* können Sie den
Lautstärkenunterschied zwischen links und rechts ausgleichen.

**8. Latenz** – In *Messungen → Latenz* können Sie,
falls vorhanden, einen Zeitunterschied zwischen links und rechts korrigieren.

**9. Frequenzabgleich** – In
*Messungen → Frequenzabgleich* können Sie die
Tonhöhen messen, so daß sie links und rechts hoch oder tief gleich klingen.

**10. Player** – Testen Sie wieder im Player. Dort können Sie auch
„Frequenz-Warping" aktivieren, falls Sie einen Frequenzabgleich-Test gemacht
haben.

**11. Kurven und Schieber** – In den Reitern *Kurven* und
*Schieber* können Sie die Elektrodenlautstärke weiter
justieren, z. B. Optimierung für Sprache. Sie können Einstellungsveränderungen
live hören, wenn Sie gleichzeitig ein Audio abspielen.

## Für Ihren Audiologen

Die Ergebnisse können im Reiter Laden/Speichern ausgedruckt werden. Der Ausdruck
enthält die Meßergebnisse und Ihre gewünschten Korrekturen.
