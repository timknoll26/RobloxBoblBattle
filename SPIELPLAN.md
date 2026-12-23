# Spielplan: Kombo-Inseln (Arbeitstitel)

> Sammle zwei Waffen ein, sie verschmelzen zu einer neuen, und der Letzte auf den Inseln gewinnt.

> **Hinweis:** Das ist die ursprüngliche Idee. Seit 23.12.2026 gilt: erst ein einfacher Modus ohne Verschmelzen, keine Bots, nur PC. Die Etappen ab 2 sind durch die Pakete in `TODO.md` ersetzt. Bei Widersprüchen gilt `TODO.md`.

Stand: 23.12.2026. Dieser Plan ist für Claude Code geschrieben. Tim entscheidet, Claude Code baut.

## 0. Anweisungen für Claude Code

- Sprich Deutsch mit Tim und erkläre einfach, ohne Fachwörter vorauszusetzen.
- Baue immer nur **eine Etappe** aus Abschnitt 8. Danach stoppen, Tim sagen, was Tim testen soll, und auf das Okay warten.
- Teste jede Etappe selbst im Studio, bevor du sie zeigst, und sag ehrlich, was nicht geht.
- Baue nichts, was nicht im Plan steht. Ideen dürfen vorgeschlagen werden.
- Alle Spielwerte (Zeiten, Reichweiten, Tempo) stehen in einer einzigen Datei `Config`. Die Zahlen hier sind Startwerte und werden beim Spielen angepasst.
- Lies die aktuelle Roblox-Dokumentation nach, statt dich auf dein Gedächtnis zu verlassen, vor allem bei Server Authority.

### Annahmen, die Tim noch ändern kann

| Annahme | Warum | Bis wann ändern |
|---|---|---|
| Plattform ist Roblox | Online-Multiplayer ist schon eingebaut | vor Etappe 1 |
| Ego-Sicht für alle | Fühlt sich dynamischer an als der Blick von oben (Tim) | entschieden |
| Vorbild ist Bopl Battle | Tim schrieb "Bobble Battle" | jederzeit |

## 1. So läuft eine Runde

1. 2 bis 8 Spieler starten verteilt auf den acht äußeren Inseln, hinter Deckung. Bis Etappe 2 hat jeder den Bogen, danach startet man ohne Waffe. Ab Etappe 4 füllen Bots auf 4 Figuren auf.
2. Alle 3 Sekunden erscheint irgendwo ein Gegenstand. Man sammelt ihn durch Drüberlaufen ein.
3. Ein tödlicher Treffer oder ein Sturz, und du bist raus und wirst zum Geist.
4. Manche Runden haben eine Überraschung: Sprungfelder, Turbo-Plattformen oder schmale Brücken. Sie wird vor dem Start angesagt.
5. Ab Etappe 2 bröckeln die Inseln nach 60 Sekunden von außen nach innen weg. Nach spätestens 90 Sekunden ist nur noch die Mitte übrig, die dann langsam schrumpft. Bis dahin endet eine Runde nach 120 Sekunden unentschieden.
6. Der Letzte gewinnt die Runde. Sterben die Letzten gleichzeitig, bekommt niemand einen Punkt. Nach 4 Sekunden geht es weiter.

**Match-Sieg:** 5 Rundensiege bei 2 bis 4 Figuren, 3 Rundensiege bei 5 bis 8. Die Zahl wird beim Matchstart festgelegt.

**Wer dazukommt,** spielt sofort als Geist mit und ist ab der nächsten Runde dabei.

**Wer nicht mitmacht,** stört niemanden: Nach 15 Sekunden ohne Eingabe wird die Figur entfernt und setzt aus, bis wieder eine Taste gedrückt wird.

## 2. Steuerung und Kamera

