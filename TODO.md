# ToDo: Umbau zum kleinen Ego-Shooter

Stand: 23.12.2026. **Schritt 1 bis 4 und das Movement sind gebaut und automatisch getestet.** Es fehlt Tims Urteil. Danach kommt Etappe 2.

## Das soll Tim testen

- [x] Maustempo: 0,33, von Tim eingestellt (zwischen 0,27 und 0,40). Die Testhilfe ist ausgebaut.
- [ ] Fühlt sich das Rutschen mit der tieferen Kamera echt an?
- [ ] Mit echter Maus zielen. In den Tests drehte ein Skript den Blick.
- [ ] Fühlen sich Sprint, Rutschen und die orangen Sprünge gut an?
- [ ] Ist die Map groß genug, und sind 120 Sekunden pro Runde passend?
- [ ] Passt die Ladezeit von 2 Sekunden?
- [ ] Soll ein Treffer weiter genügen?
- [ ] `etappe-1.rbxl` vom alten Stand speichern, falls gewünscht. Der alte Code liegt in Git unter `etappe-1`, ältere Fassungen des Orts stehen im Versionsverlauf bei Roblox.

Wo diese Datei dem `SPIELPLAN.md` widerspricht, gilt diese Datei.

## Was Tim möchte

- [x] **Ego-Perspektive:** Der starre Blick von oben fühlt sich nicht dynamisch an. Das Spiel soll eher ein kleiner Ego-Shooter sein.
- [x] **Dynamischere Map:** verschiedene Höhen und Hindernisse.
- [x] **Spannenderes Movement:** zum Beispiel Sprint und Slide. Siehe eigener Abschnitt unten.
- [x] **Nachladen, wo es Sinn ergibt:** Einen Bogen kann man nachladen, ein Schwarzes Loch nicht.

## Entschieden (Tim, 23.12.2026)

- **Alle spielen in der Ego-Sicht.** Es gibt kein Umschalten auf die Sicht von oben.
- **Ein Treffer genügt**, erst einmal. Nach dem ersten Ego-Test neu bewerten.
- **Nachladbare Waffen behält man.** Alle anderen sind nach ihren Benutzungen weg.
- **Der Vorrat ist unbegrenzt.** Nachladen kostet nur Zeit.

## Von Claude entschieden (23.12.2026)

Tims Auftrag: Bei offenen Fragen gilt die Antwort, die mehr Spaß macht und etwas Zufall hineinbringt. Tim kann alles davon ändern. **Gebaut sind die ersten vier Punkte.** Der Rest gehört zu den Etappen 2 und 3.

- **Ausgeschiedene** sehen bis zur nächsten Runde alles von oben, ab Etappe 3 spielen sie als Geist weiter.
- **Eine feste Map genügt (Tim, 23.12.2026).** Die Zufalls-Map ist gestrichen.
- **Runden-Überraschung (Schritt 2):** Manche Runden haben eine zufällige Besonderheit, zum Beispiel Sprungfelder oder bewegliche Plattformen. Sie wird vor dem Start angesagt. Gebaut mit 50 % Chance: Sprungfelder, Turbo-Plattformen, schmale Brücken.
- **Glückspfeil (Schritt 3):** Beim Nachladen kommt selten ein besonderer Pfeil. Alle haben dieselbe Chance, und man sieht ihn am Bogen. Gebaut mit 12 % Chance: golden, fällt nicht, trifft leichter.
- **Waffe loswerden (Etappe 2):** Auf Tastendruck tauscht man sie gegen einen Gegenstand am Boden.
- **Kombinationen nachladen:** nur, wenn beide Zutaten nachladbar sind.
- **Geister (Etappe 3):** Zuerst wird die Tausch-Variante gebaut: Wer mit dem Amboss trifft, lebt wieder.

## Schritt 1: Ego-Perspektive

