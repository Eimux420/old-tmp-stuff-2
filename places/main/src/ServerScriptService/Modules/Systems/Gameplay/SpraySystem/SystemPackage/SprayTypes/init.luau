--!strict

local Module = {}

export type SpraySettings = {
	MaxRange: number,
	FullStrengthRange: number,
	StrengthAtMaxRange: number,
	SpotRadiusNear: number,
	SpotRadiusFar: number,
	EdgeStrength: number,
	CleanRate: number,
	AimsPerSecond: number,
	AimTimeout: number,
	RateLimit: {
		PerSecond: number,
		Burst: number,
	},
	RangeSlack: number,
	ZoneSlack: number,
}

--[[
	Where the spray lands for a nozzle at a given distance. Strength is the dirt
	removed per second at the spot's center.
]]
export type Spot = {
	Radius: number,
	Strength: number,
	EdgeStrength: number,
}

--[[
	What the server knows about a player when one of their aims arrives. The
	zone is the bay the player was last seen standing in.
]]
export type AimContext = {
	Nozzle: Vector3,
	RootPosition: Vector3,
	ZoneCFrame: CFrame,
	ZoneSize: Vector3,
}

--[[
	A checked spray tick that landed on something: where the nozzle was, the
	spot it hit, and how hard it cleans there.
]]
export type SprayHit = {
	Part: BasePart,
	Origin: Vector3,
	Center: Vector3,
	Radius: number,
	Strength: number,
	EdgeStrength: number,
}

--[[
	One player's spray as the server relays it to every client: where their
	stream currently ends.
]]
export type RelayEntry = {
	UserId: number,
	Target: Vector3,
}

-- Handle holds the Nozzle attachment (with its Mist emitter), the Stream
-- beam, and SpraySound. Clients switch these on while its holder sprays.
Module.PressureWasher = script.PressureWasher :: Tool
-- A client-only marker where a stream lands. Target holds the Splash emitter.
Module.SprayImpact = script.SprayImpact :: Part

return Module
