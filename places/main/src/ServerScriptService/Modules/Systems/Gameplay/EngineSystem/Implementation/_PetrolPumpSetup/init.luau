--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const Display = require("@self/Display")
const EconomyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EconomySystem/SystemPackage/EconomyServerService"
)
const EngineServerService = require("../SystemPackage/EngineServerService")
const FuelRules = require("../SystemPackage/FuelRules")
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/HudSystem/SystemPackage/HudServerService"
)
const MapSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MapSystem/SystemPackage/MapSharedService"
)
const Permissions = require("@game/ServerScriptService/Modules/Utilities/Permissions")
const Prices = require("@game/ServerScriptService/Modules/Shared/Data/Prices")
const PumpRules = require("@self/PumpRules")
const SchedulerSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/SchedulerSystem/SystemPackage/SchedulerSharedService"
)
const ThingId = require("@game/ServerScriptService/Modules/Shared/ThingId")
const UseServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/UseSystem/SystemPackage/UseServerService"
)

type Engine = EngineServerService.Engine

--[[
	The petrol pumps. Each fills the tank of the vehicle that stands beside it, for the
	money of whoever presses its button. The map puts them up.
]]
local Module = {}

const PRICE = Prices.Fees.Petrol
const NOTE = `{PRICE} D a litre`
-- Studs from a pump to the nearest side of a vehicle: about 4 metres. It reaches one that
-- stands in the middle of the lane beside it.
const HOSE = 14
const NUMBERS_HZ = 10
-- What the pump asks and what it sold share one warning, so an answered question goes.
const WARNING = "petrol-pump"
const QUESTION_SECONDS = 6
const NEWS_SECONDS = 5
-- Seconds in which another press is a yes to what the pump asked. The pause keeps a
-- double press from answering a question that nobody has read yet.
const ASKS_FOR = 20
const PAUSE = 1

const displays: { Display.Display } = {}
const askedAt: { [Player]: number? } = {}

-- Studs from a place to the nearest side of a vehicle
local function getDistance(model: Model, place: Vector3): number
	local frame, size = model:GetBoundingBox()
	local offset = frame:PointToObjectSpace(place)
	return (offset - offset:Max(-size / 2):Min(size / 2)).Magnitude
end

local function findEngine(player: Player, place: Vector3): Engine?
	local nearest: Engine? = nil
	local shortest = HOSE
	for _, engine in EngineServerService:GetEngines() do
		local distance = getDistance(engine.Model, place)
		local farmId = ThingId.farmOf(EngineServerService:GetUid(engine.Model))
		if distance <= shortest and Permissions:May(player, "Use", farmId) then
			nearest, shortest = engine, distance
		end
	end
	return nearest
end

-- Whether a player said yes to spending all they have.
local function hasSaidYes(player: Player, question: string): boolean
	local now = os.clock()
	local since = now - (askedAt[player] or -math.huge)
	if since > ASKS_FOR then
		askedAt[player] = now
		HudServerService:Warn(player, WARNING, "Refusal", question, QUESTION_SECONDS)
		return false
	elseif since < PAUSE then
		return false
	end
	askedAt[player] = nil
	return true
end

local function fillUp(player: Player, body: BasePart, display: Display.Display)
	local engine = findEngine(player, body.Position)
	if engine == nil then
		HudServerService:Refuse(player, "Stop the van beside the pump first.")
		return
	end
	local room = FuelRules.Tank - engine.Fuel
	local answer = PumpRules.sell(room, PRICE, EconomyServerService:GetCash(player))
	if answer.No then
		HudServerService:Refuse(player, answer.No)
	elseif answer.Ask and not hasSaidYes(player, answer.Ask) then
		return
	elseif EconomyServerService:TryPay(player, answer.Cost) then
		EngineServerService:SetFuel(engine, engine.Fuel + answer.Litres)
		Display.run(display, answer.Litres, answer.Cost)
		local words = PumpRules.describe(answer)
		HudServerService:Warn(player, WARNING, "News", words, NEWS_SECONDS)
	end
end

local function open(pump: Instance)
	local body = if pump:IsA("Model") then pump.PrimaryPart else nil
	local plate = pump:FindFirstChild("Display")
	assert(body and plate and plate:IsA("BasePart"), "a petrol pump needs a body and a Display")
	local display = Display.new(plate, NOTE)
	table.insert(displays, display)
	UseServerService:Add({
		Id = `petrol-pump-{#displays}`,
		At = body,
		Text = "Fill up",
		Note = NOTE,
		OnUse = function(player: Player)
			fillUp(player, body, display)
		end,
	})
end

function Module:Init()
	CollectionService:GetInstanceAddedSignal(MapSharedService.PetrolPumpTag):Connect(open)
	for _, pump in CollectionService:GetTagged(MapSharedService.PetrolPumpTag) do
		open(pump)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		askedAt[player] = nil
	end)
end

function Module:Start()
	SchedulerSharedService:Every("PetrolPumps", NUMBERS_HZ, function(dt: number)
		for _, display in displays do
			Display.step(display, dt)
		end
	end)
end

return Module