- **Ego-Sicht für alle.** Wer raus ist, sieht die Arena von schräg oben.
- **Die Inseln liegen auf verschiedenen Höhen.** Man zielt frei, auch nach oben und unten. Pfeile fallen mit der Zeit.
- **Sprint** macht weite Sprünge möglich. In der Luft behält man das Tempo vom Absprung.
- **Rutschen** geht nur aus dem Sprint. Man ist flacher, hohe Pfeile fliegen vorbei, und bergab wird man schneller.

| Aktion | PC (gebaut) | Handy (geplant) | Controller (geplant) |
|---|---|---|---|
| Laufen | WASD | linker Stick | linker Stick |
| Umsehen und Zielen | Maus | rechte Bildhälfte wischen | rechter Stick |
| Sprinten | Umschalt halten | linken Stick ganz nach vorn schieben | L3 |
| Rutschen | C oder Strg beim Sprinten | Knopf, erscheint nur beim Sprinten | B |
| Springen | Leertaste | Knopf | A |
| Spannen | rechte Maustaste halten | Schussknopf halten | L2 halten |
| Schießen | linke Maustaste | Schussknopf loslassen | R2 |
| Nachladen | R, oder leer schießen | von selbst, wenn leer, sonst Tipp auf die Pfeilanzeige | X |
| Schubsen | F | Knopf | R1 |
| Waffe tauschen (Etappe 2) | E | Knopf, erscheint am Gegenstand | Y |

Auf Handy und Controller hilft ein leichtes Einrasten auf Gegner beim Zielen. Das wird in Etappe 5 gebaut und zuerst auf einem echten Gerät getestet.

Schubsen kann man immer, auch ohne Waffe und beim Nachladen (Pause: 1,5 Sekunden). Es tötet nicht, wirft Gegner aber von der Insel. Aus dem Rutschen heraus wirft es weiter.

## 3. Waffen

- Der erste Gegenstand ist sofort eine Waffe.
- Der zweite **verschmilzt automatisch** mit dem ersten. Man hat also immer nur eine Waffe und einen Knopf.
- Jede Waffe hat 3 Benutzungen. **Nachladbare Waffen** behält man und lädt sie beliebig oft nach, das kostet nur Zeit. Alle anderen sind danach weg.
- Eine Kombination ist nur nachladbar, wenn beide Zutaten es sind. Beim Verschmelzen ist sie voll geladen.
- **Glückspfeil:** Beim Nachladen des Bogens liegt mit 12 % Chance ein goldener Pfeil bereit. Er fällt nicht und trifft leichter.
- Wer schon eine Kombination trägt, verschmilzt nicht weiter. Auf Tastendruck tauscht man sie gegen den Gegenstand am Boden.
- Zwei gleiche Gegenstände füllen nur wieder auf 3 auf.
- Beim Verschmelzen steht der Name kurz groß über der Figur, damit alle sehen, was kommt.

### Die sechs Gegenstände

| Gegenstand | Wirkung | Tödlich? | Nachladbar? |
|---|---|---|---|
| **Bogen** | Tödlicher Pfeil, je weiter gespannt, desto schneller | ja | ja, 2 Sekunden |
| **Bombe** | Wird geworfen, explodiert nach 1,5 Sekunden | ja | nein |
| **Enterhaken** | Zieht Gegner zu dir oder dich zu einer Insel | nein | ja, 2 Sekunden |
| **Eis** | Friert 1,5 Sekunden ein, macht den Boden 5 Sekunden glatt | nein | nein |
| **Schrumpfstrahl** | Gegner ist 6 Sekunden klein und fliegt beim Schubsen dreimal so weit | nein | ja, 4 Sekunden |
| **Schwarzes Loch** | Zieht 2,5 Sekunden alles an, auch Schüsse | nur im Kern | nein |

### Die 15 Kombinationen

