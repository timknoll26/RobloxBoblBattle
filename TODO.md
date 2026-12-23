# ToDo: Umbau zum kleinen Ego-Shooter

Stand: 23.12.2026. **Schritt 1 ist gebaut und getestet.** Tim findet Spannen und Pfeiltempo gut. Das Maustempo wurde noch einmal stark gesenkt, dazu fehlt sein Urteil. Danach kommt Schritt 2.

Wo diese Datei dem `SPIELPLAN.md` widerspricht, gilt diese Datei.

## Was Tim möchte

- [x] **Ego-Perspektive:** Der starre Blick von oben fühlt sich nicht dynamisch an. Das Spiel soll eher ein kleiner Ego-Shooter sein.
- [ ] **Dynamischere Map:** verschiedene Höhen und Hindernisse.
- [ ] **Spannenderes Movement:** zum Beispiel Sprint und Slide. Siehe eigener Abschnitt unten.
- [ ] **Nachladen, wo es Sinn ergibt:** Einen Bogen kann man nachladen, ein Schwarzes Loch nicht.

## Entschieden (Tim, 23.12.2026)

- **Alle spielen in der Ego-Sicht.** Es gibt kein Umschalten auf die Sicht von oben.
- **Ein Treffer genügt**, erst einmal. Nach dem ersten Ego-Test neu bewerten.
- **Nachladbare Waffen behält man.** Alle anderen sind nach ihren Benutzungen weg.
- **Der Vorrat ist unbegrenzt.** Nachladen kostet nur Zeit.

## Von Claude entschieden (23.12.2026)

Tims Auftrag: Bei offenen Fragen gilt die Antwort, die mehr Spaß macht und etwas Zufall hineinbringt. Tim kann alles davon ändern. **Bis auf den ersten Punkt ist davon noch nichts gebaut.**

- **Ausgeschiedene** sehen bis zur nächsten Runde alles von oben, ab Etappe 3 spielen sie als Geist weiter.
- **Eine feste Map genügt (Tim, 23.12.2026).** Die Zufalls-Map ist gestrichen.
- **Runden-Überraschung (Schritt 2):** Manche Runden haben eine zufällige Besonderheit, zum Beispiel Sprungfelder oder bewegliche Plattformen. Sie wird vor dem Start angesagt.
- **Glückspfeil (Schritt 3):** Beim Nachladen kommt selten ein besonderer Pfeil. Alle haben dieselbe Chance, und man sieht ihn am Bogen.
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
- [ ] Tims Urteil zum Maustempo. 40 % waren viel zu schnell, jetzt sind es 12 %.

**Nachbesserung nach Tims erstem Test (23.12.2026):**

- [x] Bogen mit der rechten Maustaste spannen, mit der linken schießen. Beim Spannen läuft man langsamer, und die Sehne bewegt sich mit. Schubsen liegt jetzt auf F.
- [x] Je weiter gespannt, desto schneller und weiter fliegt der Pfeil (Tempo 45 bis 170, vorher immer 70). Pfeile fallen jetzt mit der Zeit.
- [x] Gegner sehen einen leuchtenden Pfeil, wenn jemand spannt.
- [x] Maus erst auf 40 %, dann auf 12 % verlangsamt (`Camera.MouseSpeed`). Der Regler im Roblox-Menü wirkt zusätzlich.
- [x] Bogen weiter rechts im Bild.
- [x] Zwei-Spieler-Test mit etwa 100 ms: 4 Runden ohne Fehler, 3 Pfeiltreffer, 1 Schubs-Sturz, von beiden gleich gesehen. Zweimal zeigte der Schütze einen Pfeil, der nicht zählte, weil er im selben Moment selbst ausschied.
- Idee: Armbrust als eigene Waffe für später. Immer volle Kraft, aber langsames Spannen.

- [ ] Mit echter Maus testen. Im Test wurde der Blick per Skript gedreht.
- [ ] Neu bewerten, ob ein Treffer genügen soll.

## Schritt 2: Map mit Höhen und Hindernissen

- [ ] Inseln auf verschiedenen Höhen. Jede bleibt mit normalem Sprung, Rampe oder Treppe erreichbar.
- [ ] Hindernisse als Deckung: Mauern, Felsen, Kisten, Säulen.
- [x] Pfeile bleiben in Inseln stecken. Für Hindernisse gilt das automatisch, wenn sie im Ordner `Arena` liegen.
- [ ] Arena vergrößern. In der Ego-Sicht wirkt die jetzige klein, und lange freie Schusslinien machen den Start unfair.
- [ ] Startplätze so legen, dass sich zu Rundenbeginn niemand direkt im Schussfeld hat.
- [ ] Startplätze und Sturzgrenze an die neuen Höhen anpassen. Bisher liegt jeder Boden auf Höhe 0.
- [ ] Prüfen, dass man sich nirgends dauerhaft verstecken oder hängen bleiben kann.
- [ ] Runden-Überraschungen: Sprungfelder, bewegliche Plattformen, schmale Brücken.

