--!strict

--[[
	Where a new player goes next, for the yellow mark over that place. It follows
	Halvor's notes, one place after the other: first the van, and then the farm gate.

	There is none on the road, where the signs say the way, and a straight line would
	lead through the forest.
]]
local Module = {}

export type Name =
	"House"
	| "Stove"
	| "Barn"
	| "Wheels"
	| "Kettu"
	| "Van"
	| "Gate" -- on the way to the village
	| "Shop"
	| "Jobs"

-- What stands on the mark
Module.Words = {
	House = "House",
	Stove = "Stove",
	Barn = "Barn",
	Wheels = "Wheels",
	Kettu = "Kettu",
	Van = "Van",
	Gate = "Village",
	Shop = "Mirja's shop",
	Jobs = "Jobs",
} :: { [Name]: string }

-- On a player while there is a mark for them: one of the names, and the place in the
-- world. Their device may not have that part of the map.
Module.NameAttribute = "GoalPlace"
Module.PositionAttribute = "GoalPlaceAt"

export type Spot =
	"House" -- in the house of their farm, and so on
	| "Barn"
	| "Yard"
	| "Shop"
	| "Village"
	| "Away"

-- What is in somebody's hands. A wheel is a part of the Kettu too, but the first one has a
-- lesson of its own. A broken part is another thing, because it goes nowhere.
export type Holds = "Nothing" | "Wheel" | "KettuPart" | "EnginePart" | "OtherThing"

-- Where the work of a job is for somebody. Gone means until the next morning, and also
-- while the pay is on its way.
export type Work = "OnBoard" | "WithThem" | "Gone"

-- Whether somebody is starving, and if so, whether they have food in their bag
export type Hunger = "No" | "WithFood" | "WithoutFood"

export type Look = {
	-- The id of the note on their farm, from NoteCatalog
	Note: string,
	Spot: Spot,
	IsInSeat: boolean,
	Holds: Holds,
	-- The best of the four wheels on the Kettu
	Wheel: "None" | "Loose" | "Tight",
	-- Whether the Kettu can come down from its blocks
	IsReadyToLower: boolean,
	-- Whether the van of the farm is where they are, on the farm or in the village
	IsVanHere: boolean,
	Letters: Work,
	Logs: Work,
	-- Whether they lack money for what their card asks them to buy (GoalRules)
	IsShort: boolean,
	Starves: Hunger,
	-- Whether they should eat first. On foot the pointer shows them their bag (FirstSteps).
	HasToEat: boolean,
}

-- The notes that send somebody to the village
const IN_VILLAGE: { [string]: Name? } = { shop = "Shop", letters = "Jobs", parts = "Shop" }

-- What they need from the village now
local function needsThere(look: Look): Name?
	if look.IsShort then
		-- The money comes first, and without work there is nowhere to go.
		return if look.Letters ~= "Gone" or look.Logs ~= "Gone" then "Jobs" else nil
	elseif look.Starves == "WithoutFood" then
		return "Shop"
	elseif look.Note == "letters" and look.Letters ~= "OnBoard" then
		return nil
	end
	return IN_VILLAGE[look.Note]
end

local function inVillage(look: Look): Name?
	if look.Logs == "WithThem" then
		-- The logs have marks of their own there, but food comes first for who can pay it.
		local isHungry = look.Starves == "WithoutFood" and not look.IsShort
		return if isHungry and look.Spot ~= "Shop" then "Shop" else nil
	end
	-- What they bought goes along in the van.
	if look.Holds ~= "Nothing" and look.IsVanHere then
		return "Van"
	end
	local goal: Name? = needsThere(look)
	return if goal == "Shop" and look.Spot == "Shop" then nil else goal
end

local function toVillage(look: Look): Name
	return if look.IsVanHere and not look.IsInSeat then "Van" else "Gate"
end

-- A place in the barn, or the barn itself for who is not in it
local function inBarn(look: Look, place: Name?): Name?
	return if look.Spot == "Barn" then place else "Barn"
end

local function onFarm(look: Look): Name?
	if look.Starves == "WithoutFood" and needsThere(look) then
		return toVillage(look)
	elseif look.IsReadyToLower then
		return inBarn(look, "Kettu")
	elseif look.Note == "stove" then
		return if look.Spot == "House" then "Stove" else "House"
	elseif look.Note == "wheels" and look.Wheel == "Tight" then
		-- Only the first one. The others go the same way.
		return nil
	elseif look.Holds == "Wheel" or look.Holds == "KettuPart" then
		return inBarn(look, "Kettu")
	elseif look.Holds == "EnginePart" then
		return inBarn(look, nil)
	elseif look.Note == "wheels" then
		if look.HasToEat and not look.IsInSeat then
			return nil
		end
		return if look.Wheel == "None" then inBarn(look, "Wheels") else nil
	elseif look.Note == "battery" then
		return inBarn(look, nil)
	end
	return if needsThere(look) then toVillage(look) else nil
end

--[[
	The place for a player who looks like this, or nil for none.
]]
function Module.pick(look: Look): Name?
	if look.Spot == "Away" then
		return nil
	elseif look.Starves == "WithFood" then
		-- The food is in the bag.
		return nil
	elseif look.Spot == "Village" or look.Spot == "Shop" then
		-- The letters have marks of their own there.
		return if look.Letters == "WithThem" then nil else inVillage(look)
	end
	return onFarm(look)
end

return Module
