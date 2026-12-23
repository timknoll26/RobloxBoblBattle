# Kontext: Wiedereinstieg ins Projekt

Stand: 23.12.2026. Diese Datei ist für Tim und für Claude Code.

## In einem Satz

„Kombo-Inseln" (Arbeitstitel) ist ein Ego-Shooter in Roblox für 2 bis 8 Spieler auf schwebenden Inseln, mit Bogen, Schubsen, Sprint und Rutschen. Das Verschmelzen von Waffen ist auf später verschoben.

## Wo wir stehen

- **Spielbar:** Lobby, Match mit 7 Runden und Punkten, Verlängerung mit wegbrechender Map, Stechen und Siegertreppchen. Dazu Ego-Sicht, Sprint, Rutschen, Schubsen und Bogen mit Nachladen.
- **Tims Urteil zur alten Fassung:** Der starre Blick von oben fühlt sich nicht dynamisch an. Das Spiel soll eher ein kleiner Ego-Shooter werden, mit Höhen, Hindernissen und Nachladen.
- **Entschieden:** Alle spielen in der Ego-Sicht, ein Treffer genügt erst einmal, nachladbare Waffen behält man, der Vorrat ist unbegrenzt.
- **Schritt 1 bis 4 und das Movement sind gebaut** und mit automatischen Spielern getestet.
- **Offene Fragen** entscheidet Claude so, dass es mehr Spaß macht und etwas Zufall hineinkommt (Tims Auftrag). Die bisherigen Entscheidungen stehen in `ERLEDIGT.md`.
- **Tims Urteil zur Ego-Sicht:** Spannen und Pfeiltempo sind gut. Die Maus war viel zu schnell, weil die Bremse bis 23.12.2026 nie wirkte. Jetzt steht sie auf 0,33, das fand Tim gut.
- **Neu festgelegt (Tim, 23.12.2026):** erst ein einfacher Modus ohne Verschmelzen, keine Bots, nur PC.
- **Nächster Schritt:** Tim testet Paket 1 bis 3. Paket 4 (`TODO.md`) erst nach seinem Okay.
- **Alter Stand:** Der Code mit der Sicht von oben liegt in Git unter `etappe-1`.

## So steigst du wieder ein

1. Roblox Studio öffnen und den Ort „Battle" laden (in älteren Notizen „Kampf").
2. In Studio im Assistant prüfen, ob der MCP-Server eingeschaltet ist.
3. Claude Code im Projektordner starten und schreiben:

```
Lies KONTEXT.md, TODO.md und SPIELPLAN.md. Prüfe, ob du mit Roblox Studio
verbunden bist und ob der Code dort zum Repo passt. Sag mir dann, was als
Nächstes ansteht. Baue noch nichts, bis ich "Start" sage.
```

## Welche Datei wofür

- `KONTEXT.md`: diese Übersicht
- `TODO.md`: was als Nächstes kommt. Geht bei Widersprüchen vor.
- `ERLEDIGT.md`: was schon gebaut ist, mit Testergebnissen und alten Entscheidungen
- `SPIELPLAN.md`: die ursprüngliche Spielidee mit allen Waffen und Etappen
- `src/`: Kopie aller Skripte aus Studio

## Regeln der Zusammenarbeit

- Deutsch und einfach erklären. Tim entscheidet, Claude baut.
- Immer nur einen Schritt bauen, selbst testen, dann auf Tims Okay warten.
- Nichts bauen, was nicht geplant ist. Ideen vorschlagen ist erwünscht.
- Alle Spielwerte stehen in `Config`.
- Nach jedem sinnvollen Schritt committen und pushen. Das Repo war am 23.12.2026 öffentlich, also nichts Geheimes hochladen.

## Wichtig: Studio und Repo sind nicht automatisch verbunden

Das echte Spiel liegt im Roblox-Ort. `src/` ist eine Kopie, die Claude nach Änderungen aus Studio exportiert. Wer nur in `src/` etwas ändert, ändert das Spiel nicht.

Nur im Ort und nicht in `src/` stehen:

- `Workspace.AuthorityMode = Server`
- `Players.CharacterAutoLoads = false`
- Licht und Himmel: Mond und Sonne aus, Glanz auf 0, `ClockTime` 14.6, `Brightness` 2.6, dazu die Effekte `Farben` (kräftigere Farben) und `Leuchten` (leichter Schein). `Lighting.Atmosphere` färbt alles blau, sonst sieht der Himmel unten wie ein grauer Boden aus.
- Bodenplatte und Startpunkt der Vorlage sind gelöscht. Die Inseln baut `ArenaService` beim Start, im Bearbeiten-Modus ist die Welt deshalb leer.

Die Skripte `Client` und `Server` unter `Simulation` sind normale `Script`-Objekte mit `RunContext` Client beziehungsweise Server.

## Aufbau des Codes

