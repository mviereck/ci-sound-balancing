# Sound Balancing Tool für Cochlea Implantat Träger

Dieses Tool hilft CI-Trägern, die wahrgenommene Lautstärke ihrer Elektroden
systematisch zu vergleichen und eine individuelle Korrekturkurve zu erstellen.
Ziel ist es, exakt gleiche Lautstärke aller Elektroden einzustellen – die
grundlegende Basis für gutes Hören mit CI. Diese Einstellung ist optimal für
Musik und Naturgeräusche. Anpassungen für Sprachverständnis oder Effekte wie
Baßverstärkung sind ebenfalls möglich und können live getestet werden.

Außerdem kann die Tonhöhenwahrnehmung gemessen werden, vergleichend das linke
und das rechte Ohr. Auf Basis der gemessenen Frequenzen kann der Audiologe das
CI so anpassen, daß die Tonhöhen links und rechts gleich klingen.

## Wie ist der Ablauf?

**1. Seitenwahl** – Wählen Sie oben zwischen den Seiten LINKS und RECHTS.

**2. Reiter Implantat** – Tragen Sie auf CI Seite(n) Ihren Hersteller ein.
Falls bekannt, korrigieren Sie die Frequenzbandeinträge pro Elektrode.
Standardwerte sind voreingestellt. **Wichtig:** Deaktivierte Elektroden müssen
in Spalte „Aktiv" angehakt werden.

**3. Reiter Implantat: Andere Seite** – Machen Sie auch dort Einträge. Wenn Sie
dort kein CI tragen, geben Sie an, wie Sie dort hören (Normal, schwerhörig,
taub).

**4. Lautstärke** – Stellen Sie die Lautstärke ihres PC oder Smartphone auf
gefühlt 3/4 ein. Nicht leise, noch nicht unangenehm laut.

**5. Messung** – Wählen Sie die CI Seite und starten Sie eine Testreihe in
[Messungen → Elektrodenlautstärke](cimbel:messungen/elektrodenlautstaerke). Das
Tool spielt Tonpaare ab; Sie stellen ein, bis beide gleich laut klingen. Bei 2
CI machen Sie die Messung für beide Seiten.

**6. Player** – Laden Sie eine Musikdatei und hören Sie den Unterschied mit und
ohne Korrektur.

**7. Stereo-Balance** – In
[Messungen → Stereo-Balance](cimbel:messungen/stereobalance) können Sie den
Lautstärkenunterschied zwischen links und rechts ausgleichen.

**8. Latenz** – In [Messungen → Latenz](cimbel:messungen/latenz) können Sie,
falls vorhanden, einen Zeitunterschied zwischen links und rechts korrigieren.

**9. Frequenzabgleich** – In
[Messungen → Frequenzabgleich](cimbel:messungen/freqmatch) können Sie die
Tonhöhen messen, so daß sie links und rechts hoch oder tief gleich klingen.

**10. Player** – Testen Sie wieder im Player. Dort können Sie auch
„Frequenz-Warping" aktivieren, falls Sie einen Frequenzabgleich-Test gemacht
haben.

**11. Kurven und Schieber** – In den Reitern [Kurven](cimbel:kurven) und
[Schieber](cimbel:schieber) können Sie die Elektrodenlautstärke weiter
justieren, z. B. Optimierung für Sprache. Sie können Einstellungsveränderungen
live hören, wenn Sie gleichzeitig ein Audio abspielen.

> Verwenden Sie möglichst ein CI-Programm ohne Sprachfilter, das ansonsten
> Ihrem Hauptprogramm entspricht. Sprachfilter neigen dazu, Töne zu
> verfälschen. Verbinden Sie Ihr CI mit Bluetooth für möglichst klare Töne.

## Für Ihren Audiologen

Die Ergebnisse können im Reiter Laden/Speichern ausgedruckt werden. Der Ausdruck
enthält die Meßergebnisse, Ihre gewünschten Korrekturen und die resultierenden
Equalizer-Werte.

## USB-Stick

Eine Anleitung, CImbel als bootfähigen USB-Stick einzurichten, finden Sie hier:
[USB-Stick-Anleitung](cimbel:usb-anleitung).
