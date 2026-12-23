--!strict

const SpeedRules = require("./SpeedRules")

--[[
	What the server and the players' devices both know about uses and about
	walking.

	A use of the server is a tag on the part or attachment it is at, with its
	words in attributes. So a device lists it as long as that piece of the map
	is there. How much slower a player is stands in attributes on the player.
]]
local Module = {}

Module.Tag = "Use"

Module.UseAttributes = {
	Id = "UseId",
	Text = "UseText",
	Note = "UseNote",
	Reach = "UseReach",
	WithFullHands = "UseWithFullHands",
}

Module.PlayerAttributes = {
	Factor = "SpeedFactor",
	NoRun = "NoRun",
	NoJump = "NoJump",
}

-- Studs from the player's middle to a use, unless the use says more or less.
Module.Reach = 7

export type Use = {
	-- At most 32 letters, and the only one with this id.
	Id: string,
	-- What the button floats over.
	At: BasePart | Attachment,
	-- What it does, such as "Open".
	Text: string,
	-- A few more words in small, such as "140 D".
	Note: string?,
	Reach: number?,
	-- Whether it works with something in the hands too, as a door does.
	WithFullHands: boolean?,
	-- The farm it belongs to, for Permissions.
	FarmId: string?,
	-- What happens on the server. The player is near enough and may do it.
	OnUse: (player: Player) -> (),
}

-- Whether a floor is ice, by its material and by its Surface attribute.
export type IsIce = (material: Enum.Material, surface: unknown) -> boolean

-- Without a setup everybody walks at Roblox's own speed.
local speeds: SpeedRules.Numbers = { Walk = 16, Run = 16, WalkOnIce = 16, Least = 1, Loads = {} }
local isIce: IsIce = function(_material: Enum.Material, _surface: unknown)
	return false
end

--[[
	Sets how fast players go, and what is ice. The game's setup calls it on both
	sides.
]]
function Module:Configure(newSpeeds: SpeedRules.Numbers, newIsIce: IsIce)
	speeds = newSpeeds
	isIce = newIsIce
end

function Module:GetSpeeds(): SpeedRules.Numbers
	return speeds
end

function Module:IsIce(material: Enum.Material, surface: unknown): boolean
	return isIce(material, surface)
end

function Module.positionOf(place: BasePart | Attachment): Vector3
	return if place:IsA("Attachment") then place.WorldPosition else place.Position
end

return Module