```
ReplicatedStorage/
  Config              alle Spielwerte
  Simulation/         läuft gleich auf Server und Client
    init              Einstieg, legt auch die Eingaben an
    Aim               Blickrichtung lesen und prüfen
    PlayerMovement    Blickrichtung, Sprint, Rutschen, Sprungfelder, Schubsen
    Combat            Waffe benutzen, spannen, nachladen
    Movers            bewegliche Plattformen
    Ground            trifft eine Strecke die Map?
    Projectile        Baustein für fliegende Geschosse und Treffer
  Weapons/Bogen       eine Datei je Waffe
ServerScriptService/
  Main                startet alles
  RoundService        Match, Runden, Punkte, Stechen
  SpawnService        Farben, Startplätze, Figuren
  ArenaService        baut die Map, räumt auf, würfelt die Überraschung, lässt sie wegbrechen
  LobbyService        Lobby mit Zielscheiben, Hindernislauf und Feldern
  MatchFinder         sucht einen anderen Server (nur im veröffentlichten Spiel)
  PodiumService       Siegertreppchen
StarterPlayerScripts/
  Input               schickt die Blickrichtung an die Simulation
  Camera              Ego-Sicht, für Ausgeschiedene die Sicht von oben
  WeaponView          der eigene Bogen im Bild
  Hud                 Fadenkreuz, Texte, Hinweis auf Schubser
  Effects             Umrisse, Ringe, Pfeilspur, Zerplatzen, Haltung der Gegner
  Audio               Baustein für Töne und Musik
  Sounds              hört auf das Spiel und spielt den passenden Ton
  Wind                leichte Windspuren beim Rutschen
  Decor               Baustein für Verzierungen, die an einem Mapteil hängen
  Scenery             wie Inseln, Mauern, Wahrzeichen und Himmel aussehen
```

Zustände wie Munition oder Abklingzeiten stehen als Attribute am `HumanoidRootPart`, die der Bewegung (Sprint, Rutschen) am `Humanoid`.

## Was wir gelernt haben

- **Server Authority funktioniert.** Der Ausweichplan aus dem Spielplan wird bisher nicht gebraucht.
- **`Player.ReplicationFocus` schaltet die Vorhersage der eigenen Figur ab.** Darum ist es nur gesetzt, solange jemand keine Figur hat.
- **Ein Schubs darf nicht sofort wirken.** Sonst ruckt das Opfer etwa 10 Studs auf einmal. Mit 0,15 Sekunden Verzögerung und weichem Anlauf gab es im Test keinen Ruck mehr.
- **Geschosse** werden aus Startpunkt, Richtung, Tempo, Schwerkraft und Abschusszeit berechnet. So sind sie überall gleich. Treffer entscheidet nur der Server.
- **Pfeile starten am Auge,** nicht am Bogen. So fliegen sie genau durch das Fadenkreuz.
- **Figuren haben neue Gelenke** (`AnimationConstraint`). `Transform` zu setzen wirkt nicht, auch die alte Rutschhaltung hat deshalb nie gewirkt. Für Haltungen `IKControl` benutzen.
- **Töne:** Roblox legt das Ohr selbst an die Kamera. Ein eigener `AudioListener` dazu macht alles doppelt. Schritte, Sprung und Landung spielt Roblox von allein.
- **Aussehen und Spielregeln sind getrennt:** Der Server baut nur einfache Teile. `Scenery` verziert sie beim Spieler nach ihrem Namen. Ein neues Teil mit bekanntem Namen, etwa `Mauer`, bekommt das Aussehen von allein.
- **Testfenster im Hintergrund** liefen nur mit 15 Bildern pro Sekunde, vermutlich bremst Studio sie. Bildrate nur im aktiven Fenster messen.
- **Maustempo:** `Vector2Scale` am `MouseBinding` zu ändern wirkt nicht. Gemessen mit Tims Maus: immer 0,5 Grad je Pixel, egal welcher Wert. Darum bremst `Camera` die fertige Drehung (`slowDown`). Simulierte Mausbewegung liefert keine Pixel, das Tempo muss also Tim prüfen.
- **Höchstens 1024 Bytes Attribute je Objekt.** Sonst kommt „Attribute total payload exceeds 1024 bytes". Für neue Waffen also auf den Platz achten.
- **Nach dem Erscheinen steht man 0,6 Sekunden fest.** Sonst läuft die Figur bei Verzögerung in die alte Blickrichtung und fällt von der Startinsel.
- **Bewegliche Plattformen** sind verankert, ihr Ort hängt nur von `time()` ab. Der Client muss ihre Vorhersage selbst einschalten, das macht `Movers`.
- **Sprungweiten, gemessen:** gehend etwa 11 Studs, mit Sprint über 14. Sprint-Lücken brauchen also 13 bis 14 Studs, bergab etwas mehr.
- **Studio darf keine lokalen Adressen abrufen.** Skripte also über das Studio-Werkzeug übertragen und Prüfsummen vergleichen.
- **In der Simulation verboten:** `Destroy()`, `task.wait()`, `math.random()`, `tick()`. Stattdessen Attribute und `time()`.
- **Ist das Studio-Fenster minimiert,** bleiben Bildschirmfotos dunkel.
- **Nicht gespeicherte Änderungen gehen verloren,** wenn Studio neu lädt. Das ist schon einmal passiert, also früh speichern.
- **Die Meldung zu `rbxassetid://203785492`** in der Ausgabe erscheint bei jedem Start. Die Ursache ist nicht geklärt, einen Schaden haben wir nicht bemerkt.

## So wurde getestet

- **Allein:** Play in Studio, mit simulierten Tasten und Mausklicks.
- **Zu zweit:** `StudioTestService:ExecuteMultiplayerTestAsync(2, ...)` mit zwei automatischen Testspielern. Die Verzögerung wurde über `settings().Network` auf je 50 ms hin und zurück gestellt, gemessen wurden etwa 100 ms Ping. Danach wieder auf 0 stellen. Die Verzögerung schon einen Moment vor dem Teststart setzen, sonst greift sie nicht. Zur Kontrolle `Player:GetNetworkPing()` prüfen.
- **Ergebnis:** steht in `TODO.md`.
- **Tipp für Testspieler:** Laufen lässt sich über `MoveAction.ClickToMoveScriptableBinding` steuern, relativ zur Kamera.
- Die Testskripte waren vorübergehend und sind nicht im Repo. Für den nächsten Test müssen sie neu geschrieben werden.
