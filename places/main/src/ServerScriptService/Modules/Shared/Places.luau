--!strict

--[[
	Every place where a thing can be: the word in the at of its record
	(file 04, section 6). The save code refuses a place that is not in this
	list. A new one is a new line here, and a new schema once players have saves
	(SaveSchema).

	Two of them lie on the ground, and need the p of the record:
	- "world" is loose in the yard of its farm. p counts from the middle of
	  the farm, so it comes along when the farm loads on another plot.
	- "ground" is loose anywhere else, such as in the village. p is the place
	  on the map.

	What somebody holds keeps the at and p of where it was last, because the
	player may leave and never come back. Who holds what is up to the carrying
	system. "hands" is for its messages, and no save takes a thing there.
]]
local Module = {}

export type Kind =
	"car" -- fitted: "car:<vehicle>:<slot>"
	| "stand" -- fitted on an engine stand: "stand:<stand>:<slot>"
	| "cargo" -- held fast in the back of a van: "cargo:<vehicle>:<1 to 4>"
	| "box" -- in a box, shelf or other container: "box:<container>"
	| "bp" -- in a player's backpack: "bp:<user id>"
	| "hands" -- in a player's hands, never in a record: "hands:<user id>"
	| "world"
	| "ground"
	| "lost" -- in the Lost and Found

export type Place = {
	Kind: Kind,
	-- The vehicle, the stand, the box, or the player by user id.
	Holder: string?,
	-- The slot, or the number of the cargo place.
	Spot: string?,
}

type Rule = {
	Kind: Kind,
	-- Catches the holder, then the spot.
	Pattern: string,
}

-- How many things fit in the back of a van.
Module.CargoPlaces = 4

const RULES: { Rule } = {
	{ Kind = "car", Pattern = "^car:([^:]+):([^:]+)$" },
	{ Kind = "stand", Pattern = "^stand:([^:]+):([^:]+)$" },
	{ Kind = "cargo", Pattern = `^cargo:([^:]+):([1-{Module.CargoPlaces}])$` },
	{ Kind = "box", Pattern = "^box:([^:]+)$" },
	{ Kind = "bp", Pattern = "^bp:([^:]+)$" },
	{ Kind = "hands", Pattern = "^hands:([^:]+)$" },
}
const PLAIN: { [string]: Place? } = {
	world = { Kind = "world" },
	ground = { Kind = "ground" },
	lost = { Kind = "lost" },
}

--[[
	Takes a place apart, or gives nil when it is not one of the list.
]]
function Module.read(at: unknown): Place?
	if typeof(at) ~= "string" then
		return nil
	end
	local plain: Place? = PLAIN[at]
	if plain then
		return plain
	end
	for _, rule in RULES do
		local holder, spot = string.match(at, rule.Pattern)
		if holder then
			return { Kind = rule.Kind, Holder = holder, Spot = spot }
		end
	end
	return nil
end

--[[
	Whether a record may have a thing there. It may be anywhere in the list but
	in somebody's hands.
]]
function Module.canBeSaved(at: unknown): boolean
	local place = Module.read(at)
	return place ~= nil and place.Kind ~= "hands"
end

--[[
	Whether a record there has to say where on the ground the thing lies.
]]
function Module.needsPosition(at: unknown): boolean
	return at == "world" or at == "ground"
end

-- Only a coder's mistake makes a place that can't be read back.
local function checked(at: string): string
	if Module.read(at) == nil then
		error(`there is no place {at}`, 3)
	end
	return at
end

function Module.onCar(vehicleId: string, slotId: string): string
	return checked(`car:{vehicleId}:{slotId}`)
end

function Module.onStand(standId: string, slotId: string): string
	return checked(`stand:{standId}:{slotId}`)
end

function Module.inCargo(vehicleId: string, number: number): string
	return checked(`cargo:{vehicleId}:{number}`)
end

function Module.inBox(boxId: string): string
	return checked(`box:{boxId}`)
end

function Module.inBackpack(userId: number): string
	return checked(`bp:{userId}`)
end

function Module.inHands(userId: number): string
	return checked(`hands:{userId}`)
end

return Module