| Mischung | Name | Wirkung |
|---|---|---|
| Bogen + Bombe | Sprengpfeil | Explodiert beim Aufprall |
| Bogen + Enterhaken | Harpune | Zieht den Getroffenen direkt vor dich und betäubt ihn 0,4 Sekunden, ideal zum Schubsen |
| Bogen + Eis | Frostpfeil | Geht durch mehrere Gegner und friert alle ein |
| Bogen + Schrumpfstrahl | Pfeilregen | Fächer aus 5 winzigen tödlichen Pfeilen, kurze Reichweite |
| Bogen + Schwarzes Loch | Sogpfeil | Tödlicher, langsamer Pfeil, der Gegner in seine Bahn zieht |
| Bombe + Enterhaken | Klebebombe | Haftet am Gegner und explodiert nach 2 Sekunden |
| Bombe + Eis | Frostbombe | Friert alle in großem Umkreis ein |
| Bombe + Schrumpfstrahl | Konfettibombe | Zerplatzt in 5 kleine tödliche Bomben |
| Bombe + Schwarzes Loch | Implosion | Saugt 1 Sekunde alle an, dann Explosion |
| Enterhaken + Eis | Eisbrücke | Baut 5 Sekunden lang eine rutschige Brücke in Zielrichtung |
| Enterhaken + Schrumpfstrahl | Langfinger | Klaut dem Gegner seine Waffe; deine eigene wird ersetzt |
| Enterhaken + Schwarzes Loch | Platztausch | Du und der Getroffene tauscht die Plätze |
| Eis + Schrumpfstrahl | Schneekugel | Gegner rollt 3 Sekunden als kleine Kugel und lässt sich wegschubsen |
| Eis + Schwarzes Loch | Eisstrudel | Glatter Wirbel, der alle nach außen schleudert |
| Schrumpfstrahl + Schwarzes Loch | Wurmloch | Wer hineingerät, kommt klein auf einer anderen Insel heraus |

Nachladbar sind damit Harpune, Pfeilregen und Langfinger. Beim Langfinger spielt das keine Rolle, weil er sich nach dem ersten Treffer selbst ersetzt.

**In der Ego-Sicht durchdacht (nur auf dem Papier, noch nicht gespielt):**

| Kombination | Problem in der Ego-Sicht | Lösung |
|---|---|---|
| Platztausch | Man steht plötzlich woanders und weiß nicht, wo | 0,3 Sekunden Ankündigung mit Farbrand. Die Blickrichtung bleibt, danach 0,5 Sekunden Schutz |
| Wurmloch | Ausgang und Blickrichtung sind unklar | Ausgang ist immer ein Startplatz, der Blick geht zur Mitte |
| Eisstrudel | Mitdrehen der Kamera macht schwindelig | Nur die Figur wird geschleudert, die Kamera dreht nie von selbst |
| Harpune | Ein Ruck, ohne den Angreifer zu sehen | Roter Hinweisbalken wie beim Schubs, dazu ein sichtbares Seil |
| Schneekugel | Rollende Sicht macht schwindelig | Kamera bleibt aufrecht, Schneerand im Bild |
| Klebebombe | Man sieht nicht, dass sie am Rücken klebt | Tickender Rand im Bild und Ton |
| Implosion, Sogpfeil | Man merkt den Sog zu spät | Rand auf der Seite, von der gezogen wird |
| Sprengpfeil, Frostpfeil, Pfeilregen, Frostbombe, Konfettibombe, Eisbrücke, Langfinger | Kein besonderes Problem | Wirkt wie geplant. Der Pfeilregen passt gut zu kurzen Entfernungen |

Allgemein gilt: Die Kamera wird nie gegen den Willen des Spielers gedreht.

Regel für faire Treffer: Jede tödliche Waffe muss man kommen sehen (Flugzeit, Zünder oder Ton). Nichts tötet sofort. Der Schütze kann sich mit Explosionen auch selbst treffen.

## 4. Wenn du raus bist: der Geist

- Du schwebst auf einer Wolke über der Arena und steuerst sie frei.
- Alle 5 Sekunden wirfst du etwas ab. Du wählst zwischen:
  - **Geschenk:** ein zufälliger Gegenstand, den sich jeder nehmen kann.
  - **Amboss:** tödlich. Ein Schatten am Boden reicht in der Ego-Sicht nicht. Deshalb zeigt 1,2 Sekunden vorher eine rote Lichtsäule, wo er landet. Wer darunter steht, sieht zusätzlich einen roten Rand oben im Bild und hört ein Pfeifen.
