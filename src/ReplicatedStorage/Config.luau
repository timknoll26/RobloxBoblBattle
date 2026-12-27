--!strict
-- Alle Spielwerte an einer Stelle. Laengen in Studs, Zeiten in Sekunden.

return {
	Round = {
		MinPlayers = 2,
		MatchRounds = 7, -- so viele Runden hat ein Match
		Countdown = 10, -- so lange wartet die Lobby noch auf weitere Spieler
		StartTime = 3, -- so lange kann man nach dem Start noch nicht angreifen
		OvertimeAt = 60, -- ab hier bricht die Map von aussen nach innen weg
		MiddleAt = 95, -- ab hier schrumpft die Mittelinsel
		GoneAt = 116, -- dann ist auch sie weg
		MaxTime = 120, -- laenger dauert keine Runde
		EndTime = 5, -- Pause zwischen zwei Runden
		CeremonyTime = 12, -- Siegerehrung
		AfkTime = 60, -- wer so lange nichts tut, kommt in die Lobby
	},

	Points = {
		Kill = 2, -- abgeschossen oder runtergeschubst
		Survive = 3, -- als Letzter uebrig
	},

	Duel = { -- Stechen bei Gleichstand, nur auf der Mittelinsel
		MiddleAt = 20,
		GoneAt = 50,
		MaxTime = 55,
		MaxPlayers = 4, -- bei mehr Leuten wird auf der ganzen Map gespielt
		Attempts = 3, -- danach zaehlt, wer mehr erwischt hat
	},

	Crumble = {
		Warning = 4, -- so lange wird ein Teil rot, bevor es wegbricht
		Color = Color3.fromRGB(255, 60, 40),
	},

	Lobby = {
		Position = Vector3.new(0, 0, -600),
		FinishRadius = 6,
		Pond = Vector3.new(-39, 0, -604), -- Teich mit Spiegelbild, haengt am Rand der Lobby
		PondRadius = 17, -- mit Ufer
	},

	Podium = {
		Position = Vector3.new(0, 30, -260),
	},

	Arena = {
		MainRadius = 30, -- Insel in der Mitte
		IslandRadius = 14,
		RingRadius = 95, -- so weit sind die acht Inseln von der Mitte weg
		Heights = { 0, 10, 20, 10, 0, 5, 14, 7 }, -- Hoehe jeder Insel im Kreis, die Mitte liegt auf 0
		Thickness = 4,
		OverviewRadius = 112, -- das muss von oben ins Bild passen
		KillY = -25, -- tiefer heisst: abgestuerzt
		NoShootY = -3, -- wer tiefer faellt, kann nicht mehr schiessen
		PadSpeed = 108, -- so schnell schiesst ein Sprungfeld nach oben
		PadCooldown = 0.5,
		MoverPeriod = 8, -- so lange braucht eine Plattform hin und zurueck
	},

	Surprise = { -- zufaellige Besonderheit einer Runde
		Chance = 0.5,
		TurboPeriod = 4.5,
		NarrowWidth = 1.6, -- so schmal werden die Bruecken
	},

	Camera = { -- Ego-Sicht
		FieldOfView = 75,
		MouseSpeed = 0.33, -- von Tim eingestellt; 1 waere das normale Roblox-Tempo
		SprintFieldOfView = 84, -- weiterer Blick beim Sprinten
		SlideFieldOfView = 93, -- und noch etwas weiter beim Rutschen
		EyeHeight = 1.5, -- ueber der Mitte der Figur; von hier fliegen auch die Pfeile los
	},

	Overview = { -- Sicht von oben fuer Ausgeschiedene
		FieldOfView = 35,
		Pitch = 58, -- 90 waere genau von oben
		Margin = 1.05, -- Rand um die Arena
		BlendTime = 0.8, -- so lange faehrt die Kamera nach oben
	},

	Movement = {
		WalkSpeed = 20,
		SprintSpeed = 30,
		SpawnFreeze = 0.6, -- so lange steht man nach dem Erscheinen fest
		JumpHeight = 7.2,
	},

	Slide = { -- Rutschen aus dem Sprint
		StartSpeed = 40,
		MaxSpeed = 55, -- schneller wird man auch bergab nicht
		EndSpeed = 15, -- langsamer heisst: Rutschen vorbei
		Friction = 32, -- so viel Tempo verliert man pro Sekunde
		Slope = 110, -- so stark ziehen Haenge nach unten und bremsen bergauf
		Steer = 2, -- wie gut man beim Rutschen lenken kann
		MinTime = 0.25,
		Cooldown = 0.7,
		Lower = 1.3, -- so viel flacher ist man
		EyeDrop = 1.6, -- so viel tiefer ist der Blick zusaetzlich, knapp ueber dem Boden
		MaxJumpSpeed = 36, -- Tempo, das ein Sprung aus dem Rutschen hoechstens mitnimmt
		PushFactor = 1.4, -- Schubs aus dem Rutschen wirft weiter
	},

	Push = {
		Cooldown = 1.5,
		Range = 7,
		MinDot = 0.4, -- wie breit der Schubs ist (1 = nur genau geradeaus)
		Delay = 0.15, -- erst dann fliegt der Gegner los; verhindert Ruckeln bei langsamer Leitung
		Speed = 45,
		Lift = 22,
		RampUp = 0.1, -- so lange dauert es bis zum vollen Tempo
		Duration = 0.4,
		BlameTime = 4, -- wer so kurz nach einem Schubs abstuerzt, wurde "runtergeschubst"
	},

	Bow = {
		Uses = 3, -- Schuesse pro Ladung
		Reloadable = true,
		ReloadTime = 2,
		LuckyChance = 0.12, -- so oft liegt nach dem Nachladen ein Glueckspfeil bereit
		LuckyHitRadius = 2.6, -- er trifft leichter und faellt nicht
		Cooldown = 0.4,
		DrawTime = 0.9, -- so lange dauert es, den Bogen ganz aufzuspannen
		DrawWalkSpeed = 9, -- Lauftempo beim Spannen
		MinSpeed = 45, -- Pfeiltempo ohne Spannen
		MaxSpeed = 170, -- Pfeiltempo voll gespannt
		Gravity = 40, -- laesst Pfeile fallen; schwache Schuesse kommen dadurch weniger weit
		Lifetime = 4,
		StickTime = 3, -- so lange steckt ein Pfeil im Boden
		HitRadius = 1.6, -- Abstand zur Koerpermitte, der noch als Treffer zaehlt
	},

	Body = { -- Trefferzone: senkrechte Linie, Hoehen ueber den Fuessen
		Bottom = 1,
		Top = 4.2,
		SlideTop = 1.8, -- beim Rutschen
	},

	Hints = {
		PushTime = 1, -- so lange zeigt der rote Balken, woher ein Schubs kam
		OutTime = 3.5, -- so lange steht da, warum man raus ist
		FeedTime = 6, -- so lange bleibt eine Meldung stehen, wer wen erwischt hat
	},

	Look = {
		MinFrames = 45, -- weniger Bilder pro Sekunde: Halme, Blumen, Wurzeln, Teilchen, Strahlen und Spiegelbilder ausblenden
		LightThrough = 0.9, -- wie stark Laub und Blueten vor der Sonne aufleuchten
		LightShafts = 0.16, -- Lichtstrahlen unter den Baeumen; 0 heisst aus
		MotionBlur = { -- Unschaerfe bei schnellen Drehungen, nie beim Zielen
			On = true,
			From = 200, -- ab so viel Grad pro Sekunde
			Full = 900, -- ab hier volle Unschaerfe
			Size = 9,
			FlySize = 3, -- beim Hochfliegen vom Sprungfeld
		},
		MoodTime = 1.5, -- so lange dauert der Wechsel der Farbstimmung
		Moods = { -- Farbstimmung (color grading) je nach Lage
			Normal = { Tint = Color3.fromRGB(255, 250, 242), Contrast = 0.08, Saturation = 0.12, Brightness = 0 },
			Verlaengerung = { Tint = Color3.fromRGB(255, 226, 205), Contrast = 0.16, Saturation = 0.08, Brightness = -0.01 },
			Siegerehrung = { Tint = Color3.fromRGB(255, 240, 214), Contrast = 0.1, Saturation = 0.2, Brightness = 0.02 },
			Raus = { Tint = Color3.fromRGB(232, 240, 255), Contrast = 0.04, Saturation = -0.25, Brightness = 0 },
		},
		Images = { -- berechnet mit ServerStorage.Texturen
			Punkt = "rbxassetid://101980762392130",
			Dunst = "rbxassetid://136526024972891",
			Blatt = "rbxassetid://140091479191254",
			Strahl = "rbxassetid://77326286922030",
			Schatten = "rbxassetid://84836761026875",
		},
	},

	Feel = {
		Shake = true, -- Wippen und Wackeln der Kamera; aus, wem davon schwindelig wird
		Bob = 0.07, -- Wippen beim Laufen
		BobSpeed = 11,
		LandDip = 0.7, -- so tief federt man nach einem hohen Sprung
		ShotKick = 0.18, -- Ruck nach hinten beim Schiessen
		SlideTilt = 3.5, -- Grad, um die sich das Bild beim Rutschen neigt
		KillerTime = 1.8, -- so lange sieht man nach dem Ausscheiden, wer es war
		WhizDistance = 9, -- so nah muss ein Pfeil vorbeifliegen, damit man ihn hoert
	},

	Special = { -- Ansagen fuer besondere Treffer
		LongShot = 90, -- ab dieser Entfernung
		AirHeight = 5, -- so hoch muss der Gegner in der Luft sein
	},

	Wind = { -- Spuren beim Rutschen
		Count = 26,
		Length = 3.5,
		InnerRadius = 2.5,
		OuterRadius = 7,
		Depth = 16,
		Speed = 1.1,
		Opacity = 0.3, -- ganz leicht
		FlySpeed = 45, -- auch beim Hochfliegen vom Sprungfeld
	},

	Sounds = { -- Klaenge von Pro Sound Effects aus dem Roblox Creator Store
		Draw = { Id = 9125405388, Volume = 0.35, Range = 60 },
		Shot = { Id = 9126283592, Volume = 0.8, Range = 180 },
		Whiz = { Id = 9120718279, Volume = 0.8, Pitch = 1.3, Range = 60 },
		Impact = { Id = 9120951616, Volume = 0.7, Pitch = 1.4, Range = 120 },
		Hit = { Id = 9126073026, Volume = 0.9 },
		Pop = { Id = 9113263649, Volume = 0.8, Range = 250 },
		Push = { Id = 9120728815, Volume = 0.6, Range = 90 },
		Reload = { Id = 9125407481, Volume = 0.35, Pitch = 1.2, Range = 60 },
		Pad = { Id = 9113854528, Volume = 0.7, Range = 120 },
		Slide = { Id = 9114658419, Volume = 0.35, Range = 80, Loop = true },
		Wind = { Id = 9120698415, Volume = 0.35, Loop = true },
		Crumble = { Id = 9125884515, Volume = 0.9, Range = 300 },
		Target = { Id = 9126073318, Volume = 0.7, Range = 250 },
		Tick = { Id = 9126073001, Volume = 0.35, Pitch = 0.7 },
		Go = { Id = 9126073001, Volume = 0.6, Pitch = 1.4 },
		Horn = { Id = 9113467357, Volume = 0.45 },
	} :: { [string]: { Id: number, Volume: number, Pitch: number?, Range: number?, Loop: boolean? } },

	Music = { -- freigegebene Stuecke aus dem Roblox Creator Store
		Lobby = { Id = 9047837288, Volume = 0.25 },
		Fight = { Id = 9047876673, Volume = 0.13 },
		Overtime = { Id = 1837560230, Volume = 0.25 },
		Victory = { Id = 1836473398, Volume = 0.45, Loop = false },
	} :: { [string]: { Id: number, Volume: number, Loop: boolean? } },

	LuckyColor = Color3.fromRGB(255, 225, 80), -- Glueckspfeil

	Colors = {
		Color3.fromRGB(235, 50, 50),
		Color3.fromRGB(40, 110, 255),
		Color3.fromRGB(255, 200, 0),
		Color3.fromRGB(170, 60, 230),
		Color3.fromRGB(255, 130, 20),
		Color3.fromRGB(0, 205, 215),
		Color3.fromRGB(255, 105, 190),
		Color3.fromRGB(245, 245, 245),
	},
}