- [x] Kamera auf Augenhöhe, Maus steuert den Blick, Mauszeiger ist gefangen.
- [x] Fadenkreuz in der Bildmitte.
- [x] Laufen in Blickrichtung (WASD), Schubsen in Blickrichtung.
- [x] Zielen auch nach oben und unten. Bisher fliegen Pfeile immer waagerecht auf fester Höhe.
- [x] Treffer in 3D prüfen. Bisher zählt nur der Abstand auf der Ebene plus eine einfache Höhenprüfung.
- [x] Eigene Waffe sichtbar im Bild, der eigene Körper ist ausgeblendet.
- [x] Gegner bleiben gut erkennbar: kräftige Farbe behalten. Der Bodenring hilft in der Ego-Sicht kaum noch.
- [x] Hinweis, wenn man von hinten geschubst oder getroffen wird, weil man es nicht mehr sieht.
- [x] Ausgeschiedene schauen bis zur nächsten Runde von oben zu.
- [x] Tempo, Sichtfeld und Sprunghöhe neu abstimmen und in `Config` eintragen.

**Fertig, wenn:** zwei Testspieler auch mit 100 ms Verzögerung dieselben Treffer sehen, zehn Runden ohne Fehler laufen und Tim Zielen und Bewegen gut findet.

**Testergebnis (zwei automatische Spieler, etwa 100 ms Ping):**

- 10 Runden am Stück ohne Fehler, allerdings nur mit Abstürzen. Danach 9 weitere Runden mit 4 Pfeiltreffern und 5 Schubs-Stürzen.
- Beide Seiten sahen jeden Treffer gleich. Kein Pfeil sah wie ein Treffer aus, ohne einer zu sein (14 Pfeile).
- [x] Tim findet das Spannen und das Pfeiltempo gut.

**Nachbesserung nach Tims erstem Test (23.12.2026):**

- [x] Bogen mit der rechten Maustaste spannen, mit der linken schießen. Beim Spannen läuft man langsamer, und die Sehne bewegt sich mit. Schubsen liegt jetzt auf F.
- [x] Je weiter gespannt, desto schneller und weiter fliegt der Pfeil (Tempo 45 bis 170, vorher immer 70). Pfeile fallen jetzt mit der Zeit.
- [x] Gegner sehen einen leuchtenden Pfeil, wenn jemand spannt.
- [x] Maus erst auf 40 %, dann auf 12 % verlangsamt (`Camera.MouseSpeed`). Der Regler im Roblox-Menü wirkt zusätzlich.
- [x] Bogen weiter rechts im Bild.
- [x] Zwei-Spieler-Test mit etwa 100 ms: 4 Runden ohne Fehler, 3 Pfeiltreffer, 1 Schubs-Sturz, von beiden gleich gesehen. Zweimal zeigte der Schütze einen Pfeil, der nicht zählte, weil er im selben Moment selbst ausschied.
- Idee: Armbrust als eigene Waffe für später. Immer volle Kraft, aber langsames Spannen.

## Schritt 2: Map mit Höhen und Hindernissen (gebaut)

- [x] Mittelinsel und acht Startinseln auf Höhen von 0 bis 20. Auf der ersten, kleineren Map war jede ohne Sprint erreichbar. Seit 23.12.2026 ist die Map fast doppelt so breit, mit sechs Zwischeninseln, höheren Mauern und ohne grauen Boden darunter.
- [x] Vier orange Stege, die man nur mit Sprint schafft. Im Test fiel man gehend jedes Mal, mit Sprint klappte es jedes Mal.
- [x] Vier bewegliche Plattformen: zwei Fähren und zwei Aufzüge. Steckende Pfeile fahren mit.
- [x] Unebenes zum Rutschen: lange Rutschbahn, zweite Rampe, Buckelbrücke, Hügel in der Mitte.
- [x] Zwei Sprungfelder in der Mitte, vier weitere als Überraschung.
- [x] Deckung: Mauern, Kisten, Säulen.
- [x] Pfeile bleiben in Inseln und Hindernissen stecken.
- [x] Kein Startplatz sieht einen anderen (alle Paare per Skript geprüft).
- [x] Startplätze, Sturzgrenze und Schussgrenze an die Höhen angepasst.
- [x] Runden-Überraschungen.
- [ ] Prüfen, dass man sich nirgends dauerhaft verstecken oder hängen bleiben kann. In den Tests blieb kein Testspieler hängen, gezielt gesucht wurde nicht. Eine Runde endet spätestens nach 120 Sekunden.

