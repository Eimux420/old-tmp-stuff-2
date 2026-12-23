--!strict

const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)
const NetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/NetSystem/SystemPackage/NetServerService"
)
const SaveServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveServerService"
)
const SaveTypes =
	require("@game/ServerScriptService/Modules/Systems/Core/SaveSystem/SystemPackage/SaveTypes")
const Signal = require("@game/ServerScriptService/Modules/Utilities/Signal")
const SurvivalServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
)
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

const BackpackRules = require("./BackpackRules")
const BackpackSharedService = require("./BackpackSharedService")
const FoodCatalog = require("./FoodCatalog")

-- What the save holds
export type Backpack = { places: BackpackRules.Contents }

--[[
	The food each player has with them. The server alone knows what is in a
	backpack. A shop puts food in, and the player's own tap takes a portion out.
	Every now is a time on os.clock.
]]
local Module = {}

-- With the player and the food's id, once a portion is eaten
Module.Ate = Signal.new() :: Signal.Signal<Player, string>

type Meal = { Food: FoodCatalog.Food, Ends: number }

const meals: { [Player]: Meal? } = {}
local drawer: SaveTypes.Drawer<Backpack>? = nil

local function backpackOf(player: Player): Backpack?
	assert(drawer, "[Backpack] BackpackServerService:Use comes first")
	return SaveServerService:PlayerDrawer(player, drawer)
end

local function sendContents(player: Player, backpack: Backpack)
	NetServerService:Send("Delta", player, BackpackSharedService.ContentsMessage, backpack.places)
end

local function endMeal(player: Player)
	meals[player] = nil
	NetServerService:Send("Delta", player, BackpackSharedService.EatingMessage)
end

local function finish(player: Player, food: FoodCatalog.Food)
	endMeal(player)
	local backpack = backpackOf(player)
	-- Whoever faints over their pie still has it when they wake up.
	if backpack == nil or UseServerService:GetState(player) == "Down" then
		return
	end
	local contents = BackpackRules.eat(backpack.places, food.Id).Contents
	if contents then
		backpack.places = contents
		sendContents(player, backpack)
		SurvivalServerService:Give(player, food.Gains, food.Buff, food.BuffSeconds)
		Module.Ate:Fire(player, food.Id)
	end
end

--[[
	Sets which drawer of a player's save is their backpack, and gives it to the
	save system.
]]
function Module:Use(newDrawer: SaveTypes.Drawer<Backpack>)
	SaveServerService:AddDrawer(newDrawer)
	drawer = newDrawer
end

--[[
	What a player has with them, or nil while their save isn't open. Only read it.
]]
function Module:GetContents(player: Player): BackpackRules.Contents?
	local backpack = backpackOf(player)
	return if backpack then backpack.places else nil
end

--[[
	Puts one whole food into a player's backpack. It answers why not, in words for
	the player, or nil when it is in.
]]
function Module:Add(player: Player, foodId: string): string?
	local backpack = backpackOf(player)
	if backpack == nil then
		return "One moment, please."
	end
	local answer = BackpackRules.add(backpack.places, foodId)
	if answer.Contents then
		backpack.places = answer.Contents
		sendContents(player, backpack)
	end
	return answer.No
end

--[[
	Starts to eat one portion, which takes a moment. It works in a seat, while they
	walk and with something in their hands. A second tap meanwhile does nothing.
]]
function Module:Eat(player: Player, foodId: string, now: number)
	local food, backpack = FoodCatalog.getById(foodId), backpackOf(player)
	if food == nil or backpack == nil or meals[player] then
		return
	elseif UseServerService:GetState(player) == "Down" then
		return
	end
	local answer = BackpackRules.eat(backpack.places, foodId)
	if answer.No then
		HudServerService:Refuse(player, answer.No)
		return
	end
	meals[player] = { Food = food, Ends = now + BackpackSharedService.EatSeconds }
	NetServerService:Send("Delta", player, BackpackSharedService.EatingMessage, foodId)
end

--[[
	Tells a player's device what is in their backpack, once their save is open.
]]
function Module:AddPlayer(player: Player)
	local backpack = backpackOf(player)
	if backpack then
		sendContents(player, backpack)
	end
end

--[[
	Ends the meals that are over by now.
]]
function Module:Update(now: number)
	for player, meal in meals do
		if meal and now >= meal.Ends then
			finish(player, meal.Food)
		end
	end
end

--[[
	Forgets a player who left. What they had begun to eat is still in the save.
]]
function Module:RemovePlayer(player: Player)
	meals[player] = nil
end

return Module
