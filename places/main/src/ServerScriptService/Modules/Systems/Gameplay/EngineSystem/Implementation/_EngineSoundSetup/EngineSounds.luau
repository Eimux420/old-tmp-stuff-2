--!strict

export type Clip = {
	Id: number,
	-- The seconds of the recording that are used.
	From: number,
	To: number,
	-- Brings the clips, recorded at different levels, to the same loudness.
	Volume: number,
}

export type Loop = Clip & {
	-- How fast the recorded engine turned.
	Rpm: number,
}

const JAGUAR_START = 9112952489
const JAGUAR_REVS = 9112952425
const JAGUAR_IDLE = 9112952432

--[[
	Free sounds from the Creator Store, all by ProSoundEffects. Nearly all of
	the engine is one recorded car, so its catch, idle and stall belong
	together. The starter is a slow, heavy one from an older car.
]]
local Module = {}

-- The recorded engine has six cylinders. Played this much slower it fires more
-- like the van's four.
Module.FiringSpeed = 0.8

Module.Starter = { Id = 9112931917, From = 13.455, To = 16.1537, Volume = 1.2 } :: Clip
Module.Relay = { Id = 9118138693, From = 0, To = 0.3, Volume = 2.2 } :: Clip
Module.Catch = { Id = JAGUAR_START, From = 1.46, To = 3.25, Volume = 1.2 } :: Clip
Module.Stall = { Id = JAGUAR_START, From = 3.15, To = 4.4, Volume = 1.2 } :: Clip
Module.SwitchOff = { Id = JAGUAR_IDLE, From = 45.45, To = 46.7, Volume = 1 } :: Clip
Module.Gurgle = { Id = 9117644373, From = 1.8, To = 3.35, Volume = 1.6 } :: Clip
-- Soft rain on water, which at this level passes for the heater's fan.
Module.Heater = { Id = 9112855597, From = 2, To = 34, Volume = 0.6 } :: Clip

-- The first strokes that fired in one start, and the last ones in two stalls.
Module.Coughs = {
	{ Id = JAGUAR_IDLE, From = 1.7, To = 1.96, Volume = 3 },
	{ Id = JAGUAR_START, From = 3.92, To = 4.14, Volume = 2.6 },
	{ Id = JAGUAR_REVS, From = 13.26, To = 13.52, Volume = 2.6 },
} :: { Clip }

-- From slow to fast. Neighbours are crossfaded.
Module.Running = {
	{ Id = JAGUAR_IDLE, From = 24.039, To = 33.005, Volume = 0.65, Rpm = 860 },
	{ Id = JAGUAR_IDLE, From = 11.069, To = 14.8131, Volume = 1, Rpm = 1000 },
	{ Id = JAGUAR_REVS, From = 4.5495, To = 8.6641, Volume = 1.2, Rpm = 2000 },
} :: { Loop }

return Module
