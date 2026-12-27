--!strict

--[[
	What the pointer shows a new player, one thing after the other: which house the stove
	is in, and once it burns, that they have food with them and how to eat it.
]]
local Module = {}

-- On a new player while they should eat before anything else
Module.EatAttribute = "HasToEat"

export type Step =
	"House" -- the yellow mark over it
	| "Bag" -- the button that opens the bag
	| "Food" -- what they can eat, in the open bag

export type Look = {
	-- On foot with empty hands, while they eat nothing and no warning is on the screen
	IsFree: boolean,
	-- The place that has the yellow mark, from GoalPlaces
	Place: string?,
	HasToEat: boolean,
	IsBagOpen: boolean,
}

-- With more than this in %, eating would be a waste.
const FULL = 90

--[[
	Whether a player who never ate should do it now. note is the id of the note on their
	farm, hunger is in %, and meal is what they can eat (BackpackRules.firstMeal).
]]
function Module.hasToEat(note: string, hunger: number, meal: string?): boolean
	return note ~= "stove" and hunger < FULL and meal ~= nil
end

--[[
	The step for a player who looks like this, or nil for none.
]]
function Module.pick(look: Look): Step?
	if not look.IsFree then
		return nil
	elseif look.Place == "House" then
		return "House"
	elseif look.HasToEat then
		return if look.IsBagOpen then "Food" else "Bag"
	end
	return nil
end

return Module
