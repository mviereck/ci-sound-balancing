[cimbel:owntab]
# CImbel - CI Sound Balancing Tool für Cochlea Implantat Träger (Ausführliche Anleitung)

Dieses Tool dient Trägern von Cochlea Implantaten zur Messung ihrer wahrgenommenen Lautstärken und Tonhöhen.
Ziel ist besseres Hören, sowohl im Klangerleben als auch im Sprachverstehen.
Das Tool unterstützt Geräte aller drei großen Hersteller: MED-EL, Cochlear und Advanced Bionics.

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

Prüfung des Ergebnisses:
- Auf Basis der Meßergebnisse können Audiodateien mit simulierter Anpassung abgespielt werden. 
- Sobald das für Sie gut klingt, können Sie für Ihren Audiologen eine Übersicht gewünschter Änderungen ausdrucken.

Sie finden das Tool hier, es läuft online im Browser: [CImbel - CI Sound Balancing](https://mviereck.github.io/ci-sound-balancing/)

Da CImbel im Browser läuft, können Sie es auf sehr vielen Geräten direkt ohne Umstände testen. Für eine sichere Messung sollten Sie jedoch eine standardisierte Meßumgebung nutzen; diese wird in Form eines [Live-Systems bereitgestellt, das von einem USB Stick auf normalen Computern (außer Apple) läuft](cimbel:intro/usb).

[[toc]]

## Hintergrund

Ziel ist es, daß alle Elektroden sich gleich laut anhören ("loudness balancing"), sowie daß die Tonhöhen links und rechts als gleich hoch bzw. tief empfunden werden.

Dieser Ausgleich von Elektrodenlautstärke (je CI) und Tonhöhen (links/rechts) ist die Basis für angenehmes und möglichst natürliches Hören.

Audiologen haben gewöhnlich nicht genug Zeit, um diese Messungen in der gebotenen Gründlichkeit durchzuführen. Da hilft dieses Tool: Sie können die Messungen allein zu Hause durchführen, ohne jeden Zeitdruck.

Auf Basis dieser selbst ermittelten Meßdaten kann im integrierten Audioplayer eine simulierte Anpassung abgespielt werden. So können Sie vorab einschätzen, ob Ihre Selbstmessung zu einer hörbaren Verbesserung führt.

Zusätzlich zum reinen Ausgleich von Lautstärke und Tonhöhe können Sie halbautomatische Anpassungen zur Verbesserung von Sprachverständnis machen, oder z.B. Bässe oder Höhen betonen. Sie können die Wirkung Ihrer Anpassungen live hören, wenn Sie gleichzeitig Musik oder ein Hörbuch im Audioplayer laufen lassen.

Wenn Sie schließlich eine Anpassung gefunden haben, die Ihnen gut erscheint, können Sie die dafür nötigen Änderungen ausdrucken und Ihrem Audiologen geben.

## Einschränkung

Das Tool arbeitet ausschließlich mit akustischen Signalen. Akustische Signale können auch benachbarte Elektroden mit aktivieren. Das macht die Messung ein Stück weit ungenau. Ideal wäre eine direkte Stimulation der einzelnen Elektroden, aber diese Möglichkeit bleibt dem Audiologen vorbehalten.

Unterschiedliche Geräte und Betriebssysteme machen oft unterschiedlichste "Klangoptimierungen", die zu verfälschten Meßergebnissen führen. Für eine möglichst sichere, unverfälschte Messung nutzen Sie bitte das oben genannte USB-Live-System und die dort empfohlene Hardware.
 
## Wichtige Empfehlung: Testprogramm ohne Filter

Damit Sie die Lautstärke der einzelnen Elektroden möglichst unverfälscht beurteilen können, sollten alle automatischen Klangverarbeitungs-Filter im CI-Prozessor deaktiviert sein. Bitten Sie Ihren Audiologen, Ihnen dafür ein zusätzliches Testprogramm einzurichten.

Folgenden Satz können Sie dazu nutzen (Begriffe gelten für MED-EL/MAESTRO; bei Cochlear und Advanced Bionics gibt es entsprechende Filter unter anderen Namen, der Audiologe weiß, was gemeint ist):
  
>„Bitte legen Sie mir auf einer freien Programm-Position eine Test-MAP an, in der alle ASM-Filter deaktiviert sind: 
>
>- Microphone Directionality: Omni
>- Adaptive Intelligence: Off
>- Wind Noise Reduction: Off
>- Ambient Noise Reduction: Off
>- Transient Noise Reduction: Off
>
>Compression Ratio und sonstige Map-Parameter bitte unverändert lassen. Diese MAP brauche ich nur für eine Lautheits-Messung zu Hause."

(Weitere denkbare Einstellungen für bestmögliche Meßbedingungen werden noch durchdacht.)

### Außerdem wichtig: Daten Ihrer MAP beim Audiologen erfragen

Im Reiter Implantat können Sie zahlreiche technische Werte zu Ihrem CI eintragen. Das Tool funktioniert annähernd auch ohne diese Werte; mit ihnen werden die Ergebnisse und Empfehlungen für den Audiologen aber präziser. Sie finden diese Werte nicht selbst, sondern müssen sie beim Audiologen erfragen.
Sie haben hierfür ein Auskunftsrecht.(Gesetzlich verankert in §630g BGB, Einsichtnahme in die Behandlungsakte)

Folgender Satz hilft:

>„Bitte drucken Sie mir einen Fitting-Report (alle Map-Parameter) meiner aktuellen MAP aus. Ich brauche die Werte für eine Lautheits-Messung zu Hause mit dem CI-Sound-Balancing-Tool. **Insbesondere die Frequenzbänder mit Untergrenze und Obergrenze je Elektrode sind sehr wichtig**. Außerdem, welche Elektroden eventuell deaktiviert sind"

Falls Rückfragen kommen, welche Werte konkret gemeint sind:

>- Implantat-Modell und Audioprozessor-Modell
>- (!) FAT (Frequency Allocation Table): Die Untergrenzen und Obergrenzen in Hertz (Hz) für jedes Frequenzband. (Mittenfrequenzen allein reichen nicht.)
>- (!) Status jeder Elektrode (aktiv / deaktiviert)
>- (!) MCL pro Elektrode
>   - MED-EL: MCL in qu
>   - Cochlear: C-Level in CL
>   - Advanced Bionics: M-Level in CU
>- Kodierungsstrategie und Stimulationsrate
>- Cochlear zusätzlich: IIDR (Instantaneous Input Dynamic Range, in dB)
>- Advanced Bionics zusätzlich: IDR (Input Dynamic Range, in dB)
>- MED-EL: Welche Elektroden durch FSP oder FS4 stimuliert werden.
>- MED-EL zusätzlich: MAPLAW c-Wert

Prüfen Sie vor Ort noch nach, ob Sie aus den Daten wirklich die Frequenzbänder je Elektrode ablesen können! Lassen Sie es sich vom Audiologen zeigen.

Aktuell werden nicht alle hier abgefragten Werte von CImbel genutzt; es ist dennoch informativ, sie zu kennen, und manche davon werden später vielleicht doch noch gebraucht.

### Mikrofonabdeckung
Mikrofonabdeckungen haben Filter, die sich mit der Zeit zusetzen und den Klang dumpfer und undeutlich machen. Falls Sie mit Kopfhörern messen: Für bestmögliche Messungen verwenden Sie frische Mikrofonabdeckungen.

## Vorgehensweise:
### Lautstärke ausgleichen
#### Im Reiter *Implantat*: 
Grundsätzliche technische Angaben zu Ihrem CI.

- Wählen Sie oben die Seite *LINKS/RECHTS* aus, auf der Sie das CI tragen.
- Tragen Sie mindestens Ihren CI Hersteller ein, sofern bekannt, auch Modell usw.
- Markieren Sie deaktivierte Elektroden unter *AKTIV* als *DEAKTIVIERT* (Häkchen entfernen).
- Tragen Sie die erfragten Frequenzbänder je Elektrode ein. Voreingestellt sind Standardwerte, die aber bei Ihnen anders sein können. 
- Testen Sie den Ton für jede Elektrode (Button unten auf der Seite, *Elektroden über Töne anspielen*). Auffällige Elektroden, z. B. mit starkem Rauschen, in *STATUS* markieren.
- Machen Sie alle Angaben auch für das andere Ohr. Auch *normalhörend* oder *schwerhörig* oder *taub* gegebenenfalls eintragen, wenn sie dort kein CI tragen.

Sie können die Messungen auch ohne selbst eingetragene Frequenzbänder durchführen, CImbel verwendet dann Standardwerte je Hersteller. Für möglichst präzise Messung und damit sichere Ergebnisse sollten Sie die Werte aber prüfen und korrigieren.

#### Im Reiter *Messungen* -> *Elektrodenlautstärke*
Vergleich der Lautstärken der Elektroden.
- Für die Seite(n) mit CI machen Sie zunächst nur die Messung *Elektrodenlautstärke*.
- In dieser Messung werden alle Elektroden paarweise miteinander verglichen, und Sie justieren die Lautstärke, bis sich beide Elektroden gleich laut anhören.
- Nutzen Sie möglichst Bluetooth zum Streamen für sauberen Klang. Folgen Sie bitte den Bluetooth-Empfehlungen in der Beschreibung des USB-Live-Systems, um Verfälschungen durch Bluetooth Codecs zu vermeiden.
- Stellen Sie die Lautstärke ihres Computers (oder Smartphones) auf 100% ein, und machen Sie Lautstärkeänderungen nur innerhalb von CImbel. So können Sie die Meßlautstärke sicher reprodizieren.
- Steuerung der Tests:
  - Justieren Sie mit den *Pfeiltasten* die Lautstärke.
  - Mit der *Leertaste* Ton erneut abspielen.
  - Sobald die Töne gleich laut sind, mit *Enter* bestätigen.
  - Optional: Anderen Ton zum Testen auswählen.
    - Anmerkung: Es stehen einige Töne zur Auswahl. 
      - Sinuston ist Standard. 
      - Schmalbandrauschen kann zu erstaunlich großen Abweichungen in der Messung führen. Diesen Ton erst einmal nur experimentell nutzen, oder als ganz eigene Testreihe unabhängig von einer Sinustonmessung.
- Empfohlenes Vorgehen: 
  - Erst Testverfahren *Vollständig*. Der Test ist in Runden aufgeteilt, die zunemend schwieriger werden. Machen Sie ihn so weit wie möglich. Mindestens 3 oder 4 Runden (von insgesamt 6) sollten Sie machen.
  - Dann Testverfahren *Konvergenz*, gerne mehrfach. Es erkennt die größten Ausreißer in der bisherigen Messung und bietet sie erneut zum Vergleich an.
  - Über dem Slider wird eine Marke mit errechnetem Schätzwert und Ungenauigkeitbereich angezeigt. Darauf kann man sich nicht verlassen, es kann aber einen Anhaltspunkt bieten.
- Jeder Test kann jederzeit unterbrochen und später an gleicher Stelle weitergeführt werden.
- Jeder Test kann beliebig oft wiederholt werden, um die Ergebnisse zu verfeinern.
- Die Messungen *Stereo-Balance* und *Frequenzabgleich* zunächst auslassen.
 
#### Im Reiter *Meßergebnisse* -> *Elektrodenlautstärke*
Anzeige der errechneten Anpassung gemäß Ihrer Messungen.

- Im Subreiter *Elektrodenlautstärke* sehen Sie die empfohlenen Veränderungen pro Elektrode dargestellt in einer Grafik.
- Die Farben der Balken pro Elektrode deuten an, wie sicher das Meßergebnis zu beurteilen ist:
  - *rot*: Ergebnis unsicher, große Abweichungen in den Messungen
  - *gelb*: Ergebnis brauchbar, gut, ok
  - *grün*: Sehr gutes Ergebnis, zuverlässig
- Der Wert *Residuum* zeigt die Verläßlichkeit der Messung als mathematischen Wert. Ein *Residuum* <1 ist sehr gut und wird *grün* angezeigt. Das heißt, die Abweichung der Messungen liegt bei unter 1 Dezibel.
 
#### Im Reiter *Player*
Spielen Sie eine Audiodatei ab, um die Auswirkung Ihrer Messungen zu simulieren. Es stehen Musik, Sätze, Hörbücher und Geräusche zur Auswahl. Sie können auch eigene Audiodateien abspielen.
- Der eingebaute Equalizer verändert den Ton annähernd so, wie er sich anhören würde, wenn der Audiologe Ihr CI gemäß Ihren Messungen neu einstellt.
- Mit dem Ausgleich der Elektrodenlautstärke Ihres CI haben Sie eine wertvolle Grundlage geschaffen. Damit sollte sich bereits vieles klarer anhören als vorher.
- Schalten Sie den Button *Elektrodenlautstärke* mehrfach an und wieder aus, um den Unterschied zu hören.

#### Im Reiter *Kurven*

Im Reiter *Kurven* können Sie die Lautstärke aller Elektroden gemeinsam einer Kurve folgend verändern. Dafür stehen verschiedene Kurvenberechnungen zur Verfügung.

Empfehlungen:
- Lassen Sie eine Audiodatei im *Player* laufen. Nehmen Sie ein Hörbuch, oder lassen Sie Sätze in Endlosfolge abspielen.
- Aktivieren Sie *Sprache*. Ändern Sie die Einstellung mit den *Pfeiltasten hoch/runter* und hören Sie live, wie sich die Veränderung auf Ihr Sprachverstehen auswirkt.
- Deaktivieren Sie *Sprache* und aktivieren Sie *Sinus*. Lassen Sie Musik im *Player* laufen. Verändern Sie mit den *Pfeiltasten hoch/runter* den Wert und hören Sie live, wie sich Höhen und Bässe verändern.
- Deaktivieren Sie *Sinus* und probieren Sie auch andere Kurven aus.
- Finden Sie eine Kurve oder eine Kombination von Kurven, die Ihnen zusagt.
- Gehen Sie in den Reiter *Player*, spielen Sie etwas ab, und schalten Sie den Button *Kurven* mehrfach an und wieder aus, um den Unterschied zu hören.

#### Im Reiter *Schieber*
Erlaubt manuelle Lautstärkeänderung einzelner Elektroden.
- Diese Funktion werden Sie in der Regel nicht benötigen. Sie gibt Ihnen Freiheit für Experimente.
- Sie können die Veränderung durch *Elektrodenlautstärke* und *Kurven* mit einblenden lassen.
- Sie können die Veränderungen live im Player hören.

#### Im Reiter *Laden/Speichern*
- Sichern Sie Ihre Meßdaten und Ihre Einstellungen.

## Für Ihren Audiologen
Ausdrucke für Ihren Audiologen mit den gewünschten Änderungen.

- Stellen Sie im *Player* alles so ein, wie Sie hören möchten.
  - Beachten Sie dabei auch die Einstellung *LINKS/RECHTS* sowie die Checkbox *Beide Seiten*.
- Gehen Sie in den Reiter *Laden/Speichern* und klicken Sie auf *Einstellungswünsche drucken*.
- Stellen Sie den Player so ein, daß nur Lautstärkenausgleich (Button *Gemessen*) erfolgt. Die Buttons *Kurven* und *Schieber* deaktivieren. Drucken Sie auch das aus als Einstellungswunsch für Ihr zukünftiges Testprogramm.
- Nehmen Sie die Ausdrucke mit zu Ihrem nächsten Audiologentermin.

### Empfehlung für neue Programmbelegung
- Behalten Sie unverändert das Programm, das Sie bisher gut gewohnt sind und im Alltag benutzen.
- Belegen Sie einen Programmplatz als Testprogramm mit exakt gleich lauten Elektroden ohne Filter. Das wird Ihre Basis für zukünftige Messungen und Experimente.
  - Dieses Testprogramm könnte auch ein Lieblingsprogramm für Musik oder Naturgeräusche für Sie werden.
- Belegen Sie ein oder zwei Programmplätze mit Wunscheinstellungen, die Sie mit Hilfe des Tools ermittelt haben, beispielsweise mit der Sprachkurve.

## Weitere Messungen
### Reiter *Messungen* -> *Stereo-Balance*
Lautstärkenvergleich links und rechts. 
- Vor dieser Messung sollte die Messung *Elektrodenlautstärke* bereits durchgeführt worden sein.
- Aus der Messung wird ein Mittelwert berechnet, der als Empfehlung für Lautstärkenanhebung  oder -absenkung für eine Seite empfohlen wird.
- Der Ausgleich kann im Player per Button aktiviert werden.

### Reiter *Messungen* -> *Latenz*
Zeitversatz zwischen links und rechts messen.
- Bei unterschiedlicher Versorgung links und rechts können die Töne zeitversetzt eintreffen.
- Mit diesem Test können Sie diese Latenz messen. Je nach Gerät kann eine Korrektur vom Audiologen oder Akustiker vorgenommen werden.
- Wenn die Lautsärke links und rechts sehr gut ausgeglichen ist, können Sie als Anhaltspunkt auch darauf achten, "wo" Sie den Ton hören. Eher links, rechts, oder mittig im Kopf.
- Ein Ausgleich kann im Player aktiviert werden.

Dieses Meßverfahren ist noch etwas rudimentär und soll in zukünftigen Versionen verfeinert werden.
 
### Reiter *Messungen* -> *Frequenzabgleich*
Messung von Tonhöhenunterschieden links und rechts.
- Es wird sehr empfohlen, vor dieser Messung *Elektrodenlautstärke* und *Stereo-Balance* bereits durchgeführt zu haben. Unterschiedliche Lautstärke kann die Tonhöhenwahrnehmung verfälschen.
#### Kopfhörer
- Für diesen Test ist ein Kopfhörer sinnvoller als eine Bluetoothverbindung; es sei denn, Sie tragen 2 CI und können auf beide zugleich streamen.
- Wenn Sie mit Kopfhörer messen, verwenden Sie vorzugsweise einen **Studiokopfhörer mit linearem Frequenzgang**. Ich selbst verwende den "AKG K702". Normale HiFi-Kopfhörer, auch hochwertige, haben oft veränderte Frequenzen für schöneres Klangerleben; diese Veränderungen könnten aber eventuell die Messung verfälschen.
#### Hinweis zu Hörgeräten:
- Sie sollten Frequenzen ohne Hörgerät testen. Hörgeräte verfälschen Tonhöhen.
- Machen Sie auch auf dem schwerhörigen Ohr den Elektrodenlautstärke-Test und danach den Stereo-Balance-Test. So gut es geht sollten Sie final auf beiden Seiten gleich laut hören.
#### Testablauf
- Der Test zeigt ein Klavier.
- Sie werden aufgefordert, den nächstliegenden Ton anzuspielen, der noch gerade so höher oder tiefer klingt. Bleiben Sie immer auf der sicheren Seite, wo Sie noch klar unterscheiden können.
- In mehreren Runden werden die Tonhöhenunterschiede immer kleiner. Wenn Sie merken, daß Sie nicht weiter verfeinern können, beenden Sie den Test.
- Im Reiter *Meßergebnisse->Frequenzabgleich* können Sie die Meßergebnisse sehen.
#### Player
- Im *Player* kann mit *Frequenz-Warping* eine Simulation veränderter Tonhöhen aktiviert werden. Die Qualität der Simulation ist aber leider sehr bescheiden, und die Berechnung dauert etwas Zeit. Es kann aber eine Idee davon geben, wie die Veränderung wirken könnte.
#### Frequenzbänder
Die gemessenen Frequenzen müssen noch in Frequenzbänder für die CI Einstellung umgerechnet werden. Eine entsprechende Funktion in CImbel ist noch in Arbeit, die Vorabversion finden Sie im Reiter Frequenzbänder.
