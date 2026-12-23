--!strict
-- Alle Spielwerte an einer Stelle. Laengen in Studs, Zeiten in Sekunden.

return {
	Round = {
		MinPlayers = 2,
		StartTime = 2, -- so lange kann man nach dem Start noch nicht angreifen
		MaxTime = 60, -- danach unentschieden
		EndTime = 4, -- Pause zwischen zwei Runden
	},

	Arena = {
		MainDiameter = 40,
		SmallDiameter = 16,
		SmallCount = 6,
		Gap = 6, -- Luecke zwischen Mitte und kleiner Insel
		Thickness = 4,
		KillY = -25, -- tiefer heisst: abgestuerzt
	},

	Camera = { -- Ego-Sicht
		FieldOfView = 75,
		MouseSpeed = 0.12, -- 1 waere das normale Roblox-Tempo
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
		JumpHeight = 7.2,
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
		Uses = 3,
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
	},

	Hints = {
		PushTime = 1, -- so lange zeigt der rote Balken, woher ein Schubs kam
		OutTime = 3.5, -- so lange steht da, warum man raus ist
	},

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
