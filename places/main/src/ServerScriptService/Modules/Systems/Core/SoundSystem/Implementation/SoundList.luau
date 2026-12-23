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
			clip(9118047781, 0.669, 0.71, 0.65),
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
			clip(9119310905, 0, 0.35, 0.5),
			clip(9119310356, 0, 0.35, 0.5),
			clip(9119310917, 0, 0.35, 0.5),
			clip(9119310649, 0, 0.35, 0.5),
		},
		Rank = STEPS,
		AtOnce = 3,
		Far = STEP_FAR,
	},
	StepWood = {
		Clips = {
			clip(9114523345, 0, 0.3, 0.5),
			clip(9114523358, 0, 0.3, 0.5),
			clip(9114523629, 0, 0.3, 0.5),
			clip(9114523351, 0, 0.3, 0.5),
		},
		Rank = STEPS,
		AtOnce = 3,
		Far = STEP_FAR,
	},
	-- The same feet, on a road or on concrete: shorter and higher
	StepHard = {
		Clips = {
			clip(9114523345, 0, 0.15, 0.3, 1.4),
			clip(9114523358, 0, 0.15, 0.3, 1.4),
			clip(9114523629, 0, 0.15, 0.3, 1.4),
			clip(9114523351, 0, 0.15, 0.3, 1.4),
		},
		Rank = STEPS,
		AtOnce = 3,
		Far = STEP_FAR,
	},
	Wind = { Clips = { clip(9113286969, 0.5, 36.5, 0.5) }, Rank = AIR, AtOnce = 1, Seam = 2 },
	DoorOpen = {
		Clips = { clip(9120839581, 0, 0.8, 0.6) },
		Rank = DOORS,
		AtOnce = 2,
		Far = 60,
	},
	DoorShut = {
		Clips = { clip(9120839581, 1, 2, 0.8) },
		Rank = DOORS,
		AtOnce = 2,
		Far = 60,
	},
	ShopBell = { Clips = { clip(9119081659, 0, 2, 0.5) }, Rank = DOORS, AtOnce = 1, Far = 60 },
	CarDoorOpen = {
		Clips = { clip(9112915602, 0, 0.8, 0.6) },
		Rank = DOORS,
		AtOnce = 2,
		Far = 70,
	},
	CarDoorShut = {
		Clips = { clip(9112915602, 1, 2, 0.7) },
		Rank = DOORS,
		AtOnce = 2,
		Far = 70,
	},
	StoveLight = { Clips = { clip(9120930385, 0, 2, 0.6) }, Rank = DOORS, AtOnce = 1, Far = 30 },
	-- Made to go on and on
	StoveFire = {
		Clips = { clip(9112780462, 0, 43, 0.5) },
		Rank = AIR,
		AtOnce = 2,
		Far = 32,
		Seam = 0,
	},
	-- One bell. _GoalTuneSetup makes a tune of it.
	GoalNote = { Clips = { clip(9114132751, 0, 1.2, 0.5) }, Rank = TUNE, AtOnce = 4 },
	-- Empty: Roblox offers no recording of a woman who mumbles.
	MirjaMumble = { Clips = {}, Rank = DOORS, AtOnce = 1, Far = 40 },
} :: { [string]: SoundRules.Sound }

return Module
