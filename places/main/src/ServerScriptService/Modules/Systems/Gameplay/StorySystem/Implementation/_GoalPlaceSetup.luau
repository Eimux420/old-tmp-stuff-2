--!strict

const Players = game:GetService("Players")

const BackpackRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackRules"
)
const BackpackServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/BackpackServerService"
)
const EconomyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
)
const FarmServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/FarmSystem/SystemPackage/FarmServerService"
)
const FirstSteps = require("../SystemPackage/FirstSteps")
const FoodCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BackpackSystem/SystemPackage/FoodCatalog"
)
const GoalPlaces = require("../SystemPackage/GoalPlaces")
const GoalRules = require("../SystemPackage/GoalRules")
const ItemServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemServerService"
)
const ItemSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/ItemSharedService"
)
const JobServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/JobServerService"
)
const LogsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/JobSystem/SystemPackage/LogsServerService"
)
const MapCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapCatalog")
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const Needs = require("@game/ServerScriptService/Modules/Shared/Sim/Needs")
const PartServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/PartSystem/SystemPackage/PartServerService"
)
const Parts = require("@game/ServerScriptService/Modules/Shared/Data/Parts")
const Places = require("@game/ServerScriptService/Modules/Shared/Places")
const PlayerBody = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/ItemSystem/SystemPackage/PlayerBody"
)
const Rooms =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/HomeSystem/Implementation/Rooms")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const StoryServerService = require("../SystemPackage/StoryServerService")
const SurvivalServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalServerService"
)
const SurvivalSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/SurvivalSystem/SystemPackage/SurvivalSharedService"
)
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)
const VehicleServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/VehicleSystem/SystemPackage/VehicleServerService"
)

type Farm = FarmServerService.Farm

--[[
	Tells the device of each new player where they go next (GoalPlaces), for the yellow
	mark over it. The server does it, because only it has the whole map. It also says
	when they should eat first, for the pointer (FirstSteps).
]]
local Module = {}

const LOOKS_HZ = 2
const WHEELS = { "wheel_fl", "wheel_fr", "wheel_rl", "wheel_rr" }
const WHEEL_TYPE = "wheel_steel"

-- Studs from the floor to the point of a mark that stands over a door. The one of the
-- shop is over its sign.
const OVER_HOUSE_DOOR, OVER_BARN_DOOR, OVER_SHOP_SIGN = 9, 13.4, 16
-- Over the foot of the stove, the middle of a wheel, the middle of the cork on the job
-- board, and the ground in the farm gate
const OVER_STOVE, OVER_WHEEL, OVER_CORK, OVER_GATE = 5, 2, 5.6, 8
-- A car's mark is so many studs over the height of its roof, and this part of its length
-- ahead of its middle. The button that lowers the Kettu is on its nose.
type OverCar = { Up: number, Ahead: number }
const OVER_ROOF: OverCar = { Up = 0.8, Ahead = 0 }
const OVER_NOSE: OverCar = { Up = -1.1, Ahead = 0.4 }

-- The map builds it a moment after the start.
local village: Instance? = nil
-- Who ate, or went on without it
const isPastMeal: { [Player]: boolean? } = {}

type Area = "Farm" | "Village"

local function areaOf(farm: Farm, position: Vector3): Area?
	local plot = MapSharedService:FindPlot(position)
	if plot then
		return if plot.Id == farm.PlotId then "Farm" else nil
	end
	local size = MapCatalog.Village.Size
	local from = Vector2.new(position.X, position.Z) - MapCatalog.Village.Middle
	local isInside = math.abs(from.X) <= size.X / 2 and math.abs(from.Y) <= size.Y / 2
	return if isInside then "Village" else nil
end

local function inVillage(name: string): Model?
	local found = if village then village:FindFirstChild(name) else nil
	return if found and found:IsA("Model") then found else nil
end

local function spotOf(farm: Farm, body: Vector3): GoalPlaces.Spot
	local area = areaOf(farm, body)
	if area == "Village" then
		return if Rooms.isInside(inVillage("Shop"), body) then "Shop" else "Village"
	elseif area == nil then
		return "Away"
	elseif Rooms.isInside(FarmServerService:Find(farm.Id, "House"), body) then
		return "House"
	end
	return if Rooms.isInside(FarmServerService:Find(farm.Id, "Barn"), body) then "Barn" else "Yard"
end

