--!strict

const BackpackRules = require("../SystemPackage/BackpackRules")
const BackpackServerService = require("../SystemPackage/BackpackServerService")
const FoodCatalog = require("../SystemPackage/FoodCatalog")
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")

type Backpack = BackpackServerService.Backpack

local function isPortions(value: unknown): boolean
	return typeof(value) == "number" and value >= 1 and value < math.huge and value % 1 == 0
end

--[[
	What a player's record holds of their backpack: for each place the food's id
	and how many portions are left. A food that this version doesn't know stays
	where it is, so an older server doesn't refuse the save.
]]
local Module: SaveTypes.Drawer<Backpack> = {
	Record = "Player",
	Name = "backpack",
	IsAlwaysThere = true,
	-- Only a new player gets it, because every other save has its backpack already. Nothing
	-- on the farm can be eaten, and without food nobody learns how to eat.
	Blank = function(): Backpack
		return { places = BackpackRules.add({}, FoodCatalog.First).Contents or {} }
	end,
	Problem = function(backpack: Backpack): string?
		if typeof(backpack.places) ~= "table" then
			return "it has no places"
		end
		for index, place in backpack.places do
			if
				typeof(place) ~= "table"
				or typeof(place.id) ~= "string"
				or not isPortions(place.left)
			then
				return `place {index} holds no food`
			end
		end
		return nil
	end,
}

return Module
