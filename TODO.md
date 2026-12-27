# ToDo: Vom Prototyp zum Spiel

Stand: 27.12.2026. **Paket 1 bis 3 und das Look-Paket sind gebaut. Tim hat getestet, seine Rückmeldungen kommen als Nächstes dran.** Mit Paket 4 geht es erst nach seinem Okay los.

Fertige Schritte und Testergebnisse stehen in `ERLEDIGT.md`. Wo diese Datei dem `SPIELPLAN.md` widerspricht, gilt diese Datei.

## Neu festgelegt (Tim, 23.12.2026)

- **Einfacher Modus zuerst:** Gegenstände verschmelzen vorerst nicht.
- **Keine Bots.** Man spielt gegen echte Leute.
- **Erst nur PC.** Handy und Controller kommen, wenn alles passt.
- **Kein Deathmatch:** Jeder hat pro Runde nur ein Leben. Wer raus ist, wartet auf die nächste Runde oder geht in die Lobby und sucht ein anderes Match.
- **Eine Runde dauert höchstens 2 Minuten.** In der Verlängerung bricht die Map weg.
- **Ein Match hat etwa 7 Runden.** Punkte gibt es fürs Überleben und fürs Erwischen. Gleichstand auf dem Treppchen wird im Stechen entschieden.
- **Der Plan:** gut aussehen, wirklich spielbar sein, Lust auf mehr machen.

## Als Nächstes: Tims Rückmeldungen (27.12.2026, noch nichts davon gebaut)

**Steuerung**

- [ ] **Bogen:** Rechte Maustaste halten spannt wie bisher. Neu: Beim Loslassen schießt er. Bisher schießt die linke Maustaste.
- [ ] **Nahkampf (Schubsen) auf die linke Maustaste.** Bisher liegt er auf F. Die Tastenhilfe unten im Bild mit ändern.

**Map**

- [ ] **Plattformen zwischen den Inseln größer machen.** Sie sind zu klein, man fällt zu leicht runter.

**Aussehen**

