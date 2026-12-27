--!strict

const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")

--[[
	How the state of parts reaches the clients: as tags and attributes on their
	models. The server writes them and every client reads them, so a player who
	joins late sees the same.

	A part's model has the tag CarPartTag and the attributes that
	ItemSharedService describes. While a bolt is turned, the attribute
	TurnAttribute gives holds the user id of the player who turns it.

	A car's model has the tag CarTag and a Uid. BuiltIn lists the slots that
	count as filled though no part of this system is in them, and Held those
	whose parts carry the car. Each slot is an attachment anywhere on the car,
	with the slot's id as its name, the tag SlotTag and the car's id in the
	attribute Car. Covered is true while nobody gets at its bolts, such as those
	behind a shut door.

	A player has the attributes Tool, the id of the tool in their hand, and
	CrewNumber, which gives their colour. FitsOf reads how often they have
	fitted a kind of part.
]]
local Module = {}
Module.__index = Module

Module.CarPartTag = ItemSharedService.Tag
Module.CarTag = "PartCar"
Module.SlotTag = "CarSlot"

-- What the client asks a Bolt remote for.
Module.Tighten = "tighten"
Module.Loosen = "loosen"
const STOP = "stop"

-- What a player who never fitted a kind of part has to know.
export type Advice = {
	Where: string,
	First: string?, -- what goes on before it
}

-- One for each player of a crew. None of them is a ring's yellow or green.
const CREW_COLOURS = {
	Color3.fromRGB(96, 165, 255),
	Color3.fromRGB(255, 122, 190),
	Color3.fromRGB(64, 220, 205),
	Color3.fromRGB(255, 160, 70),
}

-- What makes a player's hands slow: an attribute of the player, and how many times
-- as long a bolt takes for each of its values.
export type Slowness = { Attribute: string, Factors: { [string]: number? } }

-- The game supplies them through SetAreas, SetSides, SetViews, SetAdvice,
-- SetWhyBroken and SetSlowness, so this package names no slot of any car.
local areas: { [string]: { string }? } = {}
local sides: { [string]: string? } = {}
local views: { [string]: Vector3? } = {}
local advice: { [string]: Advice? } = {}
local whyBroken: { [string]: string? } = {}
local whyOther = ""
local slowness: Slowness? = nil

local function withState(name: string, isBroken: boolean?): string
	return if isBroken then `Broken {string.lower(name)}` else name
end

--[[
	Sets which slots of a car are worked on together, such as a wheel's and
	that of the corner it sits on.
]]
function Module:SetAreas(slotGroups: { { string } })
	areas = {}
	for _, slotIds in slotGroups do
		for _, slotId in slotIds do
			areas[slotId] = slotIds
		end
	end
end

--[[
	The slots that are worked on together with this one, itself included.
]]
function Module:AreaOf(slotId: string): { string }
	return areas[slotId] or { slotId }
end

--[[
	Sets a word for where a slot is on its car, for slots that take the same
	part: "left" and "right".
]]
function Module:SetSides(sideBySlot: { [string]: string? })
	sides = sideBySlot
end

--[[
	Sets from where Work mode looks at a slot first, as the way there from the
	slot, in the car's own directions. A slot without one is seen from the side
	its bolts face.
]]
function Module:SetViews(viewBySlot: { [string]: Vector3? })
	views = viewBySlot
end

--[[
	Sets what the card says about each kind of part. One without advice has no
	card.
]]
function Module:SetAdvice(adviceByType: { [string]: Advice? })
	advice = adviceByType
end

function Module:AdviceOn(partType: string): Advice?
	return advice[partType]
end

--[[
	Sets what the paper tag of each kind of broken part says: why it broke, and what to
	do now. other is for all the rest.
]]
function Module:SetWhyBroken(whyByType: { [string]: string? }, other: string)
	whyBroken, whyOther = whyByType, other
end

function Module:WhyBroken(partType: string): string
	return whyBroken[partType] or whyOther
end

function Module:SetSlowness(new: Slowness?)
	slowness = new
end

--[[
	How many times as long a bolt takes this player now, such as while they
	shiver. Both sides read it, so the client's bolts turn like the server's.
]]
function Module:SlownessOf(player: Player): number
	if slowness == nil then
		return 1
	end
	local value = player:GetAttribute(slowness.Attribute)
	return if typeof(value) == "string" then slowness.Factors[value] or 1 else 1
end

--[[
	The way from a slot to the first place of the camera, in the world, or nil.
]]
function Module:ViewOf(point: Attachment): Vector3?
	local view = views[point.Name]
	local car = point.Parent
	return if view and car and car:IsA("BasePart") then car.CFrame:VectorToWorldSpace(view) else nil
end

function Module:AtHands(userId: number): string
	return `hands:{userId}`
end

function Module:AtSlot(carUid: string, slotId: string): string
	return `car:{carUid}:{slotId}`
end

--[[
	The same for a slot on an engine stand.
]]
function Module:AtStand(standUid: string, slotId: string): string
	return `stand:{standUid}:{slotId}`
end

--[[
	The car or stand and the slot a fitted part is in, or nil when it is
	somewhere else.
]]
function Module:ReadSlot(at: string): (string?, string?)
	local place = Places.read(at)
	if place and (place.Kind == "car" or place.Kind == "stand") then
		return place.Holder, place.Spot
	end
	return nil, nil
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

function Module:FitsAttribute(partType: string): string
	return `Fits_{partType}`
end

--[[
	How often a player has fitted a kind of part until all its bolts were
	tight. Their Know-how of it comes from this number.
]]
function Module:FitsOf(player: Player, partType: string): number
	local fits = player:GetAttribute(self:FitsAttribute(partType))
	return if typeof(fits) == "number" then fits else 0
end

--[[
	The colour a player's name and rings have for the others.
]]
function Module:CrewColour(player: Player): Color3
	local number = player:GetAttribute("CrewNumber")
	local index = if typeof(number) == "number" then number else 1
	return CREW_COLOURS[(index - 1) % #CREW_COLOURS + 1]
end

--[[
	A part's short name: "Wheel" for "Wheel (steel rim and tyre)".
	A broken one is a "Broken wheel".
]]
function Module:PartName(partType: string, isBroken: boolean?): string
	return withState(ItemSharedService:NameOf(partType), isBroken)
end

--[[
	What goes in a slot: "Front corner".
]]
function Module:ShortSlotName(slotId: string): string
	local slot = Parts.Slots[slotId]
	return if slot and slot.Factory then self:PartName(slot.Factory) else slotId
end

--[[
	What goes in a slot, and where: "Front corner, right". isBroken is about the part in
	it.
]]
function Module:SlotName(slotId: string, isBroken: boolean?): string
	local name, side = self:ShortSlotName(slotId), sides[slotId]
	return withState(if side then `{name}, {side}` else name, isBroken)
end

return Module
