--!strict

const CollectionService = game:GetService("CollectionService")
const Players = game:GetService("Players")

const CanRules = require("./CanRules")
const Cans = require("./Cans")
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
	The petrol pumps. Each fills the tank of the vehicle that stands beside it, or the
	jerrycan of whoever presses its button, for their money. The map puts them up.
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
-- What the pump last asked a player about, and when
const asked: { [Player]: { What: string, At: number }? } = {}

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

-- Whether a player said yes to spending all they have on this.
local function hasSaidYes(player: Player, what: string, question: string): boolean
	local now, last = os.clock(), asked[player]
	local since = if last and last.What == what then now - last.At else math.huge
	if since > ASKS_FOR then
		asked[player] = { What = what, At = now }
		HudServerService:Warn(player, WARNING, "Refusal", question, QUESTION_SECONDS)
		return false
	elseif since < PAUSE then
		return false
	end
	asked[player] = nil
	return true
end

-- Sells a player what still goes into this, and gives how many litres that is.
local function sell(player: Player, what: string, room: number, display: Display.Display): number
	local answer = PumpRules.sell(what, room, PRICE, EconomyServerService:GetCash(player))
	if answer.No then
		HudServerService:Refuse(player, answer.No)
	elseif answer.Ask and not hasSaidYes(player, what, answer.Ask) then
		return 0
	elseif EconomyServerService:TryPay(player, answer.Cost) then
		Display.run(display, answer.Litres, answer.Cost)
		local words = PumpRules.describe(answer)
		HudServerService:Warn(player, WARNING, "News", words, NEWS_SECONDS)
		return answer.Litres
	end
	return 0
end

local function fillUp(player: Player, body: BasePart, display: Display.Display)
	local engine = findEngine(player, body.Position)
	if engine == nil then
		HudServerService:Refuse(player, "Stop the van beside the pump first.")
		return
	end
	local litres = sell(player, "tank", FuelRules.Tank - engine.Fuel, display)
	if litres > 0 then
		EngineServerService:SetFuel(engine, engine.Fuel + litres)
	end
end

local function fillCan(player: Player, display: Display.Display)
	local inside = Cans.read(player)
	if inside then
		local litres = sell(player, "jerrycan", CanRules.Size - inside, display)
		if litres > 0 then
			Cans.write(player, inside + litres)
		end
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
	local place = Instance.new("Attachment")
	place.Name = "JerrycanPlace"
	place.Parent = body
	UseServerService:Add({
		Id = `{CanRules.FillUse}:{#displays}`,
		At = place,
		Text = CanRules.atPump(0, PRICE).Text,
		WithFullHands = true,
		OnUse = function(player: Player)
			fillCan(player, display)
		end,
	})
end

function Module:Init()
	CollectionService:GetInstanceAddedSignal(MapSharedService.PetrolPumpTag):Connect(open)
	for _, pump in CollectionService:GetTagged(MapSharedService.PetrolPumpTag) do
		open(pump)
	end
	Players.PlayerRemoving:Connect(function(player: Player)
		asked[player] = nil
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
