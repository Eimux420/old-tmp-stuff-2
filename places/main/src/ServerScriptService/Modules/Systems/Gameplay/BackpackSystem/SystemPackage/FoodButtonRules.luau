--!strict

const BackpackRules = require("./BackpackRules")
const FoodCatalog = require("./FoodCatalog")
const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")

--[[
	What a hungry player eats with one tap. The button Bag turns into that food, and in a
	seat, where there is no bag, it comes by itself.
]]
local Module = {}

export type Look = {
	Stage: Needs.HungerStage,
	-- In %, or nil until the server has said it
	Hunger: number?,
	Contents: BackpackRules.Contents,
	-- Whether they eat from the button, or did a moment ago
	HasJustEaten: boolean,
}

-- A full hunger bar, in %
const FULL = 100

local function portionPrice(food: FoodCatalog.Food): number
	return food.Price / food.Portions
end

-- The food to eat next: what is begun, and then the one whose portion costs least
local function findNext(contents: BackpackRules.Contents): FoodCatalog.Food?
	local best: FoodCatalog.Food? = nil
	local isBestBegun = false
	for _, place in contents do
		const food = FoodCatalog.getById(place.id)
		if food == nil or food.Gains.Hunger == nil then
			continue
		end
		const isBegun = place.left < food.Portions
		if
			best == nil
			or (isBegun and not isBestBegun)
			or (isBegun == isBestBegun and portionPrice(food) < portionPrice(best))
		then
			best, isBestBegun = food, isBegun
		end
	end
	return best
end

--[[
	The food on the button, or nil while the button is the bag's. After a bite it stays
	for a moment, so a second tap doesn't open the bag. A portion that no longer fits
	into the player would be wasted, so it doesn't stay then.
]]
function Module.pick(look: Look): FoodCatalog.Food?
	const food = findNext(look.Contents)
	if food == nil or look.Stage ~= "Fed" then
		return food
	end
	const after = (look.Hunger or FULL) + (food.Gains.Hunger or 0)
	return if look.HasJustEaten and after <= FULL then food else nil
end

return Module
