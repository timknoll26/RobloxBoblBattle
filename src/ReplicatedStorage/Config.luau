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

	Camera = {
		FieldOfView = 35,
		Pitch = 58, -- 90 waere genau von oben
		Margin = 1.05, -- Rand um die Arena
	},

	Movement = {
		WalkSpeed = 18,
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
	},

	Bow = {
		Uses = 3,
		Cooldown = 0.6,
		ArrowSpeed = 70,
		ArrowRange = 100,
		ArrowHeight = 2.2, -- Flughoehe ueber dem Boden, man kann drueberspringen
		HitRadius = 1.8,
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