**Fertig, wenn:** man jede Insel erreicht, Deckung wirklich schützt und die Runden nicht zu lang werden.

## Movement: Sprint, Slide und mehr

Tims Wunsch vom 23.12.2026: Es soll Dinge geben, die das Bewegen spannender machen. **Noch nichts davon ist gebaut.** Ob zuerst das Movement oder die Map kommt, ist Tim egal. Vorschlag: nach der Map aus Schritt 2, weil Rutschen und Sprinten erst mit Höhen und Deckung richtig zur Geltung kommen.

- [ ] **Sprint** (von Tim): schneller laufen. Beim Spannen des Bogens geht er nicht.
- [ ] **Slide** (von Tim): aus dem Sprint heraus rutschen.
- [ ] Beides auf Server und Client gleich berechnen, wie den Schubs, und mit 100 ms Verzögerung testen.
- [ ] Prüfen, ob die Lücken zwischen den Inseln mit Sprint noch spannend sind.

Vorschläge für die Details, noch nicht mit Tim besprochen:

- Sprint auf Umschalt, Slide auf Strg oder C.
- Beim Slide ist man flacher, sodass hohe Pfeile vorbeifliegen. Danach kurze Pause, damit niemand dauernd rutscht.
- Schubs aus dem Slide wirft Gegner weiter.
- Weitere Ideen: Doppelsprung, an Kanten hochziehen, kurzer Ausweichschritt.

## Schritt 3: Nachladen

- [ ] Pro Waffe festlegen: nachladbar ja oder nein, Schüsse pro Ladung, Ladezeit. Alles in `Config`.
- [ ] Taste R lädt nach, beliebig oft. Ist die Waffe leer, startet das Nachladen beim nächsten Schussversuch von selbst.
- [ ] Beim Nachladen kann man nicht schießen, aber laufen, springen und schubsen.
- [ ] Der Server entscheidet, wann nachgeladen ist.
- [ ] Anzeige für Schüsse und Ladefortschritt.
- [ ] Texte anpassen, zum Beispiel „Keine Pfeile mehr. Schubsen mit F!".

Vorschlag, welche Gegenstände nachladbar sind. Von Tim festgelegt sind nur Bogen und Schwarzes Loch:

| Gegenstand | Nachladbar? | Warum |
|---|---|---|
| Bogen | **ja (von Tim)** | Man legt einen neuen Pfeil ein |
| Schwarzes Loch | **nein (von Tim)** | Einmalige, sehr starke Wirkung |
| Enterhaken | ja | Das Seil wird wieder eingezogen |
| Schrumpfstrahl | ja, langsam | Er lädt sich auf |
| Bombe | nein | Geworfen ist geworfen |
| Eis | nein | Wird verbraucht |

- [ ] Glückspfeil einbauen.
- [ ] Regel für Kombinationen: Nachladbar nur, wenn beide Zutaten nachladbar sind, also Harpune und Pfeilregen.

## Schritt 4: Spielplan anpassen

- [ ] `SPIELPLAN.md` nach Tims Entscheidungen überarbeiten: Abschnitte 2 (Kamera, gleiche Höhe, waagerechte Schüsse), 3 (Benutzungen und Aufheben) und 5 (Map).
- [ ] Alle 15 Kombinationen einmal in der Ego-Sicht durchdenken. Platztausch, Wurmloch und Eisstrudel können dort verwirren.
- [ ] Geist und Amboss prüfen: Der Schatten am Boden ist in der Ego-Sicht schwerer zu sehen.
- [ ] Steuerung für Handy und Controller neu planen. „Rechten Stick loslassen zum Schießen" passt nicht zur Ego-Sicht.

## Danach: weiter mit den Etappen im Spielplan

- [ ] Etappe 2: Gegenstände, Verschmelzen, bröckelnde Inseln, Punkte
- [ ] Etappe 3: Geister
- [ ] Etappe 4: Alle Kombinationen und Bots
- [ ] Etappe 5: Kombi-Buch, Töne, Handy, Controller, Speichern
- [ ] Etappe 6: Veröffentlichen
- [ ] Für später: Brauchen wir mehr als eine Map?

## Noch offen aus Etappe 1

- [ ] Gegnerische Pfeile erscheinen bei 100 ms Verzögerung erst etwa 14 Studs vor dem Schützen. In der Ego-Sicht fällt das stärker auf. Ideen: kurzes Spannen vor dem Schuss oder ein langsamerer Pfeil.
- [ ] Über Pfeile springen ist eingebaut, aber nicht gezielt getestet.
- [ ] Mit mehr als zwei Spielern testen.
- [ ] `etappe-1.rbxl` als Sicherung vom alten Stand speichern, **bevor** der Umbau beginnt (macht Tim).
