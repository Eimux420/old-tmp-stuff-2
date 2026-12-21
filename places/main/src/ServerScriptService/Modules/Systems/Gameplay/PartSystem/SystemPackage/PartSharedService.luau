--!strict

const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")

--[[
	How the state of parts reaches the clients: as tags and attributes on their
	models. The server writes them and every client reads them, so a player who
	joins late sees the same.

	A part's model has the tag ITEM_TAG and the attributes Uid, PartType, At
	and Bolts, which are the u, t, at and b of its save record. While it is
	carried, At is "hands:<user id>". While a bolt is turned, the attribute
	TurnAttribute gives holds the user id of the player who turns it.

	A car's model has the tag CAR_TAG and a Uid. Its PrimaryPart has one
	attachment for each slot, with the slot's id as its name. BuiltIn lists
	the slots that count as filled though no part of this system is in them.
]]
local Module = {}
Module.__index = Module

Module.ITEM_TAG = "PartItem"
Module.CAR_TAG = "PartCar"
Module.IN_WORLD = "world"

-- What the client asks a Bolt remote for.
Module.TIGHTEN = "tighten"
Module.LOOSEN = "loosen"
const STOP = "stop"

const SIDES: { [string]: string? } = {
	corner_fl = "left",
	corner_fr = "right",
	wheel_fl = "front left",
	wheel_fr = "front right",
	wheel_rl = "rear left",
	wheel_rr = "rear right",
}

function Module:AtHands(userId: number): string
	return `hands:{userId}`
end

function Module:AtSlot(carUid: string, slotId: string): string
	return `car:{carUid}:{slotId}`
end

--[[
	The car and slot a fitted part is in, or nil when it is somewhere else.
]]
function Module:ReadSlot(at: string): (string?, string?)
	return string.match(at, "^car:([^:]+):([^:]+)$")
end

function Module:TurnAttribute(bolt: number): string
	return `Turn{bolt}`
end

--[[
	What a client sends when it lets go of a bolt: the number of steps the
	player saw it turn. The server never goes past what its own clock allows,
	so the number only settles which step both sides stop at.
]]
function Module:StopMode(steps: number): string
	return STOP .. steps
end

function Module:ReadStop(mode: string): number?
	local steps = string.match(mode, `^{STOP}([1-8])$`)
	return if steps then tonumber(steps) else nil
end

--[[
	A part's short name: "Wheel" for "Wheel (steel rim and tyre)".
]]
function Module:PartName(partType: string): string
	local part = Parts.Types[partType]
	if part == nil then
		return partType
	end
	local short = string.match(part.Name, "^(.-)%s*%(")
	return short or part.Name
end

--[[
	What goes in a slot, and where: "Front corner, right".
]]
function Module:SlotName(slotId: string): string
	local slot = Parts.Slots[slotId]
	local name = if slot and slot.Factory then self:PartName(slot.Factory) else slotId
	local side = SIDES[slotId]
	return if side then `{name}, {side}` else name
end

return Module
