--!strict

const BackpackClientService = require("../../SystemPackage/BackpackClientService")
const FoodButtonRules = require("../../SystemPackage/FoodButtonRules")
const FoodCatalog = require("../../SystemPackage/FoodCatalog")
const SurvivalClientService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalClientService"
)
const Vide = require("@game/ReplicatedStorage/Packages/vide")

--[[
	The food that a hungry player eats with one tap, and the tap.
]]
local Module = {}

-- Seconds after a bite in which the food stays on the button
const STAYS = 6

-- Whether the player eats with one tap, or did a moment ago
const hasJustEaten = Vide.source(false)

--[[
	What one tap eats now, or nil. It reads Vide sources, so what reads it follows it.
]]
function Module.food(): FoodCatalog.Food?
	return FoodButtonRules.pick({
		Stage = SurvivalClientService.HungerStage(),
		Hunger = SurvivalClientService.Hunger(),
		Contents = BackpackClientService.Contents(),
		HasJustEaten = hasJustEaten(),
	})
end

--[[
	Eats a portion of this food.
]]
function Module.eat(food: FoodCatalog.Food)
	hasJustEaten(true)
	BackpackClientService:Eat(food.Id)
end

--[[
	Lets each bite be forgotten after a moment. Say it once, where Vide mounts the button.
]]
function Module.forgetBites()
	local bites = 0
	Vide.effect(function()
		bites += 1
		const mine = bites
		if hasJustEaten() and BackpackClientService.Eating() == nil then
			task.delay(STAYS, function()
				-- Another bite counts anew.
				if bites == mine then
					hasJustEaten(false)
				end
			end)
		end
	end)
end

return Module