## Movement: Sprint und Slide (gebaut)

- [x] **Sprint** auf Umschalt: Tempo 30 statt 20. Nicht beim Spannen. In der Luft behält man das Tempo vom Absprung.
- [x] **Slide** auf C oder Strg, nur aus dem Sprint. Auf ebenem Boden etwa 20 Studs weit, auf der Rutschbahn über 40.
- [x] Rutschend fliegen Pfeile in Kopfhöhe vorbei, tiefe treffen.
- [x] Schubs aus dem Rutschen wirft weiter.
- [x] Mit etwa 100 ms Verzögerung getestet.
- [ ] Rutschgefühl verstärken (Tims Idee): ganz leichte Windspuren im Bild und das Sichtfeld (FOV) leicht herauszoomen. Beim Rutschen gilt bisher dasselbe weitere Sichtfeld wie beim Sprint (84 statt 75). Eigene Beine im Bild möchte Tim nicht.
- Ideen für später: Doppelsprung, an Kanten hochziehen, kurzer Ausweichschritt.

## Schritt 3: Nachladen (gebaut)

- [x] Bogen: 3 Schüsse, 2 Sekunden Ladezeit, beliebig oft. Werte in `Config`.
- [x] R lädt nach. Ist der Bogen leer, genügt der Versuch zu schießen oder zu spannen.
- [x] Beim Nachladen kann man laufen, springen und schubsen, aber nicht schießen.
- [x] Der Server entscheidet, wann nachgeladen ist.
- [x] Anzeige für Schüsse und Ladefortschritt, Texte angepasst.
- [x] Glückspfeil.
- [x] Für alle sechs Gegenstände festgelegt, siehe Tabelle im `SPIELPLAN.md`, Abschnitt 3. Eingebaut wird es mit der jeweiligen Waffe.

**Testergebnis für Schritt 2, 3 und Movement:** 22 Runden mit drei automatischen Spielern bei etwa 100 ms Ping. Keine Fehler, kein Ruckler über 3 Studs, alle drei sahen dieselben Ausfälle. Davor 13 Runden mit vier Spielern ohne Verzögerung, ohne Fehler, aber mit zwei Rucklern. Die flachere Trefferzone beim Rutschen kam danach und wurde nur allein getestet. Vier Spieler mit Verzögerung wurden nur vor den letzten Korrekturen getestet, da ruckelte es am Startplatz.

## Schritt 4: Spielplan anpassen (erledigt)

- [x] `SPIELPLAN.md` Abschnitte 1 bis 5 überarbeitet.
- [x] Alle 15 Kombinationen in der Ego-Sicht durchdacht, nur auf dem Papier.
- [x] Amboss: Lichtsäule und Warnung im Bild statt nur Schatten.
- [x] Steuerung für Handy und Controller geplant. Gebaut wird sie in Etappe 5.

## Danach: weiter mit den Etappen im Spielplan

- [ ] Etappe 2: Gegenstände, Verschmelzen, bröckelnde Inseln, Punkte
- [ ] Etappe 3: Geister
- [ ] Etappe 4: Alle Kombinationen und Bots
- [ ] Etappe 5: Kombi-Buch, Töne, Handy, Controller, Speichern
- [ ] Etappe 6: Veröffentlichen
- [ ] Für später: Brauchen wir mehr als eine Map?

## Noch offen aus Etappe 1

- [ ] Gegnerische Pfeile erscheinen bei 100 ms Verzögerung erst etwa 14 Studs vor dem Schützen. Inzwischen warnt das leuchtende Spannen vorher. Neu bewerten, wenn Tim gegen echte Gegner gespielt hat.
- [x] Über Pfeile springen: gezielt getestet, funktioniert.
- [x] Mit mehr als zwei Spielern testen: drei und vier. Fünf bis acht sind noch offen.

## Ganz zum Schluss

- [ ] Alle Sprünge und Wege der fertigen Map einmal durchtesten, nicht nach jeder Änderung (Tim, 23.12.2026). Dabei besonders: Die orangen Lücken sollen nur mit Sprint zu schaffen sein. Sie wurden zuletzt verbreitert und die Hindernisse vergrößert, beides ist ungetestet.