-- The PrimaryPart of a building is its floor, and its door is in the middle of the front.
local function overDoor(building: Model?, up: number): Vector3?
	local floor = if building then building.PrimaryPart else nil
	return floor and (floor.CFrame * CFrame.new(0, up, -floor.Size.Z / 2)).Position
end

local function overCar(car: Model?, over: OverCar): Vector3?
	if car == nil then
		return nil
	end
	local middle, size = car:GetBoundingBox()
	return (middle * CFrame.new(0, size.Y / 2 + over.Up, -over.Ahead * size.Z)).Position
end

-- In the barn it is a thing of the farm. VehicleServerService knows only cars that drive.
local function kettuOf(farm: Farm): Model?
	return FarmServerService:Find(farm.Id, "Kettu")
end

-- The nearest one to the Kettu that lies or leans somewhere, so that the mark stays
-- where it is while they walk
local function overLooseWheel(farm: Farm): Vector3?
	local kettu = kettuOf(farm)
	local from = if kettu then kettu:GetPivot().Position else farm.Frame.Position
	local nearest: Vector3? = nil
	local least = math.huge
	for _, record in ItemServerService:List(farm.Id) do
		if record.t == WHEEL_TYPE and Places.needsPosition(record.at) then
			local at = ItemServerService:Find(record.u)
			local distance = if at then (at.Position - from).Magnitude else math.huge
			if at and distance < least then
				nearest, least = at.Position + OVER_WHEEL * Vector3.yAxis, distance
			end
		end
	end
	return nearest
end

-- The lane comes in through the middle of that side.
local function inGate(farm: Farm): Vector3?
	for _, plot in MapSharedService:GetPlots() do
		if plot.Id == farm.PlotId then
			local size = farm.Frame:VectorToObjectSpace(Vector3.new(plot.Size.X, 0, plot.Size.Y))
			return farm.Frame * Vector3.new(0, OVER_GATE, math.abs(size.Z) / 2)
		end
	end
	return nil
end

const FINDERS: { [GoalPlaces.Name]: (farm: Farm) -> Vector3? } = {
	House = function(farm: Farm): Vector3?
		return overDoor(FarmServerService:Find(farm.Id, "House"), OVER_HOUSE_DOOR)
	end,
	Stove = function(farm: Farm): Vector3?
		local stove = FarmServerService:Find(farm.Id, "Stove")
		return stove and stove:GetPivot().Position + OVER_STOVE * Vector3.yAxis
	end,
	Barn = function(farm: Farm): Vector3?
		return overDoor(FarmServerService:Find(farm.Id, "Barn"), OVER_BARN_DOOR)
	end,
	Wheels = overLooseWheel,
	Kettu = function(farm: Farm): Vector3?
		local isAtNose = FarmServerService:IsReadyToLower(farm.Id)
		return overCar(kettuOf(farm), if isAtNose then OVER_NOSE else OVER_ROOF)
	end,
	Van = function(farm: Farm): Vector3?
		return overCar(VehicleServerService:Find(farm.VanId), OVER_ROOF)
	end,
	Gate = inGate,
	Shop = function(): Vector3?
		return overDoor(inVillage("Shop"), OVER_SHOP_SIGN)
	end,
	Jobs = function(): Vector3?
		local board = inVillage("JobBoard")
		local cork = if board then board.PrimaryPart else nil
		return cork and cork.Position + OVER_CORK * Vector3.yAxis
	end,
}

local function bestWheel(kettuId: string): "None" | "Loose" | "Tight"
	local isOn = false
	for _, slot in WHEELS do
		if PartServerService:IsTight(kettuId, slot) then
			return "Tight"
		end
		isOn = isOn or PartServerService:PartIn(kettuId, slot) ~= nil
	end
	return if isOn then "Loose" else "None"
end

local function holds(player: Player): GoalPlaces.Holds
	local item = ItemServerService:GetCarried(player)
	if item == nil then
		return "Nothing"
	elseif item.Record.t == WHEEL_TYPE then
		return "Wheel"
	end
	local partType = Parts.Types[item.Record.t]
	local slot = if partType then Parts.Slots[partType.Slots[1]] else nil
	if slot == nil or ItemSharedService:StateOf(item.Record.c) == "broken" then
		return "OtherThing"
	end
	return if slot.IsOnEngine then "EnginePart" else "KettuPart"
end