- Triffst du mit dem Amboss, startest du die nächste Runde mit einer zufälligen Waffe.
- **Fairness:** Leben nur noch zwei Figuren, gibt es keine Ambosse mehr, nur Geschenke. So entscheiden nicht die Toten das Finale.

**Variante zum Ausprobieren in Etappe 3:** Wer mit dem Amboss trifft, **tauscht mit dem Opfer**: Der Geist lebt wieder, das Opfer wird Geist. Diese Variante wird zuerst gebaut. Bitte als Schalter `GhostReward = "StartWeapon"` oder `"Swap"` in `Config` bauen, damit Tim beides testen kann.

## 5. Map

Eine feste Map: eine große Insel in der Mitte (Durchmesser 60 Studs, Höhe 0), acht Startinseln im Kreis (Durchmesser 28 Studs) auf Höhen von 0 bis 20 und sechs kleinere Zwischeninseln. Unten ist nur Himmel, wer fällt, ist raus.

- **Normale Wege:** Trittsteine, Brücken, Rampen, zwei Fähren und zwei Aufzüge. Damit erreicht man jede Insel ohne Sprint.
- **Orange Stege:** Diese vier Sprünge schafft man nur mit Sprint. Es sind Abkürzungen, zwei davon gehen nur bergab.
- **Rutschen:** lange Bahn von der höchsten Insel in die Mitte, eine zweite Rampe, eine Buckelbrücke und Hügel auf der Mittelinsel.
- **Pinke Felder** schleudern nach oben. Mit Anlauf kommt man so auf die beiden Ausgucke.
- **Deckung:** Mauern, Kisten und Säulen. Kein Startplatz sieht einen anderen.

Eine zweite Map kommt erst, wenn die erste Spaß macht.

## 6. Warum man weiterspielt

- **Neugier:** Ein Kombi-Buch zeigt 15 Felder. Eine Kombination wird sichtbar, sobald man sie einmal benutzt hat.
- **Schnell nochmal:** Zwischen zwei Runden liegen nur 4 Sekunden.
- **Nie nur zuschauen:** Tote bleiben als Geist im Spiel.
- **Immer Fortschritt:** Jede Runde gibt Münzen für Hüte, Farben und Wolken. Nur Aussehen, nie stärkere Waffen.
- **Glück mit Entscheidung:** Was erscheint, ist Zufall. Was man daraus mischt, entscheidet man selbst.
- **Keine bezahlten Zufallskisten**, weil viele Kinder Roblox spielen. Man sieht immer, was man kauft.

## 7. Technik

### Einrichtung (macht Tim einmal)

1. Roblox Studio und Claude Code installieren oder aktualisieren.
2. In Studio einen neuen Baseplate-Ort anlegen und **einmal selbst speichern**.
3. In Studio den Assistant öffnen, auf **… > Manage MCP Servers** gehen und **Enable Studio as MCP server** einschalten.
4. Unter **Quick connect** Claude Code einschalten, dann beide Programme neu starten. Ein grünes Zeichen heißt: verbunden.

Claude Code kann dann Skripte schreiben, Testspiele starten, Figuren steuern und Bildschirmfotos machen. Es kann dabei jeden Ort lesen und ändern, den Tims Roblox-Konto öffnen kann. Veröffentlichen muss Tim immer selbst.

Nach jeder fertigen Etappe speichert Tim eine Kopie als Datei (`etappe-1.rbxl` und so weiter).

### Vorgaben für den Code

