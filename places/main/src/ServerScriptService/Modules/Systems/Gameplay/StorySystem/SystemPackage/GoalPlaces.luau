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

export type Look = {
	-- The id of the note on their farm, from NoteCatalog
	Note: string,
	Spot: Spot,
	IsInSeat: boolean,
	-- What is in their hands
	Holds: "Nothing" | "Wheel" | "OtherPart",
	-- The best of the four wheels on the Kettu
	Wheel: "None" | "Loose" | "Tight",
	-- Whether the Kettu can come down from its blocks
	IsReadyToLower: boolean,
	-- Whether the van of the farm is where they are, on the farm or in the village
	IsVanHere: boolean,
	-- The letters have marks of their own.
	HasLetters: boolean,
	-- Whether the pointer shows them their food now (FirstSteps)
	HasToEat: boolean,
}

-- The notes that send somebody to the village
const IN_VILLAGE: { [string]: Name? } = { shop = "Shop", letters = "Jobs", parts = "Shop" }

local function inVillage(look: Look): Name?
	-- What they bought goes along in the van.
	if look.Holds ~= "Nothing" and look.IsVanHere then
		return "Van"
	end
	local goal: Name? = IN_VILLAGE[look.Note]
	return if goal == "Shop" and look.Spot == "Shop" then nil else goal
end

-- A place in the barn, or the barn itself for who is not in it
local function inBarn(look: Look, place: Name?): Name?
	return if look.Spot == "Barn" then place else "Barn"
end

local function onFarm(look: Look): Name?
	if look.IsReadyToLower then
		return inBarn(look, "Kettu")
	elseif look.Note == "stove" then
		return if look.Spot == "House" then "Stove" else "House"
	elseif look.Note == "wheels" then
		-- Only the first one. The others go the same way.
		if look.Wheel == "Tight" then
			return nil
		elseif look.Holds == "Wheel" then
			return inBarn(look, "Kettu")
		elseif look.HasToEat then
			return nil
		end
		return if look.Wheel == "None" then inBarn(look, "Wheels") else nil
	elseif look.Note == "battery" then
		return inBarn(look, nil)
	elseif IN_VILLAGE[look.Note] then
		return if look.IsVanHere and not look.IsInSeat then "Van" else "Gate"
	end
	return nil
end

--[[
	The place for a player who looks like this, or nil for none.
]]
function Module.pick(look: Look): Name?
	if look.HasLetters or look.Spot == "Away" then
		return nil
	elseif look.Spot == "Village" or look.Spot == "Shop" then
		return inVillage(look)
	end
	return onFarm(look)
end

return Module
