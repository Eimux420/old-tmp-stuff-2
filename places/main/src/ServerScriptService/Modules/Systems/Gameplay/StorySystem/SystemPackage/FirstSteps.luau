--!strict

--[[
	What the pointer shows a new player, one thing after the other: which house the stove
	is in, and once it burns, that they have food with them and how to eat it.
]]
local Module = {}

export type Step =
	"House" -- the yellow mark over it
	| "Bag" -- the button that opens the bag
	| "Food" -- what they can eat, in the open bag

export type Look = {
	IsNew: boolean,
	-- On foot with empty hands, while no warning is on the screen
	IsFree: boolean,
	-- The id of the note on their farm, from NoteCatalog
	Note: string?,
	-- The place that has the yellow mark, from GoalPlaces
	Place: string?,
	-- In %
	Hunger: number,
	-- Whether anything in their bag is against hunger
	HasFood: boolean,
	IsBagOpen: boolean,
	-- Whether they ate since they came to this server
	HasEaten: boolean,
}

-- With more than this in %, eating would be a waste.
const FULL = 90

--[[
	The step for a player who looks like this, or nil for none.
]]
function Module.pick(look: Look): Step?
	if not look.IsNew or not look.IsFree then
		return nil
	elseif look.Place == "House" then
		return "House"
	elseif look.Note == "stove" or look.HasEaten then
		return nil
	elseif not look.HasFood or look.Hunger >= FULL then
		return nil
	end
	return if look.IsBagOpen then "Food" else "Bag"
end

return Module
