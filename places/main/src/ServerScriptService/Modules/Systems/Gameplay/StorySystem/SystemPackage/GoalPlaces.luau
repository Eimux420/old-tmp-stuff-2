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
	-- Where the letters are for them. Gone means until the next morning, and also while
	-- the pay is on its way.
	Letters: "OnBoard" | "WithThem" | "Gone",
	-- Whether they are starving, and if so, whether they have food in their bag
	Starves: "No" | "WithFood" | "WithoutFood",
	-- Whether they should eat first. On foot the pointer shows them their bag (FirstSteps).
	HasToEat: boolean,
}

-- From the mark over a car to its hubs, its seats, its cargo bay and its nose it is less
-- than this, in studs over the ground.
const HALF_CAR = 8
const CARS: { [Name]: boolean? } = { Kettu = true, Van = true }
const OVER_GROUND = Vector3.new(1, 0, 1)

-- The notes that send somebody to the village
const IN_VILLAGE: { [string]: Name? } = { shop = "Shop", letters = "Jobs", parts = "Shop" }

-- What they need from the village now
local function needsThere(look: Look): Name?
	if look.Starves == "WithoutFood" then
		return "Shop"
	elseif look.Note == "letters" and look.Letters ~= "OnBoard" then
		return nil
	end
	return IN_VILLAGE[look.Note]
end

local function inVillage(look: Look): Name?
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
	if look.Starves == "WithoutFood" then
		return toVillage(look)
	elseif look.IsReadyToLower then
		return inBarn(look, "Kettu")
	elseif look.Note == "stove" then
		return if look.Spot == "House" then "Stove" else "House"
	elseif look.Note == "wheels" then
		-- Only the first one. The others go the same way.
		if look.Wheel == "Tight" then
			return nil
		elseif look.Holds == "Wheel" then
			return inBarn(look, "Kettu")
		elseif look.HasToEat and not look.IsInSeat then
			return nil
		end
		return if look.Wheel == "None" then inBarn(look, "Wheels") else nil
	elseif look.Note == "battery" then
		return inBarn(look, nil)
	end
	return if needsThere(look) then toVillage(look) else nil
end

--[[
	Whether the mark over a car has done its work, because the big button is on that car
	now. mark and button are places in the world, and button is nil without one.
]]
function Module.isAtCar(name: Name, mark: Vector3, button: Vector3?): boolean
	if button == nil or not CARS[name] then
		return false
	end
	return ((button - mark) * OVER_GROUND).Magnitude <= HALF_CAR
end

--[[
	The place for a player who looks like this, or nil for none.
]]
function Module.pick(look: Look): Name?
	if look.Spot == "Away" then
		return nil
	elseif look.Letters == "WithThem" or look.Starves == "WithFood" then
		-- The letters have marks of their own, and the food is in the bag.
		return nil
	elseif look.Spot == "Village" or look.Spot == "Shop" then
		return inVillage(look)
	end
	return onFarm(look)
end

return Module
