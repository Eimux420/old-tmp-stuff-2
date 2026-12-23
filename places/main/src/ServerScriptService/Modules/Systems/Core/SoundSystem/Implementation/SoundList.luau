--!strict

const SoundRules = require("../SystemPackage/SoundRules")

--[[
	Every sound of the game but the engines and the two of the warnings. All are
	recordings of Pro Sound Effects that Roblox offers to every game
	(docs/specs/sounds.md has their names).
]]
local Module = {}

type Clip = SoundRules.Clip

-- The higher, the more important.
const TUNE = 4
const HANDS = 3
const AIR = 2
const DOORS = 2
const STEPS = 1

-- Studs from where nobody hears a step any more
const STEP_FAR = 45

local function clip(id: number, from: number, to: number, volume: number, speed: number?): Clip
	return {
		Asset = `rbxassetid://{id}`,
		From = from,
		To = to,
		Volume = volume,
		Speed = speed or 1,
	}
end

Module.Sounds = {
	-- Three single clicks of a ratchet
	BoltClick = {
		Clips = {
			clip(9118047781, 0.485, 0.53, 0.65),
			clip(9118047781, 0.599, 0.64, 0.65),
			clip(9118047781, 0.658, 0.7, 0.65),
		},
		Rank = HANDS,
		AtOnce = 3,
	},
	BoltTight = { Clips = { clip(9116321026, 0.05, 0.2, 0.6, 0.7) }, Rank = HANDS, AtOnce = 1 },
	PartDone = { Clips = { clip(9126073318, 0.1, 0.9, 1.6) }, Rank = HANDS, AtOnce = 1 },
	PartFitted = { Clips = { clip(9116711303, 0, 0.36, 0.6, 0.85) }, Rank = HANDS, AtOnce = 1 },
	Denied = { Clips = { clip(9113767320, 0.13, 0.22, 0.6, 1.5) }, Rank = HANDS, AtOnce = 1 },
	PickUp = { Clips = { clip(9116643017, 0.1, 0.42, 0.35, 1.1) }, Rank = HANDS, AtOnce = 1 },
	PutDown = { Clips = { clip(9113767320, 0.13, 0.5, 0.9) }, Rank = HANDS, AtOnce = 1 },
	StepSnow = {
		Clips = {
			clip(9125965053, 0.08, 0.45, 0.25),
			clip(9125965076, 0.45, 0.85, 0.14),
			clip(9125965330, 0.93, 1.4, 0.15),
			clip(9125965109, 0.13, 0.55, 0.22),
		},
		Rank = STEPS,
		AtOnce = 3,
		Far = STEP_FAR,
	},
	StepWood = {
		Clips = {
			clip(9114523345, 0, 0.3, 0.7),
			clip(9114523358, 0, 0.3, 0.6),
			clip(9114523629, 0, 0.3, 0.55),
			clip(9114523351, 0, 0.3, 0.8),
		},
		Rank = STEPS,
		AtOnce = 3,
		Far = STEP_FAR,
	},
	-- The same feet, on a road or on concrete: shorter and higher
	StepHard = {
		Clips = {
			clip(9114523345, 0, 0.15, 0.5, 1.4),
			clip(9114523358, 0, 0.15, 0.4, 1.4),
			clip(9114523629, 0, 0.15, 0.4, 1.4),
			clip(9114523351, 0, 0.15, 0.55, 1.4),
		},
		Rank = STEPS,
		AtOnce = 3,
		Far = STEP_FAR,
	},
	Wind = { Clips = {
		clip(9113286969, 1, 34, 2),
	}, Rank = AIR, AtOnce = 1, Seam = 2 },
	DoorOpen = {
		Clips = {
			clip(9114142417, 0, 0.35, 1.8),
		},
		Rank = DOORS,
		AtOnce = 2,
		Far = 60,
	},
	DoorShut = {
		Clips = {
			clip(9114155169, 0.33, 0.8, 0.6),
		},
		Rank = DOORS,
		AtOnce = 2,
		Far = 60,
	},
	ShopBell = {
		Clips = {
			clip(9119081659, 0.88, 3.1, 0.45),
		},
		Rank = DOORS,
		AtOnce = 1,
		Far = 60,
	},
	CarDoorOpen = {
		Clips = {
			clip(9112914966, 0.2, 0.85, 2),
		},
		Rank = DOORS,
		AtOnce = 2,
		Far = 70,
	},
	CarDoorShut = {
		Clips = {
			clip(9112914966, 1.85, 2.6, 0.35),
		},
		Rank = DOORS,
		AtOnce = 2,
		Far = 70,
	},
	-- The iron door of the stove
	StoveLight = {
		Clips = {
			clip(9119644575, 1.7, 2.25, 0.35),
		},
		Rank = DOORS,
		AtOnce = 1,
		Far = 30,
	},
	-- Made to go on and on
	StoveFire = {
		Clips = {
			clip(9112780462, 0, 42.7, 1.6),
		},
		Rank = AIR,
		AtOnce = 2,
		Far = 32,
		Seam = 0,
	},
	-- One bell. _GoalTuneSetup makes a tune of it.
	GoalNote = { Clips = {
		clip(9114132751, 0, 3, 0.35),
	}, Rank = TUNE, AtOnce = 4 },
	-- Empty: Roblox offers no recording of a woman who mumbles.
	MirjaMumble = { Clips = {}, Rank = DOORS, AtOnce = 1, Far = 40 },
} :: { [string]: SoundRules.Sound }

return Module
