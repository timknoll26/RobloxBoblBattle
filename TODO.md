# ToDo: Vom Prototyp zum Spiel

Stand: 23.12.2026. **Dieser Plan ist ein Entwurf. Tim schaut erst drüber, vorher wird nichts davon gebaut.**

Fertige Schritte und Testergebnisse stehen in `ERLEDIGT.md`. Wo diese Datei dem `SPIELPLAN.md` widerspricht, gilt diese Datei.

## Neu festgelegt (Tim, 23.12.2026)

- **Einfacher Modus zuerst:** Gegenstände verschmelzen vorerst nicht.
- **Keine Bots.** Man spielt gegen echte Leute.
- **Erst nur PC.** Handy und Controller kommen, wenn alles passt.
- **Der Plan:** gut aussehen, wirklich spielbar sein, Lust auf mehr machen.

## Diese Fragen entscheidet Tim

Claudes Vorschlag steht jeweils dahinter. Ohne andere Antwort wird er gebaut.

1. **Was passiert nach einem Treffer?** Bisher ist man für die ganze Runde raus und schaut bis zu 2 Minuten zu. *Vorschlag: „Punktejagd". Nach 3 Sekunden ist man wieder da, und wer nach 4 Minuten die meisten Punkte hat, gewinnt.* So wartet niemand, und wer dazukommt, spielt sofort mit. Geister und bröckelnde Inseln braucht man dann nicht. „Der Letzte gewinnt" könnte später ein zweiter Modus werden.
2. **Welche Gegenstände gibt es?** *Vorschlag: Zuerst nur der Bogen, bis er sich richtig gut anfühlt. Danach Bombe und Enterhaken zum Aufsammeln, als Extra neben dem Bogen.*
3. **Welcher Stil?** *Vorschlag: bunte, runde Comic-Inseln am Himmel mit klaren Farben. Das passt zur jetzigen Map, und Gegner bleiben gut sichtbar.*
4. **Wie heißt das Spiel?** „Kombo-Inseln" passt ohne Kombinationen nicht mehr. *Vorschlag: vor dem Veröffentlichen drei Namen aussuchen und Freunde fragen.*
5. **Soll man etwas für Robux kaufen können?** *Vorschlag: zuerst nicht. Später höchstens Aussehen, nie Vorteile und keine Zufallskisten.*

## Paket 1: Ein einfacher Modus, der wirklich funktioniert

