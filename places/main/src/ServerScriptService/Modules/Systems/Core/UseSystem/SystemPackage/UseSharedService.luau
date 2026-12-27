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
	StandsOn = "UseStandsOn",
	WithFullHands = "UseWithFullHands",
	Hold = "UseHold",
	Weight = "UseWeight",
}

Module.PlayerAttributes = {
	Factor = "SpeedFactor",
	NoRun = "NoRun",
	NoJump = "NoJump",
}

-- Studs from the player's middle to the nearest side of a use, unless the use
-- says more or less.
Module.Reach = 7

-- How far over the foot of something tall, such as a barn door, its button is,
-- in studs: where a handle would be.
const HANDLE = 4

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
	-- The block that it stands on together with others, as goods do on a counter. At is
	-- somewhere in this block. The reach counts from the block, so all of them come into
	-- reach at the same step, and the button is about the one a player looks at.
	StandsOn: BasePart?,
	-- Whether it works with something in the hands too, as a door does.
	WithFullHands: boolean?,
	-- Seconds that the button has to stay down, or nil for a tap. It is there
	-- against slips and not against cheats: the server hears only of the end, so
	-- work that has to take its time needs a clock of its own.
	Hold: number?,
	-- Studs that count against it when several are in reach, for one that is meant
	-- less often. Less than 0 counts for it.
	Weight: number?,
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

--[[
	Where in the world the button of a use is: in the middle of its part, or lower
	when that is over a player's head.
]]
function Module.positionOf(place: BasePart | Attachment): Vector3
	if place:IsA("Attachment") then
		return place.WorldPosition
	end
	local halfHeight = place.CFrame:VectorToObjectSpace(Vector3.yAxis):Abs():Dot(place.Size / 2)
	return place.Position - Vector3.yAxis * math.max(halfHeight - HANDLE, 0)
end

--[[
	Whether the thing that a use is at still stands in the world. An attachment that was
	taken away still says where it is, and that is at the middle of the map.
]]
function Module.isInWorld(place: BasePart | Attachment): boolean
	return place:IsDescendantOf(workspace)
end

--[[
	Whether a use is at most this many studs from a player's middle. A part
	counts from its nearest side, so a barn door works from as far away as a
	small one.
]]
function Module.isInReach(place: BasePart | Attachment, from: Vector3, reach: number): boolean
	-- False as well for a player at no real place, who is not even far away.
	return Module.distanceTo(place, from) <= reach
end

--[[
	How many studs it is from a player's middle to the nearest side of a use.
]]
function Module.distanceTo(place: BasePart | Attachment, from: Vector3): number
	if place:IsA("Attachment") then
		return (place.WorldPosition - from).Magnitude
	end
	local half = place.Size / 2
	local nearest = place.CFrame * place.CFrame:PointToObjectSpace(from):Max(-half):Min(half)
	return (nearest - from).Magnitude
end

--[[
	What the reach of a use counts from: the thing it is at, or the block that this thing
	stands on with others. The block is known by its name, because an attribute holds no
	instance.
]]
function Module.reachedAt(place: BasePart | Attachment): BasePart | Attachment
	local name = place:GetAttribute(Module.UseAttributes.StandsOn)
	local block = if typeof(name) == "string" then place:FindFirstAncestor(name) else nil
	return if block and block:IsA("BasePart") then block else place
end

return Module