- [ ] **Neuer Look für das ganze Spiel:** Die Grafik passt insgesamt noch nicht. Zuerst den Stil festlegen, danach richtet sich die ganze Map.
  - **Vorlage:** Tims vier Bilder im Ordner `pic/` (aus „Bopl Battle"). Vor dem Bauen ansehen. Sie liegen nur auf Tims PC, weil sie fremdes Eigentum sind und das Repo öffentlich ist.
  - **Das fällt auf den Bildern auf:**
    - gezeichneter Comic-Look mit dünnen dunklen Umrissen und flachen, kräftigen Farben
    - Inseln in runden Formen (Kapseln und Kugeln), knallgrüner Rand aus spitzen Blättern, innen große Steine in Braun und Grau
    - strahlend blauer Himmel mit gemalten, runden Wolken und weißen Würfeln
    - unten Meer, in dem sich alles spiegelt
    - Farbkleckse in den Spielerfarben auf den Inseln
    - Effekte wie gezeichnet: schwarze Rauchwolken, weiße Wirbel, helle Blitze
    - Menü mit dicken Rahmen, runden Feldern und handgeschriebener Schrift
  - Nur den Stil als Vorbild nehmen, keine Figuren, Bilder oder Formen übernehmen.
- [ ] **Pilze:** Sie sehen noch viel zu albern („goofy") aus.

**Fehler**

- [ ] **Fahne:** Die einzelnen Rechtecke hängen beim Wehen nicht zusammen.
- [ ] **Windmühle:** Das Holz und die Flügel daran sind fehlerhaft („buggen").
- [ ] **Siegertreppchen:** Man sieht sich selbst von hinten. Man soll sich von vorne sehen.

## Diese Fragen entscheidet Tim

Claudes Vorschlag steht jeweils dahinter. Ohne andere Antwort wird er gebaut.

1. **Welche Gegenstände gibt es?** *Vorschlag: Zuerst nur der Bogen, bis er sich richtig gut anfühlt. Danach Bombe und Enterhaken zum Aufsammeln, als Extra neben dem Bogen.*
2. **Welcher Stil?** *Gebaut sind bunte, runde Comic-Inseln am Himmel. Tim möchte einen anderen Look (27.12.2026), die Vorlage sind seine Bilder in `pic/`.*
3. **Wie heißt das Spiel?** „Kombo-Inseln" passt ohne Kombinationen nicht mehr. *Vorschlag: vor dem Veröffentlichen drei Namen aussuchen und Freunde fragen.*
4. **Soll man etwas für Robux kaufen können?** *Vorschlag: zuerst nicht. Später höchstens Aussehen, nie Vorteile und keine Zufallskisten.*

## Paket 1: Ein einfacher Modus, der wirklich funktioniert (gebaut)

- [x] Match mit 7 Runden, ein Leben pro Runde.
- [x] **Punkte:** Erwischen (Pfeil oder Schubs) gibt 2, als Letzter überleben gibt 3. Wer Gegner jagt, ist also im Vorteil. Scheiden die Letzten gleichzeitig aus, gibt es keinen Bonus.
- [x] **Verlängerung nach 60 Sekunden:** Teile werden rot und brechen 4 Sekunden später weg, von außen nach innen. Ab 95 Sekunden schrumpft die Mitte, nach 116 Sekunden ist alles weg.
- [x] **Stechen** bei Gleichstand auf Platz 1 bis 3, auf der Mittelinsel. Bei mehr als vier Leuten auf der ganzen Map. Nach drei Versuchen ohne Entscheidung zählt, wer mehr erwischt hat.
- [x] Meldungen, wer wen erwischt hat. Punkte in der Roblox-Spielerliste (Tab).
- [x] Siegertreppchen mit Endstand.
- [x] **Lobby** mit Zielscheiben und Hindernislauf auf Zeit. Hier wartet man auf Mitspieler oder macht Pause.
- [x] „Anderes Match suchen" bringt einen auf den vollsten Server mit freiem Platz.
- [x] Wer 60 Sekunden nichts tut, kommt in die Lobby.
- [x] Mitspielen erst, wenn das Spiel fertig geladen ist. Wer mitten im Match kommt, ist ab der nächsten Runde mit 0 Punkten dabei.
- [ ] „Anderes Match suchen" testen. Das geht erst im veröffentlichten Spiel mit zwei Servern.
- [ ] Mit fünf bis acht Spielern testen (bisher höchstens vier).
- [ ] Pfeile von Gegnern sieht man bei 100 ms Verzögerung erst etwa 14 Studs vor dem Schützen. Neu bewerten, wenn Tim gegen echte Leute gespielt hat.

**Testergebnis (drei automatische Spieler, verkürzte Zeiten, ohne Verzögerung):** Zwei ganze Matches und ein Stechen liefen ohne Fehlermeldung. Punkte, Verlängerung, Treppchen und Lobby-Knopf stimmten. Stürzen im Stechen beide gleichzeitig ab, wird es wiederholt. Treffer hat das Testskript gesetzt, nicht der Bogen. Nicht getestet: volle Zeiten, 100 ms Verzögerung, die Lobby-Pause nach 60 Sekunden ohne Eingabe und der Hindernislauf zu Fuß.

**Fertig, wenn:** Tim mit zwei oder drei Freunden 20 Minuten ohne Störung spielt und jemand „noch eine Runde" sagt. **Erst dann lohnen sich Skins und Ranglisten.**

## Paket 2: Es fühlt sich gut an (gebaut)

- [x] **Treffer spüren:** kurzes Zeichen am Fadenkreuz, kräftiger Ton, Figur zerplatzt in ihrer Farbe.
- [x] **Töne:** Sehne spannen, Schuss, Pfeil fliegt vorbei, Einschlag, Schritte, Sprung, Rutschen, Sprungfeld, Sturz. Schritte und Schüsse hört man aus der richtigen Richtung.
- [x] Musik in der Pause, im Kampf leise. In der Verlängerung kommt ein schnelleres Stück.
- [x] **Rutschgefühl (Tims Idee):** ganz leichte Windspuren im Bild und das Sichtfeld (FOV) leicht herauszoomen. Normal 75, Sprint 84, Rutschen 93. Eigene Beine im Bild möchte Tim nicht.
- [x] Leichtes Wippen beim Laufen, kleiner Ruck beim Landen und Schießen. Abschaltbar über `Config.Feel.Shake`, der Knopf dafür kommt mit den Einstellungen.
- [x] Bogen schwingt beim Umsehen leicht nach, Nachladen ist als Bewegung zu sehen.
- [x] Gegner bewegen sich sichtbar passend: laufen, springen, rutschen, spannen.
- [x] Ansagen für besondere Momente: Doppeltreffer, weiter Schuss, Treffer in der Luft, Serie.
- [x] Nach dem Ausscheiden kurz zeigen, wer es war und woher der Schuss kam.

**Testergebnis:** Zwei automatische Spieler haben sich mit echten Pfeilen beschossen. Treffer, Trefferzeichen, Countdown, Blick zum Schützen und die Töne lösten richtig aus, ohne neue Fehler. Rutschen allein mit Tasten geprüft. **Nicht geprüft:** wie die Töne klingen und ob die Lautstärken zueinander passen (Claude kann nicht hören), die Ansagen für besondere Treffer, und das meiste mit 100 ms Verzögerung.

## Paket 3: Es sieht richtig gut aus (gebaut)

- [x] Alle Inseln im neuen Stil. Die Musterinsel zum Vorzeigen entfiel, weil Tim das ganze Paket auf einmal wollte.
- [x] Inseln mit weichem Grasrand, rundem Fels, Wurzeln, Halmen und Blumen.
- [x] Mauern aus Steinen, Kisten mit Rahmen, Säulen mit Efeu. Die Trefferflächen sind weiter die einfachen Teile, die Verzierung steht nur wenig über.
- [x] **Wahrzeichen je Startinsel:** Baum, Windmühle, Wasserfall, Pilz, Kirschbaum, Kristall, Leuchtturm, Tanne. Stamm und Turm halten Pfeile auf, Laub, Pilzhut und Flügel nicht.
- [x] Himmel mit Wolken und fernen Inseln, warmes Licht, weiche Schatten.
- [x] Bewegung: Fahnen, Blätter, Vögel, Windmühle, Wasserfall.
- [x] Bogen und Pfeile mit Spitze, Federn, Griff und Unterarm.
- [x] **Figur:** eigene Figur für alle gleich, mit großen Augen, Stirnband, Gürtel und Köcher in der Spielerfarbe. So erkennt man Gegner sofort. Eigene Roblox-Avatare kämen höchstens später.
- [x] Anzeige in einem Stil: dunkle runde Felder, Uhr und Köpfe als Symbole, Pfeile als Bildchen, Tasten als Kärtchen.
- [x] Fällt der PC zweimal nacheinander unter 45 Bilder pro Sekunde, verschwinden Halme, Blumen, Wurzeln und Blätter von allein.
- [ ] Auf einem schwachen PC testen. Bisher nur auf Tims PC gemessen, in der Lobby: 60 Bilder pro Sekunde mit viel Luft.

**Testergebnis:** Zwei automatische Spieler, 100 ms Verzögerung, ein ganzes Match mit verkürzten Zeiten: Start, Verlängerung, Wegbrechen und Treppchen liefen ohne neue Fehler. Die Verzierung wird mit rot, schrumpft, fällt und ist nach dem Zurücksetzen wieder da. Die Rutschhaltung der Gegner stimmt. **Nicht geprüft:** das Treppchen im neuen Aussehen und fünf bis acht Spieler.

## Look-Paket (Tim, 27.12.2026, gebaut)

- [x] **Procedural Noise:** Texturen, Wolken und die Verteilung von Halmen und Blumen sind aus Rauschen berechnet.
- [x] **Normal Maps und Roughness:** Gras, Stein, Holz, Erde, Laub und Wasser haben Tiefe und eigenen Glanz.
- [x] **Ambient Occlusion:** Ritzen sind in den Texturen dunkler, unter Kisten und Mauern liegt ein weicher Schatten.
- [x] **HDRI Sky:** eigener Himmel mit Wolkenmeer, passend zur Sonne. Intern mit hohem Farbumfang gerechnet, Roblox speichert nur normale Bilder.
- [x] **Soft Shadows:** Schatten werden mit dem Abstand weicher.
- [x] **Planar Reflection:** Teich an der Lobby und Wasser um das Treppchen, beide spiegeln auch Figuren.
- [x] **Subsurface Scattering (nachgemacht):** Laub, Blüten und Stoff leuchten vor der Sonne.
- [x] **Particles:** Pollen, Blätter, Gischt, Staub beim Laufen und Landen, Funken beim Einschlag.
- [x] **Volumetric Light:** Lichtstrahlen unter Bäumen und über der Arena, dazu Sonnenstrahlen.
- [x] **Motion Blur:** nur bei schnellen Drehungen und beim Hochfliegen, nie beim Spannen.
- [x] **Color Grade:** eigene Farbstimmung für Kampf, Verlängerung, Siegerehrung und Ausgeschiedene.
- [ ] Staub und Funken im echten Spiel ansehen.
- [ ] Bildrate im großen Fenster und auf einem schwachen PC messen.

Stärken und Schalter stehen in `Config.Look`, zum Beispiel `MotionBlur.On`.

**Testergebnis:** Zwei automatische Spieler, verkürzte Zeiten, ohne Verzögerung, jeweils eine ganze Runde mit Verlängerung und Siegerehrung: keine Skriptfehler. Verzierung, Strahlen und Bodenschatten brechen mit weg und kommen wieder. Farbstimmung und Unschärfe schalten richtig um. Bei zu wenig Bildern pro Sekunde gehen Teilchen, Strahlen und Spiegelbilder von allein aus. Auf Tims PC 60 Bilder pro Sekunde bei höchster Grafikstufe, aber nur in einem kleinen Fenster (932 × 345).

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
- [ ] Weitere Modi: Teams, 1 gegen 1. Geister für Ausgeschiedene
- [ ] Zweite Map, private Server, Armbrust
- [ ] Doppelsprung, an Kanten hochziehen, Ausweichschritt

## Das kann Tim jetzt schon testen

- [ ] Gefällt das neue Licht mit Texturen und Himmel? Ist die Unschärfe beim Drehen angenehm oder störend?
- [ ] Gefällt der neue Stil, und sieht man Gegner vor den bunten Inseln schnell genug?
- [ ] Klingen die Töne gut, und ist etwas zu laut oder zu leise? Alle Werte stehen in `Config.Sounds` und `Config.Music`.
- [ ] Ist das Wippen und Federn der Kamera angenehm oder zu viel?
- [x] Maustempo: 0,33, aus Tims Bereich zwischen 0,27 und 0,40.
- [ ] Sind 7 Runden, 2 Punkte fürs Erwischen und 3 fürs Überleben passend?
- [ ] Kommt die Verlängerung nach 60 Sekunden zur richtigen Zeit?
- [ ] Mit echter Maus zielen. In den Tests drehte ein Skript den Blick.
- [ ] Fühlen sich Sprint, Rutschen mit der tiefen Kamera und die orangen Sprünge gut an?
- [ ] Ist die Map jetzt groß genug, oder für zwei Spieler sogar zu groß?
- [ ] Passt die Ladezeit von 2 Sekunden?
- [ ] Soll ein Treffer weiter genügen?
- [ ] `etappe-1.rbxl` vom alten Stand speichern, falls gewünscht. Der alte Code liegt in Git unter `etappe-1`.

## Ganz zum Schluss

- [ ] Prüfen, dass man sich nirgends dauerhaft verstecken oder hängen bleiben kann.
- [ ] Alle Sprünge und Wege der fertigen Map einmal durchtesten, nicht nach jeder Änderung (Tim, 23.12.2026). Dabei besonders: Die orangen Lücken sollen nur mit Sprint zu schaffen sein. Sie wurden zuletzt verbreitert und die Hindernisse vergrößert, beides ist ungetestet.