- **Der Server entscheidet** über Treffer, Tod, Aufheben, Munition und Punkte. Der Client schickt nur Eingaben, nie "ich habe getroffen".
- **Server Authority von Anfang an verwenden** (`Workspace.AuthorityMode = Server`). Grund: Ziehen, Schubsen und Einfrieren müssen für alle gleich aussehen, und ein späterer Umbau wäre teuer. Zu beachten:
  - Spiellogik in ModuleScripts, die Client und Server beide laden, gebunden mit `RunService:BindToSimulation()`.
  - Eingaben über `InputAction`, nicht über `UserInputService.InputBegan`.
  - Zeit mit `time()`, nicht mit `tick()` oder `os.clock()`.
  - In der Simulation kein `Destroy()`. Absicht als Attribut merken und auf dem Server in `PostSimulation` löschen.
  - Keine Roblox-`Tool`-Objekte für Waffen, die werden nicht voll unterstützt.
  - Schüsse in der Simulation erzeugen, damit Client und Server sie zu einem Objekt verbinden.
- **Ausweichplan:** Macht Server Authority in Etappe 1 ernste Probleme, Tim den Grund erklären und auf das normale Modell mit Server-Treffern wechseln, bevor weitere Waffen entstehen.
- **Kombinationen als Daten:** Eine Tabelle mit sortiertem Schlüssel wie `"Bombe+Bogen"` zeigt auf ein Waffenmodul. Neue Waffen dürfen keine Änderung am Rundenablauf brauchen.
- **Gemeinsame Bausteine statt 21 Einzellösungen:** `Projectile`, `Explosion`, `Pull`, `Freeze`, `Shrink`, `Ground`. Waffen setzen sich daraus zusammen.

### Aufbau

```
ReplicatedStorage/
  Config            alle Spielwerte
  Items             die sechs Gegenstände
  Combos            die 15 Kombinationen
  Simulation/       Bewegung, Schubsen, Schüsse, Effekte
  Weapons/          ein Modul je Waffe
ServerScriptService/
  RoundService      Rundenablauf und Punkte
  SpawnService      Gegenstände und Startplätze
  ArenaService      Inseln, Bröckeln, Zurücksetzen
  GhostService      Wolken und Abwürfe
  BotService        Bots
  DataService       Speichern
StarterPlayerScripts/
  Input, Camera, Hud, Effects
```

Rundenzustände: `Warten → Start → Kampf → Bröckeln → Rundenende → (Matchende) → Start`

## 8. Etappen

Jede Etappe ist spielbar. Weiter geht es erst nach Tims Okay.

### Etappe 1: Macht Bewegen und Schießen Spaß?
Map, Kamera, Laufen, Springen, Schubsen, Bogen, Raus-Sein, Runde neu starten. Noch keine Menüs.
- [ ] Zwei Testspieler sehen Schüsse und Treffer gleich, auch mit 100 ms simulierter Verzögerung.
- [ ] Zehn Runden laufen ohne Fehler hintereinander.
- [ ] Tim findet Kamera und Zielen gut. **Sonst hier nachbessern, nicht weiterbauen.**

### Etappe 2: Funktioniert das Verschmelzen?
Bombe und Enterhaken, dazu Sprengpfeil, Harpune und Klebebombe. Gegenstände erscheinen, Inseln bröckeln, Punkte und Match-Sieg.
- [ ] Aufheben, Verschmelzen und Verbrauchen stimmen in jeder Reihenfolge.
- [ ] Nach jeder Runde ist die Arena vollständig zurückgesetzt.
- [ ] Tim hat mit mindestens einem Freund gespielt und will noch eine Runde.

### Etappe 3: Bleibt es für Tote spannend?
Geist, Wolke, Geschenk, Amboss, Schalter für die Tausch-Variante, späteres Dazukommen, Aussetzen ohne Eingabe.
- [ ] Beide Belohnungen sind getestet, und Tim hat sich für eine entschieden.
- [ ] Im Finale zu zweit gibt es keine Ambosse.

