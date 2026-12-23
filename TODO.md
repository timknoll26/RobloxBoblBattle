# ToDo: Umbau zum kleinen Ego-Shooter

Stand: 23.12.2026. **Noch nichts davon ist gebaut.** Weiter geht es erst, wenn Tim „Start" sagt.

Wo diese Datei dem `SPIELPLAN.md` widerspricht, gilt diese Datei.

## Was Tim möchte

- [ ] **Ego-Perspektive:** Der starre Blick von oben fühlt sich nicht dynamisch an. Das Spiel soll eher ein kleiner Ego-Shooter sein.
- [ ] **Dynamischere Map:** verschiedene Höhen und Hindernisse.
- [ ] **Nachladen, wo es Sinn ergibt:** Einen Bogen kann man nachladen, ein Schwarzes Loch nicht.

## Zuerst entscheiden (Tim)

Zu jeder Frage steht ein Vorschlag von Claude. Er ist noch nicht beschlossen.

- [ ] **Nur Ego oder umschaltbar?** Vorschlag: Alle Lebenden spielen in der Ego-Sicht, die Sicht von oben bleibt für Ausgeschiedene und später für Geister. Könnte man im Kampf umschalten, hätte die Sicht von oben einen unfairen Überblick.
- [ ] **Bleibt „ein Treffer genügt"?** Vorschlag: ja, vorerst. Es ist der Kern des Spiels. Nach dem ersten Ego-Test neu bewerten.
- [ ] **Was passiert mit „3 Benutzungen, dann ist die Waffe weg"?** Vorschlag: Nachladbare Waffen behält man, alle anderen sind nach ihren Benutzungen weg.
- [ ] **Wie wird man eine nachladbare Waffe wieder los?** Bisher kann man mit einer Kombination nichts aufheben, bis sie leer ist. Beim Nachladen wird sie nie leer. Vorschlag: Mit einer Taste tauscht man sie gegen einen Gegenstand am Boden.
- [ ] **Begrenzter Vorrat beim Nachladen?** Vorschlag: unbegrenzt, aber Nachladen kostet Zeit und macht angreifbar.

## Schritt 1: Ego-Perspektive

- [ ] Kamera auf Augenhöhe, Maus steuert den Blick, Mauszeiger ist gefangen.
- [ ] Fadenkreuz in der Bildmitte.
- [ ] Laufen in Blickrichtung (WASD), Schubsen in Blickrichtung.
- [ ] Zielen auch nach oben und unten. Bisher fliegen Pfeile immer waagerecht auf fester Höhe.
- [ ] Treffer in 3D prüfen. Bisher zählt nur der Abstand auf der Ebene plus eine einfache Höhenprüfung.
- [ ] Eigene Waffe sichtbar im Bild, der eigene Körper ist ausgeblendet.
- [ ] Gegner bleiben gut erkennbar: kräftige Farbe behalten. Der Bodenring hilft in der Ego-Sicht kaum noch.
- [ ] Hinweis, wenn man von hinten geschubst oder getroffen wird, weil man es nicht mehr sieht.
- [ ] Sicht von oben für Ausgeschiedene behalten.
- [ ] Tempo, Sichtfeld und Sprunghöhe neu abstimmen und in `Config` eintragen.

**Fertig, wenn:** zwei Testspieler auch mit 100 ms Verzögerung dieselben Treffer sehen, zehn Runden ohne Fehler laufen und Tim Zielen und Bewegen gut findet.

## Schritt 2: Map mit Höhen und Hindernissen

- [ ] Inseln auf verschiedenen Höhen. Jede bleibt mit normalem Sprung, Rampe oder Treppe erreichbar.
- [ ] Hindernisse als Deckung: Mauern, Felsen, Kisten, Säulen.
- [ ] Pfeile bleiben an Hindernissen und Inseln hängen. Bisher fliegen sie durch alles hindurch.
- [ ] Arena vergrößern. In der Ego-Sicht wirkt die jetzige klein, und lange freie Schusslinien machen den Start unfair.
- [ ] Startplätze so legen, dass sich zu Rundenbeginn niemand direkt im Schussfeld hat.
- [ ] Startplätze und Sturzgrenze an die neuen Höhen anpassen. Bisher liegt jeder Boden auf Höhe 0.
- [ ] Prüfen, dass man sich nirgends dauerhaft verstecken oder hängen bleiben kann.
- [ ] Ideen, noch nicht beschlossen: Sprungfelder, bewegliche Plattformen, schmale Brücken.

**Fertig, wenn:** man jede Insel erreicht, Deckung wirklich schützt und die Runden nicht zu lang werden.

## Schritt 3: Nachladen

- [ ] Pro Waffe festlegen: nachladbar ja oder nein, Schüsse pro Ladung, Ladezeit. Alles in `Config`.
- [ ] Taste R lädt nach. Ist die Waffe leer, startet das Nachladen beim nächsten Schussversuch von selbst.
- [ ] Beim Nachladen kann man nicht schießen, aber laufen, springen und schubsen.
- [ ] Der Server entscheidet, wann nachgeladen ist.
- [ ] Anzeige für Schüsse und Ladefortschritt.
- [ ] Texte anpassen, zum Beispiel „Keine Pfeile mehr. Schubsen mit Rechtsklick!".

Vorschlag, welche Gegenstände nachladbar sind. Von Tim festgelegt sind nur Bogen und Schwarzes Loch:

| Gegenstand | Nachladbar? | Warum |
|---|---|---|
| Bogen | **ja (von Tim)** | Man legt einen neuen Pfeil ein |
| Schwarzes Loch | **nein (von Tim)** | Einmalige, sehr starke Wirkung |
| Enterhaken | ja | Das Seil wird wieder eingezogen |
| Schrumpfstrahl | ja, langsam | Er lädt sich auf |
| Bombe | nein | Geworfen ist geworfen |
| Eis | nein | Wird verbraucht |

- [ ] Regel für Kombinationen beschließen. Vorschlag: Nachladbar nur, wenn beide Zutaten nachladbar sind, also Harpune und Pfeilregen.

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

## Noch offen aus Etappe 1

- [ ] Gegnerische Pfeile erscheinen bei 100 ms Verzögerung erst etwa 14 Studs vor dem Schützen. In der Ego-Sicht fällt das stärker auf. Ideen: kurzes Spannen vor dem Schuss oder ein langsamerer Pfeil.
- [ ] Über Pfeile springen ist eingebaut, aber nicht gezielt getestet.
- [ ] Mit mehr als zwei Spielern testen.
- [ ] `etappe-1.rbxl` als Sicherung vom alten Stand speichern, **bevor** der Umbau beginnt (macht Tim).