local function lettersOf(player: Player): GoalPlaces.Work
	if JobServerService:GetLetters(player) then
		return "WithThem"
	end
	return if JobServerService:AreOnBoard(player, os.time()) then "OnBoard" else "Gone"
end

local function logsOf(player: Player): GoalPlaces.Work
	if LogsServerService:GetBrought(player) then
		return "WithThem"
	end
	return if LogsServerService:AreOnBoard(player, os.time()) then "OnBoard" else "Gone"
end

local function hasFood(player: Player): boolean
	local contents = BackpackServerService:GetContents(player)
	if contents == nil then
		return false
	end
	for _, place in contents do
		local food = FoodCatalog.getById(place.id)
		if food and food.Gains.Hunger then
			return true
		end
	end
	return false
end

local function starves(player: Player): GoalPlaces.Hunger
	local bars = SurvivalServerService:GetBars(player)
	if bars == nil or Needs.hungerStage(bars) ~= "Starving" then
		return "No"
	end
	return if hasFood(player) then "WithFood" else "WithoutFood"
end

local function isVanHere(farm: Farm, body: Vector3): boolean
	local van = VehicleServerService:Find(farm.VanId)
	return van ~= nil and areaOf(farm, van:GetPivot().Position) == areaOf(farm, body)
end

-- Whoever takes a wheel without eating has seen the pointer, and gets on with the car.
local function hasToEat(player: Player, note: string): boolean
	local bars = SurvivalServerService:GetBars(player)
	local contents = BackpackServerService:GetContents(player)
	if isPastMeal[player] or bars == nil or contents == nil then
		return false
	elseif not FirstSteps.hasToEat(note, bars.Hunger, BackpackRules.firstMeal(contents)) then
		return false
	end
	if holds(player) == "Wheel" then
		isPastMeal[player] = true
	end
	return not isPastMeal[player]
end

local function lookOf(player: Player, farm: Farm): GoalPlaces.Look?
	local body = PlayerBody.living(player)
	local story = StoryServerService:GetStory(farm.Id)
	if body == nil or story == nil then
		return nil
	end
	-- While nobody knows it, nobody is sent to work.
	local cash = EconomyServerService:GetCash(player) or math.huge
	local hunger: GoalPlaces.Hunger = starves(player)
	return {
		Note = story.note,
		Spot = spotOf(farm, body.Position),
		IsInSeat = UseServerService:GetState(player) == "Sitting",
		Holds = holds(player),
		Wheel = bestWheel(farm.KettuId),
		IsReadyToLower = FarmServerService:IsReadyToLower(farm.Id),
		IsVanHere = isVanHere(farm, body.Position),
		Letters = lettersOf(player),
		Logs = logsOf(player),
		IsShort = GoalRules.lacks(story, cash, hunger == "WithoutFood") > 0,
		Starves = hunger,
		HasToEat = hasToEat(player, story.note),
	}
end

local function tell(player: Player)
	local isNew = player:GetAttribute(SurvivalSharedService.RookieAttribute) == true
	local farm = if isNew then FarmServerService:GetFarmOf(player) else nil
	local look = if farm then lookOf(player, farm) else nil
	local name: GoalPlaces.Name? = if look then GoalPlaces.pick(look) else nil
	local at = if farm and name then FINDERS[name](farm) else nil
	-- In whole studs, because a parked van still trembles.
	player:SetAttribute(
		GoalPlaces.PositionAttribute,
		at and Vector3.new(math.round(at.X), math.round(at.Y), math.round(at.Z))
	)
	player:SetAttribute(GoalPlaces.NameAttribute, if at then name else nil)
	player:SetAttribute(FirstSteps.EatAttribute, if look and look.HasToEat then true else nil)
end

function Module:Init()
	BackpackServerService.Ate:Connect(function(player: Player, foodId: string)
		local food = FoodCatalog.getById(foodId)
		if food and food.Gains.Hunger then
			isPastMeal[player] = true
			tell(player)
		end
	end)
	Players.PlayerRemoving:Connect(function(player: Player)
		isPastMeal[player] = nil
	end)
end

function Module:Start()
	SchedulerSharedService:Every("GoalPlaces", LOOKS_HZ, function()
		for _, player in Players:GetPlayers() do
			tell(player)
		end
	end)
	task.spawn(function()
		village = workspace:WaitForChild("Map"):WaitForChild("Village")
	end)
end

return Module