- [ ] Punktejagd bauen (falls Tim Ja sagt): Treffer gibt 1 Punkt. Wer jemanden hinunterschubst, bekommt auch 1 Punkt. Allein herunterfallen kostet 1 Punkt.
- [ ] Beim Wiederkommen an einem Platz ohne Gegner in der Nähe erscheinen, mit 2 Sekunden Schutz. Der Schutz endet, sobald man schießt.
- [ ] Punktestand und Restzeit oben im Bild, ganze Tabelle auf Tab.
- [ ] Meldungen, wer wen erwischt hat, und wie („Pfeil", „Schubs", „Absturz").
- [ ] Ende des Spiels: die besten drei auf einem Podest, die eigenen Werte, nach 10 Sekunden die nächste Runde.
- [ ] **Allein auf dem Server:** Zielscheiben und ein Hindernislauf auf Zeit. Das ersetzt die Bots und überbrückt das Warten. Sobald jemand dazukommt, geht das Spiel los.
- [ ] Wer 60 Sekunden nichts tut, setzt aus und zählt nicht mehr als Mitspieler.
- [ ] Erst mitspielen, wenn das Spiel beim Spieler fertig geladen ist.
- [ ] Verlassen und Dazukommen mitten im Spiel macht nichts kaputt.
- [ ] Mit fünf bis acht Spielern testen (bisher höchstens vier).
- [ ] Pfeile von Gegnern sieht man bei 100 ms Verzögerung erst etwa 14 Studs vor dem Schützen. Neu bewerten, wenn Tim gegen echte Leute gespielt hat.

**Fertig, wenn:** Tim mit zwei oder drei Freunden 20 Minuten ohne Störung spielt und jemand „noch eine Runde" sagt. **Erst dann lohnen sich Skins und Ranglisten.**

## Paket 2: Es fühlt sich gut an

- [ ] **Treffer spüren:** kurzes Zeichen am Fadenkreuz, kräftiger Ton, Figur zerplatzt in ihrer Farbe.
- [ ] **Töne:** Sehne spannen, Schuss, Pfeil fliegt vorbei, Einschlag, Schritte, Sprung, Rutschen, Sprungfeld, Sturz. Schritte und Schüsse hört man aus der richtigen Richtung.
- [ ] Musik in der Pause, im Kampf leise. In der letzten Minute wird sie schneller.
- [ ] **Rutschgefühl (Tims Idee):** ganz leichte Windspuren im Bild und das Sichtfeld (FOV) leicht herauszoomen. Bisher gilt beim Rutschen dasselbe Sichtfeld wie beim Sprint (84 statt 75). Eigene Beine im Bild möchte Tim nicht.
- [ ] Leichtes Wippen beim Laufen, kleiner Ruck beim Landen und Schießen. Abschaltbar, weil manchen davon schwindelig wird.
- [ ] Bogen schwingt beim Umsehen leicht nach, Nachladen ist als Bewegung zu sehen.
- [ ] Gegner bewegen sich sichtbar passend: laufen, springen, rutschen, spannen.
- [ ] Ansagen für besondere Momente: Doppeltreffer, weiter Schuss, Treffer in der Luft, Serie.
- [ ] Nach dem Ausscheiden kurz zeigen, wer es war und woher der Schuss kam.

## Paket 3: Es sieht richtig gut aus

- [ ] **Eine Insel als Muster** im neuen Stil bauen. Tim schaut sie an, dann erst kommt der Rest dran.
- [ ] Inseln mit runden Kanten, Gras, Felsen und hängenden Wurzeln statt glatter Scheiben.
- [ ] Mauern, Kisten und Säulen durch schöne Modelle ersetzen. Die Trefferflächen bleiben einfach, damit Deckung fair ist.
- [ ] Jede Insel bekommt ein Merkmal, etwa einen Baum, eine Windmühle oder einen Wasserfall. So findet man sich zurecht.
- [ ] Himmel mit Wolken und fernen Inseln, dazu warmes Licht und weiche Schatten.
- [ ] Bewegung in der Welt: Fahnen, Blätter, Vögel.
- [ ] Bogen und Pfeile als richtige Modelle.
- [ ] Figuren: eigener Roblox-Avatar oder eine eigene Figur? An einem Muster ausprobieren. Wichtig ist, dass man Gegner sofort erkennt und alle gleich große Trefferflächen haben.
- [ ] Anzeige und Menüs in einem Stil: eine Schrift, wenige Farben, kleine Symbole statt langer Texte.
- [ ] Bleibt auch auf schwachen PCs flüssig, Ziel 60 Bilder pro Sekunde.

## Paket 4: Der erste Eindruck

- [ ] Hauptmenü mit „Spielen", „Aussehen", „Einstellungen". Man ist mit einem Klick im Spiel.
- [ ] **Einstellungen:** Maustempo, Sichtfeld, Lautstärke, Wackeln an oder aus, Tastenbelegung. 0,33 passt für Tims Maus, für andere vielleicht nicht.
- [ ] Kurze Erklärung beim ersten Mal, höchstens eine Minute und direkt beim Spielen: laufen, sprinten, rutschen, schießen, schubsen.
- [ ] Die Tastenhilfe unten verschwindet, sobald man sie nicht mehr braucht.
- [ ] Gleich nach der ersten Runde gibt es eine Belohnung und einen Blick auf das, was man freispielen kann.
- [ ] Freunde einladen und zusammen auf denselben Server kommen.

## Paket 5: Gründe wiederzukommen

Regel: **Alles Freigespielte ändert nur das Aussehen.** Neue Spieler haben dieselben Chancen wie alte.

- [ ] **Speichern:** Punkte, Münzen, Skins und Einstellungen bleiben nach dem Verlassen erhalten. Das kommt zuerst, alles andere hier baut darauf auf.
- [ ] **Level:** Jede Runde gibt Erfahrung, auch wenn man verliert. Die ersten Level gehen schnell. Das Level steht neben dem Namen.
- [ ] **Münzen** für Treffer, Siege und Mitspielen.
- [ ] **Skins zum Freispielen:** Bögen, Pfeilspuren, Treffereffekte, Figurenfarben, Siegestänze. Zum Start etwa 15 Stück, lieber wenige gute.
  - manche über das Level
  - manche für Münzen, der Preis ist immer sichtbar
  - die besten nur durch Können, zum Beispiel „50 Treffer in der Luft"
- [ ] Vorschau: Skins vor dem Freispielen ansehen und drehen.
- [ ] **Ranglisten:** Roblox zeigt in der Spielerliste „Freunde" und „Weltweit" schon fertig an. Dafür zählt ein Wert, Vorschlag: Siege. Das geht erst, wenn das Spiel veröffentlicht ist, und Tim muss es einmal einschalten.
- [ ] Wochen-Rangliste auf einer Tafel in der Map. Sie beginnt jede Woche neu, damit auch Neue eine Chance haben.
- [ ] Bestzeiten für den Hindernislauf. Damit hat man auch allein ein Ziel.
- [ ] **Drei Tagesaufgaben,** zum Beispiel „5 Gegner hinunterschubsen". Wer einen Tag auslässt, verliert nichts.
- [ ] Abzeichen (Roblox-Badges) für besondere Momente: erster Sieg, 100 Treffer.
- [ ] Statistik zu sich selbst: Trefferquote, weitester Schuss, längste Serie.
- [ ] Siegesserie, sichtbar für alle. Wer sie beendet, bekommt Extra-Münzen.

## Paket 6: Veröffentlichen (nur PC)

- [ ] **Vorher:** Test mit 5 bis 10 Freunden. Zuschauen, ohne zu helfen, und notieren, wo sie hängen bleiben.
- [ ] Name, Symbol, Vorschaubilder und ein kurzes Video. Daran entscheiden Leute, ob sie klicken.
- [ ] Im Creator Hub nur PC als Gerät erlauben.
- [ ] Altersangaben ausfüllen. Ab 16 Jahren geht es kostenlos, Tim braucht dafür eine Altersprüfung.
- [ ] Für Jüngere verlangt Roblox mehr: Zwei-Schritt-Anmeldung, eine rückzahlbare Gebühr oder zwei Monate Abo und 100 aktive Spieler ab 16 in 60 Tagen. Viele Roblox-Spieler sind jünger, das lohnt sich also. Regeln vorher neu prüfen.
- [ ] Messen, wo Neue aufhören: Erklärung geschafft, erster Treffer, erste Runde zu Ende, zweite Runde gestartet.
- [ ] **Leere Server sind die größte Gefahr,** weil es keine Bots gibt. Darum acht Plätze pro Server, ab zwei Spielern starten und feste Spielzeiten mit Freunden ankündigen.
- [ ] Alle zwei bis vier Wochen etwas Neues, etwa ein Skin oder ein Gegenstand.

## Später, wenn das alles passt

- [ ] Bombe und Enterhaken, danach Eis, Schrumpfstrahl und Schwarzes Loch
- [ ] Verschmelzen (die 15 Kombinationen stehen im `SPIELPLAN.md`)
- [ ] Handy und Controller
- [ ] Weitere Modi: „Der Letzte gewinnt" mit Geistern, Teams, 1 gegen 1
- [ ] Zweite Map, private Server, Armbrust
- [ ] Doppelsprung, an Kanten hochziehen, Ausweichschritt

## Das kann Tim jetzt schon testen

- [x] Maustempo: 0,33, aus Tims Bereich zwischen 0,27 und 0,40.
- [ ] Mit echter Maus zielen. In den Tests drehte ein Skript den Blick.
- [ ] Fühlen sich Sprint, Rutschen mit der tiefen Kamera und die orangen Sprünge gut an?
- [ ] Ist die Map jetzt groß genug, oder für zwei Spieler sogar zu groß?
- [ ] Passt die Ladezeit von 2 Sekunden?
- [ ] Soll ein Treffer weiter genügen?
- [ ] `etappe-1.rbxl` vom alten Stand speichern, falls gewünscht. Der alte Code liegt in Git unter `etappe-1`.

## Ganz zum Schluss

- [ ] Prüfen, dass man sich nirgends dauerhaft verstecken oder hängen bleiben kann.
- [ ] Alle Sprünge und Wege der fertigen Map einmal durchtesten, nicht nach jeder Änderung (Tim, 23.12.2026). Dabei besonders: Die orangen Lücken sollen nur mit Sprint zu schaffen sein. Sie wurden zuletzt verbreitert und die Hindernisse vergrößert, beides ist ungetestet.