### Etappe 4: Mehr Chaos und allein spielbar
Eis, Schrumpfstrahl, Schwarzes Loch und die übrigen 12 Kombinationen, je drei auf einmal. Einfache Bots: laufen, aufheben, zielen, vor Abgründen anhalten.
- [ ] Alle 15 Kombinationen sind einzeln getestet.
- [ ] Ein Match allein gegen drei Bots läuft bis zum Ende.
- [ ] Bei 8 Figuren bleibt es auf dem Handy flüssig.

### Etappe 5: Fertig machen
Kombi-Buch, Münzen, Aussehen, Speichern, Töne, Effekte, kurze Erklärung in der ersten Runde, Handy und Controller.
- [ ] Ein neuer Spieler versteht das Spiel ohne Hilfe.
- [ ] Fortschritt bleibt nach dem Verlassen erhalten.

### Etappe 6: Veröffentlichen
- **Mit Freunden testen (schon ab Etappe 2 möglich):** Man kann bis zu 10 Roblox-Freunde als frühe Tester einladen. Tim und die Freunde brauchen eine Altersprüfung und müssen in passenden Altersgruppen sein.
- **Öffentlich ab 16:** Konto mindestens 2 Tage alt, Altersprüfung, eine Frage zum Inhalt.
- **Auch für Jüngere:** zusätzlich Zwei-Schritt-Anmeldung, voller Fragebogen, zwei Monate Abo oder eine rückzahlbare Gebühr, und 100 Spieler ab 16 innerhalb von 60 Tagen.
- Diese Regeln ändern sich oft, also vor dem Veröffentlichen neu prüfen.

**Vorerst nicht bauen:** Ranglisten, Teams, zweite Map, Shop mit echtem Geld, Charakter-Fähigkeiten.

## 9. Was es Ähnliches gibt

Kurzer Blick auf Roblox und Steam, keine vollständige Suche.

| Spiel | Ähnlich | Anders bei uns |
|---|---|---|
| **Ability Craft** (Roblox, laut Fan-Wiki 13,4 Mio. Besuche) | Kräfte zu Fähigkeiten kombinieren, Arena gegen andere | Dort mischt man im Menü und schaltet Kräfte frei. Bei uns findet man alles mitten im Kampf, und alle starten gleich |
| **Bopl Battle** (Steam) | Verrückte Fähigkeiten, die man zusammen einsetzt, Letzter gewinnt | Dort 2D. Bei uns 3D in der Ego-Sicht, echtes Verschmelzen und Geister |
| **Boomerang Fu** (PC und Konsole) | Ein Treffer genügt, bis zu drei stapelbare Extras | Dort bleibt der Bumerang die Hauptwaffe. Bei uns entstehen ganz neue Waffen |

**Fazit:** Das Kombinieren allein ist nicht neu. Eigenständig wird das Spiel durch die Mischung: finden, sofort verschmelzen, ein Treffer, und Tote, die weiter mitmischen. Die Tausch-Variante aus Abschnitt 4 könnte der stärkste eigene Dreh werden, darum testen wir sie früh.

## 10. Erste Nachricht an Claude Code

```
Lies SPIELPLAN.md komplett. Prüfe, ob du mit Roblox Studio verbunden bist.
Baue dann nur Etappe 1. Teste sie selbst mit zwei Spielern und sag mir
danach in einfachen Worten, was ich ausprobieren soll.
```

## Quellen

- [Roblox Studio mit Claude Code verbinden](https://create.roblox.com/docs/studio/mcp)
- [Server Authority](https://create.roblox.com/docs/projects/server-authority) und [Techniken dazu](https://create.roblox.com/docs/projects/server-authority/techniques)
- [Veröffentlichen für alle Altersgruppen](https://create.roblox.com/docs/production/publishing/kids-and-select)
- [Frühe Tester einladen](https://gamertagmythras.com/blog/roblox/roblox-early-testers-publish-flow) (kein offizieller Artikel)
- [Ability Craft Wiki](https://www.ability--craft.wiki/), [Bopl Battle](https://store.steampowered.com/app/1686940/Bopl_Battle), [Boomerang Fu](https://en.wikipedia.org/wiki/Boomerang_Fu)
